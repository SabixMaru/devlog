<#
.SYNOPSIS
  Scan every git repo in your developer folder and show the REAL commits you
  made today. Use it to remember what you actually did before you `ship` a summary.

.EXAMPLE
  .\draft-today.ps1
  .\draft-today.ps1 -Days 3      # look back further
#>
param(
    [int]$Days = 0   # 0 = since midnight today
)

$ErrorActionPreference = 'SilentlyContinue'
$root  = Split-Path $PSScriptRoot -Parent      # the developer folder
$since = if ($Days -gt 0) { "$Days days ago" } else { 'midnight' }

Write-Host ""
Write-Host "Real commits since $since across $root" -ForegroundColor Cyan
Write-Host ("-" * 60)

$found = $false
Get-ChildItem -Path $root -Directory | ForEach-Object {
    $gitDir = Join-Path $_.FullName '.git'
    if (Test-Path $gitDir) {
        $log = git -C $_.FullName log --since="$since" --pretty=format:'  %h %s' 2>$null
        if ($log) {
            $found = $true
            Write-Host ""
            Write-Host "[$($_.Name)]" -ForegroundColor Yellow
            $log | ForEach-Object { Write-Host $_ }
        }
    }
}

Write-Host ""
if (-not $found) {
    Write-Host "No commits yet today. If you did real work, go commit it — then log the highlight." -ForegroundColor DarkGray
} else {
    Write-Host "^ Skim that, then run:  .\ship.ps1 ""<the one-line highlight>""" -ForegroundColor Green
}
Write-Host ""
