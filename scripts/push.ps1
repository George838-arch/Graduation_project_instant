<#
.SYNOPSIS
    Bumps the app build number, runs the checks, commits and pushes.

.DESCRIPTION
    Default flow:
      1. Increment the "+N" build number in pubspec.yaml (so every push is a new version).
      2. Run `flutter analyze` and `flutter test`.
      3. `git add -A`, commit with a dated message and push to origin/main.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts/push.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts/push.ps1 -Message "Cart coupon fix"

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts/push.ps1 -SkipChecks -NoVersionBump
#>
param(
    [string]$Message = '',
    [string]$Branch = 'main',
    [switch]$SkipChecks,
    [switch]$NoVersionBump
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

Write-Host "Repo: $repoRoot" -ForegroundColor Cyan

# --- 1. Version bump -------------------------------------------------------
$pubspecPath = Join-Path $repoRoot 'pubspec.yaml'
if (-not $NoVersionBump -and (Test-Path $pubspecPath)) {
    $content = [System.IO.File]::ReadAllText($pubspecPath)
    $pattern = '(?m)^version:[ \t]*(\d+\.\d+\.\d+)\+(\d+)[ \t]*$'
    $match = [regex]::Match($content, $pattern)

    if ($match.Success) {
        $nextBuild = [int]$match.Groups[2].Value + 1
        $newVersion = "$($match.Groups[1].Value)+$nextBuild"
        $content = [regex]::Replace($content, $pattern, "version: $newVersion")
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($pubspecPath, $content, $utf8NoBom)
        Write-Host "Version bumped to $newVersion" -ForegroundColor Green
    } else {
        Write-Warning 'Could not read version from pubspec.yaml; skipping bump.'
    }
}

# --- 2. Checks -------------------------------------------------------------
if (-not $SkipChecks) {
    Write-Host 'Running flutter analyze...' -ForegroundColor Cyan
    flutter analyze
    if ($LASTEXITCODE -ne 0) {
        throw 'flutter analyze failed. Nothing was committed.'
    }

    Write-Host 'Running flutter test...' -ForegroundColor Cyan
    flutter test
    if ($LASTEXITCODE -ne 0) {
        throw 'flutter test failed. Nothing was committed.'
    }
}

# --- 3. Commit + push ------------------------------------------------------
git add -A

$staged = @(git diff --cached --name-only)
if ($staged.Count -eq 0) {
    Write-Host 'Working tree is clean - nothing to push.' -ForegroundColor Yellow
    exit 0
}

if ([string]::IsNullOrWhiteSpace($Message)) {
    $Message = "Daily update $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
}

git commit -m $Message
if ($LASTEXITCODE -ne 0) {
    throw 'git commit failed.'
}

git push origin $Branch
if ($LASTEXITCODE -ne 0) {
    throw 'git push failed. Check your GitHub credentials and network.'
}

Write-Host "Pushed to origin/$Branch : $Message" -ForegroundColor Green
