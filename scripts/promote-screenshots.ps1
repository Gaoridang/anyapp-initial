<#
.SYNOPSIS
  Promote CI raw screenshots into screenshots/ with naming rules.

.DESCRIPTION
  Expected raw files (from UITests / artifact):
    home_empty.png
    home_populated.png

  Final names:
    {yyyyMMdd-HHmm}_{phase}_{screen-id}_{state}.png

  Example:
    .\scripts\promote-screenshots.ps1 -SourceDir .tmp-shots -Phase before

.PARAMETER SourceDir
  Directory containing raw PNGs (e.g. downloaded artifact folder).

.PARAMETER Phase
  before | after | raw

.PARAMETER ScreenshotsDir
  Destination folder (default: ./screenshots)

.PARAMETER Timestamp
  Optional fixed timestamp (yyyyMMdd-HHmm). Default: now local.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $true)]
    [ValidateSet("before", "after", "raw")]
    [string]$Phase,

    [string]$ScreenshotsDir = "",

    [string]$Timestamp = ""
)

$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
if (-not $ScreenshotsDir) {
    $ScreenshotsDir = Join-Path $repoRoot "screenshots"
}
$SourceDir = Resolve-Path $SourceDir
New-Item -ItemType Directory -Force -Path $ScreenshotsDir | Out-Null

if (-not $Timestamp) {
    $Timestamp = Get-Date -Format "yyyyMMdd-HHmm"
}

$rawPngs = Get-ChildItem -Path $SourceDir -Filter "*.png" -File
if (-not $rawPngs) {
    throw "No PNG files found in $SourceDir"
}

$promoted = @()
foreach ($file in $rawPngs) {
    # raw name: {screen-id}_{state}.png
    $base = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
    if ($base -notmatch '^(?<screen>[a-z0-9-]+)_(?<state>[a-z0-9-]+)$') {
        Write-Warning "Skip unexpected filename: $($file.Name)"
        continue
    }
    $screen = $Matches.screen
    $state = $Matches.state
    $destName = "{0}_{1}_{2}_{3}.png" -f $Timestamp, $Phase, $screen, $state
    $destPath = Join-Path $ScreenshotsDir $destName
    Copy-Item -Path $file.FullName -Destination $destPath -Force
    $promoted += [pscustomobject]@{
        raw       = $file.Name
        promoted  = $destName
        screen_id = $screen
        state     = $state
        phase     = $Phase
    }
    Write-Host "Promoted $($file.Name) -> $destName"
}

if (-not $promoted) {
    throw "No files matched {screen}_{state}.png pattern in $SourceDir"
}

# Append to screenshots/manifest.md
$manifestPath = Join-Path $ScreenshotsDir "manifest.md"
$ciManifest = Join-Path $SourceDir "ci-manifest.yml"
$runUrl = ""
$gitSha = ""
$device = ""
if (Test-Path $ciManifest) {
    $yaml = Get-Content $ciManifest -Raw
    if ($yaml -match 'run_url:\s*(.+)') { $runUrl = $Matches[1].Trim() }
    if ($yaml -match 'git_sha:\s*(.+)') { $gitSha = $Matches[1].Trim() }
    if ($yaml -match 'device:\s*(.+)') { $device = $Matches[1].Trim() }
}

$lines = @()
if (-not (Test-Path $manifestPath)) {
    $lines += @("# Screenshot manifest", "")
}
$lines += @(
    "## $Timestamp ($Phase)",
    "",
    "- phase: ``$Phase``",
    "- timestamp: ``$Timestamp``",
    "- git_sha: ``$gitSha``",
    "- device: ``$device``",
    "- ci_run_url: $runUrl",
    "- source_dir: ``$SourceDir``",
    "",
    "| raw | promoted | screen_id | state |",
    "|-----|----------|-----------|-------|"
)
foreach ($row in $promoted) {
    $lines += "| ``$($row.raw)`` | ``$($row.promoted)`` | $($row.screen_id) | $($row.state) |"
}
$lines += ""

Add-Content -Path $manifestPath -Value ($lines -join "`n") -Encoding utf8
Write-Host "Updated $manifestPath"
Write-Host "Done. $($promoted.Count) file(s) in $ScreenshotsDir"
