<#
.SYNOPSIS
  Embeds SVG/PNG icon files (or BMP/JPEG/GIF pictures) into a form's .dfm exactly as the IDE's Image List Editor / Image Picker would:
  as TcxImageList items or as one TdxSmartGlyph property. The hex data never has to pass through your context.

.DESCRIPTION
  A TcxImageList stores each image as an ImageInfo collection item:
      item
        ImageClass = 'TdxSmartImage'        ('TdxPNGImage' for .png; TdxSmartImage for .svg/.bmp/.jpg/.gif)
        Image.Data = { <hex of the raw file bytes> }
      end
  A TdxSmartGlyph property (Glyph, LargeGlyph, OptionsImage.Glyph, ApplicationButton.Glyph, ...) stores
      <Prop>.SourceDPI = 96
      <Prop>.Data = { <hex of the raw file bytes> }

  Modes (pick one):
    -ImageList <Name>   With -Dfm: append the icons to 'object <Name>: TcxImageList' in that .dfm, or insert a new
                        TcxImageList block (SourceDPI 96, -Size, FormatVersion 1) before the root object's final 'end'
                        when the form has no such component. Without -Dfm: write the whole block to -OutFile.
    -Glyph <Object>.<Property>
                        With -Dfm: set that TdxSmartGlyph property of 'object <Object>: ...' to the single -Path file,
                        replacing a previous value. Example: -Glyph dxRibbon1.ApplicationButton.Glyph
                        Add -GlyphSize 16 to draw a library SVG (32x32 viewBox) at 16x16 where the control uses
                        the glyph's own size (buttons, edit buttons, layout captions, grid headers).
    -Items              Write only the 'item ... end' entries to -OutFile (for manual merging).

  Prints the resulting image index of every added file ("<index>  <file name>"). The .dfm keeps its encoding and line
  breaks. Add the matching field (Delphi: cxImageList1: TcxImageList; C++: TcxImageList *cxImageList1;) and the
  cxImageList/cxGraphics units to the form unit yourself when the script creates a new image list.

.PARAMETER Path
  Icon files, comma-separated in one quoted string (paths may contain spaces). .svg, .png, .bmp, .jpg/.jpeg, .gif
  (the raw file bytes are stored; no conversion needed).
.PARAMETER Dfm
  Text .dfm file to edit in place.
.PARAMETER GlyphSize
  -Glyph only: also write <Prop>.SourceHeight/SourceWidth = <n> (the size the glyph is drawn at, before DPI scaling).
.PARAMETER Size
  Image list Width/Height for a new list (default 16). SVG icons scale to any size; PNG icons should match it.
.PARAMETER Left
  Designer position of a new image list (default 24).
.PARAMETER Top
  Designer position of a new image list (default 24).
.PARAMETER OutFile
  Output file for -Items, or for -ImageList without -Dfm.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File icons-to-dfm.ps1 -Dfm Main.dfm -ImageList ilIcons -Path "C:\...\Actions\New.svg,C:\...\Actions\Open.svg"
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File icons-to-dfm.ps1 -Dfm Main.dfm -Glyph dxRibbon1.ApplicationButton.Glyph -Path "C:\...\DevAV\Actions\About.svg"
#>
[CmdletBinding(PositionalBinding = $false)]
param(
  [Parameter(Mandatory = $true)][string[]]$Path,
  [string]$Dfm,
  [string]$ImageList,
  [string]$Glyph,
  [switch]$Items,
  [int]$Size = 16,
  [int]$GlyphSize = 0,
  [int]$Left = 24,
  [int]$Top = 24,
  [string]$OutFile
)

$ErrorActionPreference = 'Stop'

function Fail([string]$Message) { Write-Output "FAIL: $Message"; exit 1 }

$files = @($Path | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ })
foreach ($f in $files) {
  if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { Fail "file not found: $f" }
  if ([IO.Path]::GetExtension($f).ToLowerInvariant() -notin '.svg', '.png', '.bmp', '.jpg', '.jpeg', '.gif') { Fail "only .svg, .png, .bmp, .jpg, .jpeg, and .gif are supported: $f" }
}
$modes = @($ImageList, $Glyph, $(if ($Items) { 'x' })) | Where-Object { $_ }
if ($modes.Count -ne 1) { Fail 'pass exactly one of -ImageList <Name>, -Glyph <Object>.<Property>, -Items' }
if ($Glyph -and $files.Count -ne 1) { Fail '-Glyph takes exactly one -Path file' }
if (-not $Dfm -and -not $OutFile) { Fail 'pass -Dfm <form.dfm> (edit in place) or -OutFile <file>' }
if ($Glyph -and -not $Dfm) { Fail '-Glyph needs -Dfm' }

# <name> = { hex } lines: 32 bytes (64 hex digits) per line, indented two spaces deeper than the property.
function Format-Binary([string]$Indent, [string]$Name, [byte[]]$Bytes) {
  $hex = [BitConverter]::ToString($Bytes).Replace('-', '')
  $lines = @("$Indent$Name = {")
  for ($i = 0; $i -lt $hex.Length; $i += 64) { $lines += "$Indent  " + $hex.Substring($i, [Math]::Min(64, $hex.Length - $i)) }
  $lines[-1] += '}'
  return $lines
}

function Format-Item([string]$Indent, [string]$File) {
  $class = if ([IO.Path]::GetExtension($File).ToLowerInvariant() -eq '.png') { 'TdxPNGImage' } else { 'TdxSmartImage' }
  $lines = @("${Indent}item", "$Indent  ImageClass = '$class'")
  $lines += Format-Binary "$Indent  " 'Image.Data' ([IO.File]::ReadAllBytes($File))
  $lines += "${Indent}end"
  return $lines
}

function Format-ImageList([string]$Indent, [string]$Name) {
  $lines = @("${Indent}object ${Name}: TcxImageList", "$Indent  SourceDPI = 96")
  if ($Size -ne 16) { $lines += "$Indent  Height = $Size", "$Indent  Width = $Size" }
  $lines += "$Indent  FormatVersion = 1", "$Indent  Left = $Left", "$Indent  Top = $Top", "$Indent  ImageInfo = <"
  foreach ($f in $files) { $lines += Format-Item "$Indent    " $f }
  $lines[-1] += '>'
  $lines += "${Indent}end"
  return $lines
}

function Write-IndexMap([int]$First) {
  for ($i = 0; $i -lt $files.Count; $i++) { Write-Output ('{0,4}  {1}' -f ($First + $i), [IO.Path]::GetFileName($files[$i])) }
}

if (-not $Dfm) {
  $text = if ($Items) { foreach ($f in $files) { Format-Item '      ' $f } } else { Format-ImageList '  ' $ImageList }
  [IO.File]::WriteAllLines($OutFile, [string[]]$text, [Text.Encoding]::ASCII)
  Write-Output "Wrote $OutFile"
  Write-IndexMap 0
  exit 0
}

# Edit the .dfm in place, keeping its encoding (UTF-8 BOM or ANSI) and line breaks.
if (-not (Test-Path -LiteralPath $Dfm -PathType Leaf)) { Fail "dfm not found: $Dfm" }
$raw = [IO.File]::ReadAllBytes($Dfm)
if ($raw.Length -ge 4 -and $raw[0] -eq 0x54 -and $raw[1] -eq 0x50 -and $raw[2] -eq 0x46 -and $raw[3] -eq 0x30) { Fail "$Dfm is a binary .dfm; convert it to text first" }
$utf8Bom = $raw.Length -ge 3 -and $raw[0] -eq 0xEF -and $raw[1] -eq 0xBB -and $raw[2] -eq 0xBF
$encoding = if ($utf8Bom) { New-Object Text.UTF8Encoding($true) } else { [Text.Encoding]::Default }
$content = $encoding.GetString($raw)
if ($utf8Bom -and $content.Length -gt 0 -and $content[0] -eq [char]0xFEFF) { $content = $content.Substring(1) }
$newline = if ($content.Contains("`r`n")) { "`r`n" } else { "`n" }
$lines = New-Object System.Collections.Generic.List[string]
$lines.AddRange([string[]]($content -split "\r?\n"))
while ($lines.Count -and $lines[$lines.Count - 1] -eq '') { $lines.RemoveAt($lines.Count - 1) }

function Get-Indent([string]$Line) { $Line.Length - $Line.TrimStart(' ').Length }

# Index of the 'end' that closes the object/inherited/inline block opened at $Start.
function Find-BlockEnd([int]$Start) {
  $ind = Get-Indent $lines[$Start]
  for ($i = $Start + 1; $i -lt $lines.Count; $i++) {
    if ((Get-Indent $lines[$i]) -eq $ind -and $lines[$i].Trim() -eq 'end') { return $i }
  }
  Fail "no closing 'end' for line $($Start + 1): $($lines[$Start].Trim())"
}

function Find-Object([string]$Name) {
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match "^\s*(object|inherited|inline)\s+$([regex]::Escape($Name))\s*:\s*(\w+)") { return @($i, $Matches[2]) }
  }
  return $null
}

function Save-Dfm {
  $out = ($lines -join $newline) + $newline
  [IO.File]::WriteAllBytes($Dfm, $encoding.GetPreamble() + $encoding.GetBytes($out))
}

if ($Glyph) {
  $dot = $Glyph.IndexOf('.')
  if ($dot -lt 1) { Fail '-Glyph must be <Object>.<Property>, e.g. dxBarLargeButton1.LargeGlyph' }
  $objName = $Glyph.Substring(0, $dot); $prop = $Glyph.Substring($dot + 1)
  $found = Find-Object $objName
  if (-not $found) { Fail "no 'object ${objName}: ...' in $Dfm" }
  $start = $found[0]; $end = Find-BlockEnd $start
  $propIndent = ' ' * ((Get-Indent $lines[$start]) + 2)
  # Remove a previous <Prop>.SourceDPI / .SourceWidth / .SourceHeight / .Data value among this object's own property lines.
  $i = $start + 1
  while ($i -lt $end) {
    $t = $lines[$i]
    if ((Get-Indent $t) -eq $propIndent.Length -and $t.Trim() -match "^$([regex]::Escape($prop))\.(SourceDPI|SourceWidth|SourceHeight|Data)\s*=") {
      $lines.RemoveAt($i); $end--
      if ($t.Trim().EndsWith('{')) { while ($i -lt $end -and -not $lines[$i].TrimEnd().EndsWith('}')) { $lines.RemoveAt($i); $end-- }; $lines.RemoveAt($i); $end-- }
      continue
    }
    if ($t -match '^\s*(object|inherited|inline)\s') { break }
    $i++
  }
  $new = @("$propIndent$prop.SourceDPI = 96")
  if ($GlyphSize -gt 0) { $new += "$propIndent$prop.SourceHeight = $GlyphSize", "$propIndent$prop.SourceWidth = $GlyphSize" }
  $new += Format-Binary $propIndent "$prop.Data" ([IO.File]::ReadAllBytes($files[0]))
  $lines.InsertRange($start + 1, [string[]]$new)
  Save-Dfm
  Write-Output "Set $Glyph in $Dfm from $([IO.Path]::GetFileName($files[0])) (class $($found[1]))"
  exit 0
}

if ($Items) {
  $text = foreach ($f in $files) { Format-Item '      ' $f }
  if (-not $OutFile) { Fail '-Items needs -OutFile' }
  [IO.File]::WriteAllLines($OutFile, [string[]]$text, [Text.Encoding]::ASCII)
  Write-Output "Wrote $OutFile"
  Write-IndexMap 0
  exit 0
}

# -ImageList: append to an existing list or create one.
$found = Find-Object $ImageList
if ($found) {
  if ($found[1] -ne 'TcxImageList') { Fail "$ImageList is a $($found[1]), not a TcxImageList" }
  $start = $found[0]; $end = Find-BlockEnd $start
  $ind = Get-Indent $lines[$start]
  $infoLine = -1
  for ($i = $start + 1; $i -lt $end; $i++) {
    $t = $lines[$i]
    if ((Get-Indent $t) -ne $ind + 2) { continue }
    if ($t.Trim() -match '^Bitmap\s*=') { Fail "$ImageList stores its images in the legacy Bitmap format; create a new image list (-ImageList <NewName>) instead of mixing formats" }
    if ($t.Trim() -match '^ImageInfo\s*=') { $infoLine = $i }
  }
  $itemIndent = ' ' * ($ind + 4)
  $newItems = foreach ($f in $files) { Format-Item $itemIndent $f }
  if ($infoLine -lt 0) {
    $newItems = @($newItems); $newItems[-1] += '>'
    $lines.InsertRange($end, [string[]](@((' ' * ($ind + 2)) + 'ImageInfo = <') + $newItems))
    $first = 0
  } else {
    # Find the closing 'end>' of the collection and count the existing items.
    $close = -1; $count = 0
    for ($i = $infoLine + 1; $i -lt $end; $i++) {
      if ((Get-Indent $lines[$i]) -ne $ind + 4) { continue }
      $t = $lines[$i].Trim()
      if ($t -eq 'item') { $count++ }
      if ($t -eq 'end>') { $close = $i; break }
    }
    if ($lines[$infoLine].Trim() -match '<>\s*$') {
      $newItems = @($newItems); $newItems[-1] += '>'
      $lines[$infoLine] = $lines[$infoLine] -replace '<>\s*$', '<'
      $lines.InsertRange($infoLine + 1, [string[]]$newItems)
    } elseif ($close -lt 0) {
      Fail "cannot find the end of $ImageList.ImageInfo"
    } else {
      $newItems = @($newItems); $newItems[-1] += '>'
      $lines[$close] = $lines[$close].Replace('end>', 'end')
      $lines.InsertRange($close + 1, [string[]]$newItems)
    }
    $first = $count
  }
  Save-Dfm
  Write-Output "Appended $($files.Count) image(s) to $ImageList in $Dfm"
  Write-IndexMap $first
  exit 0
}

# New list: insert before the root object's final 'end'.
$rootEnd = -1
for ($i = $lines.Count - 1; $i -ge 0; $i--) { if ($lines[$i] -eq 'end') { $rootEnd = $i; break } }
if ($rootEnd -lt 0) { Fail "no root 'end' line in $Dfm" }
$lines.InsertRange($rootEnd, [string[]](Format-ImageList '  ' $ImageList))
Save-Dfm
Write-Output "Created $ImageList (TcxImageList, $Size x $Size) in $Dfm - add the field '${ImageList}: TcxImageList' to the form class and cxImageList, cxGraphics to uses"
Write-IndexMap 0
