<#
.SYNOPSIS
Records dependency and Git state before an ABP upgrade.
.DESCRIPTION
This script does not back up a database. Confirm a separate database backup
before applying schema changes.
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter()]
    [string]$SolutionDir = ".",

    [Parameter()]
    [string]$OutputDir = ".upgrade-snapshots",

    [Parameter()]
    [switch]$AllowDirty
)

$ErrorActionPreference = "Stop"
$resolvedRoot = (Resolve-Path -LiteralPath $SolutionDir).Path
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$snapshotRoot = if ([System.IO.Path]::IsPathRooted($OutputDir)) {
    $OutputDir
}
else {
    Join-Path $resolvedRoot $OutputDir
}
$snapshotPath = Join-Path $snapshotRoot $timestamp

Push-Location -LiteralPath $resolvedRoot
try {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw "Git is not available."
    }

    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "The solution directory is not inside a Git worktree."
    }

    $status = @(git status --porcelain)
    if ($status.Count -gt 0 -and -not $AllowDirty) {
        throw "The working tree is not clean. Commit or stash changes, or rerun with -AllowDirty after reviewing them."
    }

    if (-not $PSCmdlet.ShouldProcess($snapshotPath, "Create pre-upgrade snapshot and Git restore branch")) {
        return
    }

    New-Item -ItemType Directory -Path $snapshotPath -Force | Out-Null

    $commit = git rev-parse HEAD
    $currentBranch = git branch --show-current
    $restoreBranch = "backup/pre-abp-upgrade-$timestamp"

    git branch $restoreBranch $commit
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to create restore branch $restoreBranch."
    }

    dotnet list package --include-transitive |
        Out-File -LiteralPath (Join-Path $snapshotPath "packages-before.txt") -Encoding utf8
    git status --short |
        Out-File -LiteralPath (Join-Path $snapshotPath "git-status-before.txt") -Encoding utf8

    foreach ($fileName in @("global.json", "Directory.Build.props", "Directory.Build.targets", "Directory.Packages.props")) {
        $source = Join-Path $resolvedRoot $fileName
        if (Test-Path -LiteralPath $source) {
            Copy-Item -LiteralPath $source -Destination $snapshotPath
        }
    }

    @"
# Pre-Upgrade Snapshot

- Created: $(Get-Date -Format o)
- Solution: $resolvedRoot
- Branch: $currentBranch
- Commit: $commit
- Restore branch: $restoreBranch

This snapshot does not contain a database backup.
"@ | Out-File -LiteralPath (Join-Path $snapshotPath "SNAPSHOT.md") -Encoding utf8

    Write-Output "Snapshot: $snapshotPath"
    Write-Output "Restore branch: $restoreBranch"
    Write-Warning "Confirm a separate database backup before applying migrations."
}
finally {
    Pop-Location
}
