<#
.SYNOPSIS
  Builds and runs the C++Builder export harness against a copy of a C++Builder project.
.DESCRIPTION
  Copies the project folder to a temporary folder and replaces the project's main .cpp (the .cbproj MainSource) with
  the harness. The harness lines "// HARNESS:USEFORM" and "// HARNESS:CREATEFORM" are replaced with the USEFORM and
  Application->CreateForm lines of the project's main .cpp. Then it builds the copy with msbuild and the project's
  own .cbproj (post-build steps included), runs the harness exe from its output folder, converts exported PDFs to
  text with pdftotext when available, and prints result.txt. The project folder is never changed.
  Exit code 0 when result.txt ends with OK.
.PARAMETER Harness
  The harness .cpp. Default: ExportHarness.cpp next to this script. Edit a copy outside the project when the
  report needs a button click or parameters first.
.PARAMETER Studio
  The RAD Studio version folder (23.0 = RAD Studio 12; 12.3 or later is required). Default: the newest installed
  version from 23.0 up.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File Build-CppHarness.ps1 -Project C:\App\CustomerList.cbproj -OutDir C:\Temp\out
#>
param(
  [Parameter(Mandatory)] [string] $Project,
  [Parameter(Mandatory)] [string] $OutDir,
  [string] $Harness,
  [string] $Config = 'Debug',
  [string] $Studio,
  [int] $TimeoutSeconds = 120,
  [switch] $Keep
)
$ErrorActionPreference = 'Stop'
if (-not $Studio) {
  $Studio = Get-ChildItem (Join-Path ${env:ProgramFiles(x86)} 'Embarcadero\Studio') -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^\d+\.\d+$' -and [version]$_.Name -ge [version]'23.0' -and (Test-Path (Join-Path $_.FullName 'bin\rsvars.bat')) } |
    Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1 -ExpandProperty Name
  if (-not $Studio) { throw 'No RAD Studio 12 or later found under Embarcadero\Studio (12.3+ is required): pass -Studio' }
}
if (-not $Harness) { $Harness = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'ExportHarness.cpp' }
$Project = (Resolve-Path $Project).Path
$Harness = (Resolve-Path $Harness).Path
$srcDir = Split-Path $Project
$main = ([xml](Get-Content -Raw $Project)).SelectNodes('//*[local-name()="MainSource"]') | Select-Object -First 1
if (-not $main) { throw "No <MainSource> in $Project" }
$mainCpp = Join-Path $srcDir $main.InnerText
$work = Join-Path $env:TEMP ("dx-cpp-harness-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $work | Out-Null
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$OutDir = (Resolve-Path $OutDir).Path
# Remove only what an earlier harness run wrote here
Get-ChildItem $OutDir -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq 'result.txt' -or $_.Name -match '^(dash|report)\d+\.(pdf|html|txt)$' } |
  Remove-Item -ErrorAction SilentlyContinue
try {
  # Copy sources only: skip build output, IDE history and the .claude folder
  Get-ChildItem $srcDir -Force | Where-Object { $_.Name -notin @('Win32', 'Win64', 'Win64x', '__history', '__recovery', '.claude', '.git', '.vs') } |
    Copy-Item -Destination $work -Recurse -Force

  # Fill in the project's own form lines
  $mainText = Get-Content -Raw $mainCpp
  $useForm = @([regex]::Matches($mainText, '(?m)^\s*USEFORM\(.*\);') | ForEach-Object { $_.Value.Trim() })
  $createForm = @([regex]::Matches($mainText, '(?m)^\s*Application->CreateForm\(.*\);') | ForEach-Object { '  ' + $_.Value.Trim() })
  $text = Get-Content -Raw $Harness
  # Package libraries are named after the RAD Studio version: Studio 23.0 (RAD Studio 12) = RS29, 37.0 = RS37
  $major = [int]($Studio -split '\.')[0]
  $rs = if ($major -eq 23) { 'RS29' } elseif ($major -ge 37) { "RS$major" } else { $null }
  if ($rs) { $text = $text -replace 'dxDashboardsRS\d+', "dxDashboards$rs" }
  if ($text -match '// HARNESS:USEFORM') {
    if ($useForm.Count -eq 0) { throw "No USEFORM line in $mainCpp" }
    $text = $text -replace '// HARNESS:USEFORM', ($useForm -join "`r`n")
  }
  if ($text -match '// HARNESS:CREATEFORM') {
    if ($createForm.Count -eq 0) { throw "No Application->CreateForm line in $mainCpp" }
    $text = $text -replace '[ \t]*// HARNESS:CREATEFORM', ($createForm -join "`r`n")
  }
  [IO.File]::WriteAllText((Join-Path $work $main.InnerText), $text, (New-Object Text.UTF8Encoding $true))

  $cbproj = Join-Path $work (Split-Path $Project -Leaf)
  $cmd = Join-Path $work 'build-harness.cmd'
  @(
    '@echo off',
    "call `"%ProgramFiles(x86)%\Embarcadero\Studio\$Studio\bin\rsvars.bat`"",
    "msbuild `"$cbproj`" /t:Build /p:Config=$Config /p:Platform=Win32 /v:minimal /nologo"
  ) | Set-Content -Path $cmd -Encoding Ascii
  $started = Get-Date
  & cmd /c "`"$cmd`""
  if ($LASTEXITCODE -ne 0) { Write-Output "HARNESS BUILD FAILED (exit $LASTEXITCODE)"; exit 2 }
  # The exe goes to the .cbproj FinalOutputDir (often Win32\<Config>, sometimes bin): take the exe this build wrote
  $exe = Get-ChildItem $work -Filter *.exe -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $started } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $exe) { Write-Output "HARNESS BUILD FAILED: the build wrote no exe"; exit 2 }
  $p = Start-Process -FilePath $exe.FullName -ArgumentList "`"$OutDir`"" -WorkingDirectory $exe.DirectoryName -PassThru
  if (-not $p.WaitForExit($TimeoutSeconds * 1000)) {
    Stop-Process -Id $p.Id -Force
    Write-Output "HARNESS TIMEOUT after $TimeoutSeconds s: a modal window (ShowViewer, a message box) blocked the run"
    $timedOut = $true
  }
  $result = Join-Path $OutDir 'result.txt'
  if (-not (Test-Path $result)) {
    if ($timedOut) { exit 1 }
    if ($p.HasExited) {
      Write-Output ("HARNESS FAILED: the exe exited with code 0x{0:X8} before writing result.txt (a crash at start-up: " -f $p.ExitCode +
        'check that the form units include and link the DevExpress units they use, as in cpp-builder.md)')
    } else { Write-Output 'HARNESS FAILED: no result.txt' }
    exit 1
  }
  $pdftotext = Join-Path $env:ProgramFiles 'Git\mingw64\bin\pdftotext.exe'
  if (Test-Path $pdftotext) {
    Get-ChildItem $OutDir -Filter *.pdf | ForEach-Object {
      & $pdftotext -layout $_.FullName ([IO.Path]::ChangeExtension($_.FullName, '.txt'))
    }
  }
  $lines = Get-Content $result -Encoding UTF8
  $lines
  if ($lines[-1] -eq 'OK') { exit 0 } else { exit 1 }
}
finally {
  if (-not $Keep) { Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
}
