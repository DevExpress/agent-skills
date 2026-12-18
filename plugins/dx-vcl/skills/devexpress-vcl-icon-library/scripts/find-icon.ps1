<#
.SYNOPSIS
  Finds icons in the installed DevExpress Icon Library (and registered custom icon collections) by name.

.DESCRIPTION
  The Icon Library is a folder tree: <Library>\<Collection>\<Category>\<Name>.svg | <Name>_16x16.png | <Name>_32x32.png.
  The script locates the library from the DXVCL environment variable that the DevExpress VCL installer creates
  (<DXVCL>\ExpressLibrary\Sources\Icon Library), adds custom collections registered under
  HKCU\SOFTWARE\Developer Express\IconLibrary\Collections, and prints matching icon files, best match first:
  exact name before partial match, SVG before PNG, the 'SVG Images' collection before 'DevAV' before the others,
  general-purpose categories (Actions, Edit, Save, Print, ...) before product/demo-specific ones (RichEdit,
  Spreadsheet, Outlook Inspired, XAF, ...). Byte-identical copies in other categories are collapsed into one line.
  Same-named icons in different categories are often different drawings: pick from the general category unless
  the UI belongs to that product area.

.PARAMETER Query
  One or more queries, comma-separated in one quoted string ('New,Open,Save As'). Each query is searched
  separately. Words inside one query must all occur in the icon name (case-insensitive): 'save all' finds SaveAll.svg.

.PARAMETER Collection
  Search only these collections, comma-separated folder names ('SVG Images,DevAV').

.PARAMETER Category
  Search only these categories, comma-separated folder names ('Actions,Print').

.PARAMETER Format
  svg (default) | png | all. PNG icons come in _16x16 and _32x32 variants.

.PARAMETER Exact
  Report only icons whose name equals the query (without the extension and the _16x16/_32x32 suffix), or whose
  name is <Prefix>_<query> (the 'Icon Builder' category names icons Actions_Settings, Business_Report, ...).

.PARAMETER Max
  Maximum number of results per query (default 10).

.PARAMETER ListCategories
  Print every collection and category with its icon counts instead of searching.

.PARAMETER Root
  Icon Library folder; overrides the DXVCL lookup.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File find-icon.ps1 -Query 'New,Open,Save,Save As,Print' -Exact
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File find-icon.ps1 -Query export -Category Export -Max 30
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File find-icon.ps1 -ListCategories
#>
[CmdletBinding(PositionalBinding = $false)]
param(
  [string[]]$Query,
  [string[]]$Collection,
  [string[]]$Category,
  [ValidateSet('svg', 'png', 'all')][string]$Format = 'svg',
  [switch]$Exact,
  [int]$Max = 10,
  [switch]$ListCategories,
  [string]$Root
)

$ErrorActionPreference = 'Stop'

# powershell -File passes arrays as plain strings: accept 'a,b,c' and split it.
function Split-List([string[]]$Values) { @($Values | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
$Query = Split-List $Query
$Collection = Split-List $Collection
$Category = Split-List $Category

function Get-LibraryRoot {
  if ($Root) { return $Root }
  $dx = $env:DXVCL
  if (-not $dx) {
    foreach ($scope in 'User', 'Machine') {
      $dx = [Environment]::GetEnvironmentVariable('DXVCL', $scope)
      if ($dx) { break }
    }
  }
  $candidates = @()
  if ($dx) { $candidates += Join-Path $dx 'ExpressLibrary\Sources\Icon Library' }
  $candidates += Join-Path ${env:ProgramFiles(x86)} 'DevExpress\VCL\ExpressLibrary\Sources\Icon Library'
  foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
  return $null
}

# Collection folders: built-in ones under the library root, plus registered custom collections.
$collections = @()
$libRoot = Get-LibraryRoot
if ($libRoot) {
  $collections += Get-ChildItem -LiteralPath $libRoot -Directory | ForEach-Object { [pscustomobject]@{ Name = $_.Name; Path = $_.FullName; Custom = $false } }
}
$regKey = 'HKCU:\SOFTWARE\Developer Express\IconLibrary\Collections'
if (Test-Path $regKey) {
  $props = Get-ItemProperty $regKey
  foreach ($p in $props.PSObject.Properties) {
    if ($p.Name -like 'PS*') { continue }
    foreach ($v in @($p.Value, $p.Name)) {
      if ($v -is [string] -and $v -and (Test-Path -LiteralPath $v -PathType Container)) {
        $collections += [pscustomobject]@{ Name = (Split-Path $v -Leaf); Path = $v; Custom = $true }
        break
      }
    }
  }
}
if (-not $collections) {
  Write-Output 'FAIL: DevExpress Icon Library not found. Expected <DXVCL>\ExpressLibrary\Sources\Icon Library; pass -Root <folder>.'
  exit 1
}
if ($Collection) { $collections = $collections | Where-Object { $Collection -contains $_.Name } }

$collectionRank = @{ 'SVG Images' = 0; 'DevAV' = 1 }
# Categories that hold icons drawn for one product, demo, or designer: ranked after general-purpose categories.
$specificCategories = @('Dashboards', 'DiagramIcons', 'HybridDemoIcons', 'Outlook Inspired', 'PDF Viewer',
  'Report Designer', 'Reports', 'RichEdit', 'Scheduling', 'Snap', 'Spreadsheet', 'Toolbox Items', 'XAF', 'NavBar',
  'CheckEdit', 'Gauge', 'Gauges', 'Function Library', 'Business Objects', 'Maps', 'Opportunities', 'Sales')
$exts = switch ($Format) { 'svg' { @('.svg') } 'png' { @('.png') } default { @('.svg', '.png') } }

# Index: one entry per icon file.
$icons = foreach ($col in $collections) {
  foreach ($catDir in Get-ChildItem -LiteralPath $col.Path -Directory) {
    if ($Category -and ($Category -notcontains $catDir.Name)) { continue }
    foreach ($f in Get-ChildItem -LiteralPath $catDir.FullName -File) {
      $ext = $f.Extension.ToLowerInvariant()
      if ($exts -notcontains $ext) { continue }
      $base = [IO.Path]::GetFileNameWithoutExtension($f.Name)
      $size = ''
      if ($base -match '^(.*)_(\d+x\d+)$') { $base = $Matches[1]; $size = $Matches[2] }
      [pscustomobject]@{
        Name = $base; Size = $size; Ext = $ext; Collection = $col.Name; Category = $catDir.Name; Path = $f.FullName
        Rank = $(if ($col.Custom) { 30 } elseif ($collectionRank.ContainsKey($col.Name)) { 10 * $collectionRank[$col.Name] } else { 20 }) +
          $(if ($specificCategories -contains $catDir.Name) { 15 } else { 0 })
      }
    }
  }
}

if ($ListCategories) {
  if ($libRoot) { Write-Output "Library: $libRoot" }
  $icons | Group-Object Collection, Category | Sort-Object Name | ForEach-Object {
    $svg = @($_.Group | Where-Object Ext -eq '.svg').Count
    $png = @($_.Group | Where-Object Ext -eq '.png').Count
    Write-Output ('{0,-45} svg {1,4}  png {2,4}' -f ($_.Name -replace ', ', '\'), $svg, $png)
  }
  exit 0
}

if (-not $Query) { Write-Output 'Pass -Query <name>[, <name> ...] or -ListCategories.'; exit 1 }

foreach ($q in $Query) {
  $words = @($q -split '\s+' | Where-Object { $_ })
  $joined = ($words -join '')
  $hits = $icons | Where-Object {
    if ($Exact) { $_.Name -ieq $joined -or $_.Name -like "*_$joined" } else { $n = $_.Name; -not ($words | Where-Object { $n -notlike "*$_*" }) }
  } | Sort-Object @{ e = { if ($_.Name -ieq $joined -or $_.Name -like "*_$joined") { 0 } else { 1 } } }, @{ e = { if ($_.Ext -eq '.svg') { 0 } else { 1 } } }, Rank, @{ e = { $_.Name.Length } }, Name, Size
  # Collapse byte-identical copies (the same drawing is often shipped in several categories).
  $seen = @{}; $unique = New-Object System.Collections.Generic.List[object]
  foreach ($h in $hits) {
    $hash = (Get-FileHash -LiteralPath $h.Path -Algorithm MD5).Hash
    if ($seen.ContainsKey($hash)) { $seen[$hash].Copies++ ; continue }
    $h | Add-Member -NotePropertyName Copies -NotePropertyValue 0 -Force   # -Force: the same file can match several queries
    $seen[$hash] = $h; $unique.Add($h)
    if ($unique.Count -ge $Max -and -not $Exact) { break }
  }
  Write-Output "== $q ($(@($hits).Count) files)"
  $unique | Select-Object -First $Max | ForEach-Object {
    $dup = if ($_.Copies) { "  (+$($_.Copies) identical)" } else { '' }
    Write-Output "  $($_.Collection)\$($_.Category)\$($_.Name)$(if ($_.Size) { '_' + $_.Size })$($_.Ext)$dup  ->  $($_.Path)"
  }
}
