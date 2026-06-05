<#
.SYNOPSIS
  Log a real thing you shipped/learned, then commit + push it so it counts
  toward your GitHub contribution graph.

.EXAMPLE
  .\ship.ps1 "Fixed case-sensitive pinyin compare in homhom tone game"
  .\ship.ps1            # prompts you for the entry
#>
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Message
)

$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
Set-Location $repo

$entry = ($Message -join ' ').Trim()
if ([string]::IsNullOrWhiteSpace($entry)) {
    $entry = (Read-Host "What did you ship/learn today?").Trim()
}
if ([string]::IsNullOrWhiteSpace($entry)) {
    Write-Host "Nothing to log. Bailing." -ForegroundColor Yellow
    exit 1
}

$today  = Get-Date -Format 'yyyy-MM-dd'
$logPath = Join-Path $repo 'LOG.md'
$lines  = Get-Content $logPath -Encoding UTF8

$marker = '<!-- ship.ps1 inserts new entries directly below this line -->'
$markerIdx = ($lines | Select-String -SimpleMatch $marker | Select-Object -First 1).LineNumber - 1
if ($null -eq $markerIdx -or $markerIdx -lt 0) { throw "Marker line not found in LOG.md" }

$todayHeading = "## $today"
$headingIdx = -1
for ($i = $markerIdx + 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq $todayHeading) { $headingIdx = $i; break }
    if ($lines[$i] -match '^## \d{4}-\d{2}-\d{2}') { break }  # a different day starts; stop
}

if ($headingIdx -ge 0) {
    # Append a bullet at the end of today's existing block
    $insertAt = $lines.Count
    for ($i = $headingIdx + 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^## \d{4}-\d{2}-\d{2}') { $insertAt = $i; break }
    }
    # back up over trailing blank lines
    while ($insertAt -gt 0 -and [string]::IsNullOrWhiteSpace($lines[$insertAt - 1])) { $insertAt-- }
    $new = @()
    $new += $lines[0..($insertAt - 1)]
    $new += "- $entry"
    if ($insertAt -le $lines.Count - 1) { $new += $lines[$insertAt..($lines.Count - 1)] }
    $lines = $new
} else {
    # Fresh day: new heading right below the marker (newest on top)
    $block = @("", $todayHeading, "- $entry")
    $new = @()
    $new += $lines[0..$markerIdx]
    $new += $block
    if ($markerIdx -le $lines.Count - 2) { $new += $lines[($markerIdx + 1)..($lines.Count - 1)] }
    $lines = $new
}

Set-Content -Path $logPath -Value $lines -Encoding utf8

git add LOG.md | Out-Null
git commit -m "log: $entry" | Out-Null
Write-Host "Logged OK:  $entry" -ForegroundColor Green

# Push only if a remote is configured; otherwise just commit locally.
$hasRemote = (git remote) -contains 'origin'
if ($hasRemote) {
    git push -q
    Write-Host "Pushed to GitHub - that's a real green square." -ForegroundColor Green
} else {
    Write-Host "(No 'origin' remote yet - committed locally. Add a remote to push.)" -ForegroundColor DarkGray
}
