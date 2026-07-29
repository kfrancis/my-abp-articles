<#
.SYNOPSIS
Runs restore, build, test, package-alignment, and EF migration checks.
#>

[CmdletBinding()]
param(
    [Parameter()]
    [string]$SolutionDir = ".",

    [Parameter()]
    [switch]$Detailed,

    [Parameter()]
    [switch]$SkipTests
)

$ErrorActionPreference = "Continue"
$resolvedRoot = (Resolve-Path -LiteralPath $SolutionDir).Path
$results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param(
        [string]$Check,
        [ValidateSet("Pass", "Fail", "Warn")]
        [string]$Status,
        [string]$Detail
    )

    $results.Add([pscustomobject]@{
        Check = $Check
        Status = $Status
        Detail = $Detail
    })
}

function Invoke-DotNetGate {
    param(
        [string]$Name,
        [string[]]$Arguments
    )

    $output = & dotnet @Arguments 2>&1
    if ($LASTEXITCODE -eq 0) {
        Add-Result -Check $Name -Status "Pass" -Detail "Command completed successfully."
    }
    else {
        Add-Result -Check $Name -Status "Fail" -Detail "dotnet $($Arguments -join ' ') exited with $LASTEXITCODE."
    }

    if ($Detailed -or $LASTEXITCODE -ne 0) {
        $output | Write-Output
    }
}

Push-Location -LiteralPath $resolvedRoot
try {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw "The dotnet CLI is not available."
    }

    Invoke-DotNetGate -Name "Restore" -Arguments @("restore")
    Invoke-DotNetGate -Name "Build" -Arguments @("build", "--no-restore")

    if ($SkipTests) {
        Add-Result -Check "Tests" -Status "Warn" -Detail "Tests were skipped."
    }
    else {
        Invoke-DotNetGate -Name "Tests" -Arguments @("test", "--no-build")
    }

    $packageOutput = @(dotnet list package 2>$null)
    $abpVersions = @(
        foreach ($line in $packageOutput) {
            if ($line -match '>\s+Volo\.Abp[^\s]*\s+[^\s]+\s+([^\s]+)') {
                $Matches[1]
            }
        }
    ) | Sort-Object -Unique

    if ($abpVersions.Count -eq 1) {
        Add-Result -Check "ABP package alignment" -Status "Pass" -Detail "Resolved version: $($abpVersions[0])."
    }
    elseif ($abpVersions.Count -gt 1) {
        Add-Result -Check "ABP package alignment" -Status "Warn" -Detail "Multiple resolved versions: $($abpVersions -join ', '). Review whether this is intentional."
    }
    else {
        Add-Result -Check "ABP package alignment" -Status "Warn" -Detail "No Volo.Abp packages were detected."
    }

    $migrationDirectories = @(
        Get-ChildItem -LiteralPath $resolvedRoot -Recurse -Directory -Filter "Migrations" |
            Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' }
    )
    if ($migrationDirectories.Count -gt 0) {
        Add-Result -Check "EF Core model drift" -Status "Warn" -Detail "Run 'dotnet ef migrations has-pending-model-changes' with the correct EF and startup projects."
    }
    else {
        Add-Result -Check "EF Core model drift" -Status "Warn" -Detail "No migrations directory was detected; verify the solution's persistence strategy."
    }

    $results | Format-Table -AutoSize | Out-String | Write-Output

    $failed = @($results | Where-Object Status -eq "Fail")
    if ($failed.Count -gt 0) {
        exit 1
    }
}
finally {
    Pop-Location
}
