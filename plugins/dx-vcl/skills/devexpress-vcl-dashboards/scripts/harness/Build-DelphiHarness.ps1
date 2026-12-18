<#
.SYNOPSIS
  Builds and runs the Delphi export harness against a copy of a Delphi project.
.DESCRIPTION
  Copies the project folder to a temporary folder and replaces the project's .dpr with the harness. The harness
  markers "{HARNESS:USES}" and "{HARNESS:CREATEFORM}" are replaced with the units and the Application.CreateForm
  lines of the project's .dpr. Then it builds the copy with msbuild and the project's own .dproj (search paths and
  post-build steps included), runs the harness exe from its output folder, converts exported PDFs to text with
  pdftotext when available, and prints result.txt. The project folder is never changed.
  Exit code 0 when result.txt ends with OK.
.PARAMETER Harness
  The harness .dpr. Default: ExportHarness.dpr next to this script. Edit a copy outside the project when the
  dashboard needs a button click or parameters first.
.PARAMETER Studio
  The RAD Studio version folder (23.0 = RAD Studio 12; 12.3 or later is required). Default: the newest installed
  version from 23.0 up.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File Build-DelphiHarness.ps1 -Project C:\App\Sales.dproj -OutDir C:\Temp\out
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
if (-not $Harness) { $Harness = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'ExportHarness.dpr' }
$Project = (Resolve-Path $Project).Path
$Harness = (Resolve-Path $Harness).Path
$srcDir = Split-Path $Project
$main = ([xml](Get-Content -Raw $Project)).SelectNodes('//*[local-name()="MainSource"]') | Select-Object -First 1
if (-not $main) { throw "No <MainSource> in $Project" }
$dpr = Join-Path $srcDir $main.InnerText
if (-not (Test-Path $dpr)) { throw "No $($main.InnerText) next to $Project" }
$name = [IO.Path]::GetFileNameWithoutExtension($dpr)

# Split the uses clause of the .dpr into its items (commas inside quotes or comments do not split)
function Get-UsesItems([string] $Text) {
  $m = [regex]::Match($Text, '(?im)^\s*uses\b')
  if (-not $m.Success) { return @() }
  $items = @(); $cur = ''; $i = $m.Index + $m.Length
  while ($i -lt $Text.Length) {
    $c = $Text[$i]
    if ($c -eq "'") { $j = $Text.IndexOf("'", $i + 1); $cur += $Text.Substring($i, $j - $i + 1); $i = $j + 1; continue }
    if ($c -eq '{') { $j = $Text.IndexOf('}', $i); $cur += $Text.Substring($i, $j - $i + 1); $i = $j + 1; continue }
    if ($c -eq '(' -and $i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '*') { $j = $Text.IndexOf('*)', $i + 2); $i = $j + 2; continue }
    if ($c -eq '/' -and $i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '/') { $j = $Text.IndexOf("`n", $i); $i = $j + 1; continue }
    if ($c -eq ',' -or $c -eq ';') {
      if ($cur.Trim()) { $items += $cur.Trim() }
      $cur = ''
      if ($c -eq ';') { break }
      $i++; continue
    }
    $cur += $c; $i++
  }
  return $items
}

# A unit name without its unit scope: 'Forms' and 'Vcl.Forms' are the same unit to the compiler
function Get-UnitKey([string] $Item) {
  (($Item -split '\s+')[0].ToLowerInvariant()) -replace '^(vcl\.imaging|system\.win|data\.win|system|xml|data|datasnap|web|soap|vcl|winapi)\.', ''
}

$work = Join-Path $env:TEMP ("dx-delphi-harness-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $work | Out-Null
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$OutDir = (Resolve-Path $OutDir).Path
# Remove only what an earlier harness run wrote here
Get-ChildItem $OutDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'result.txt' -or $_.Name -match '^dash\d+\.(pdf|txt)$' } |
  Remove-Item -ErrorAction SilentlyContinue
try {
  # Copy sources only: skip build output, IDE history and the .claude folder
  Get-ChildItem $srcDir -Force | Where-Object { $_.Name -notin @('Win32', 'Win64', 'Win64x', '__history', '__recovery', '.claude', '.git', '.vs') } |
    Copy-Item -Destination $work -Recurse -Force

  $dprText = Get-Content -Raw $dpr
  $text = Get-Content -Raw $Harness
  # The project's units that the harness does not use already; '..\' paths are made absolute for the copy
  $have = @([regex]::Match($text, '(?is)\buses\b(.*?)\{HARNESS:USES\}').Groups[1].Value -split ',' |
    Where-Object { $_.Trim() } | ForEach-Object { Get-UnitKey $_.Trim() })
  $units = @(Get-UsesItems $dprText | Where-Object { (Get-UnitKey $_) -notin $have } | ForEach-Object {
      $item = $_
      $pm = [regex]::Match($item, "\bin\s+'([^']+)'")
      if ($pm.Success -and $pm.Groups[1].Value -match '\.\.' -and -not [IO.Path]::IsPathRooted($pm.Groups[1].Value)) {
        $abs = [IO.Path]::GetFullPath((Join-Path $srcDir $pm.Groups[1].Value))
        $item = $item.Replace("'" + $pm.Groups[1].Value + "'", "'" + $abs + "'")
      }
      $item
    })
  $createForm = @([regex]::Matches($dprText, '(?m)^\s*Application\.CreateForm\(.*\);') | ForEach-Object { '    ' + $_.Value.Trim() })
  if ($createForm.Count -eq 0) {
    Write-Output "HARNESS NOT APPLICABLE: no Application.CreateForm line in $dpr (a console or service app: run its own export instead)"
    exit 2
  }
  $usesText = if ($units.Count) { ",`r`n  " + ($units -join ",`r`n  ") } else { '' }
  $text = $text.Replace('{HARNESS:USES}', $usesText)
  $text = [regex]::Replace($text, '[ \t]*\{HARNESS:CREATEFORM\}', ($createForm -join "`r`n"))
  $text = [regex]::Replace($text, '(?m)^program\s+\w+\s*;', "program $name;")
  [IO.File]::WriteAllText((Join-Path $work $main.InnerText), $text, (New-Object Text.UTF8Encoding $true))

  $dproj = Join-Path $work (Split-Path $Project -Leaf)
  $cmd = Join-Path $work 'build-harness.cmd'
  @(
    '@echo off',
    "call `"%ProgramFiles(x86)%\Embarcadero\Studio\$Studio\bin\rsvars.bat`"",
    "msbuild `"$dproj`" /t:Build /p:Config=$Config /p:Platform=Win32 /v:minimal /nologo"
  ) | Set-Content -Path $cmd -Encoding Ascii
  $started = Get-Date
  & cmd /c "`"$cmd`""
  if ($LASTEXITCODE -ne 0) { Write-Output "HARNESS BUILD FAILED (exit $LASTEXITCODE)"; exit 2 }
  # The exe goes to the .dproj DCC_ExeOutput (often Win32\<Config>, sometimes bin): take the exe this build wrote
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
    if ($p.HasExited) { Write-Output ("HARNESS FAILED: the exe exited with code 0x{0:X8} before writing result.txt" -f $p.ExitCode) }
    else { Write-Output 'HARNESS FAILED: no result.txt' }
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
