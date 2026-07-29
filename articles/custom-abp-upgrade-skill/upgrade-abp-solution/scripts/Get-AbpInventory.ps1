<#
.SYNOPSIS
Reports ABP packages, SDK information, target frameworks, and frontend manifests.
#>

[CmdletBinding()]
param(
    [Parameter()]
    [string]$SolutionDir = "."
)

$ErrorActionPreference = "Stop"
$resolvedRoot = (Resolve-Path -LiteralPath $SolutionDir).Path

Push-Location -LiteralPath $resolvedRoot
try {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw "The dotnet CLI is not available."
    }

    Write-Output "Solution root: $resolvedRoot"
    Write-Output ".NET SDK: $(dotnet --version)"

    $globalJson = Join-Path $resolvedRoot "global.json"
    if (Test-Path -LiteralPath $globalJson) {
        Write-Output "global.json: present"
        Get-Content -LiteralPath $globalJson
    }
    else {
        Write-Output "global.json: not found"
    }

    Write-Output "`nABP-related NuGet packages:"
    $projectFiles = Get-ChildItem -LiteralPath $resolvedRoot -Recurse -Filter "*.csproj" |
        Where-Object { $_.FullName -notmatch '[\\/](bin|obj)[\\/]' }

    if ($projectFiles.Count -eq 0) {
        Write-Output "  No project files found."
    }
    else {
        $packageOutput = dotnet list package --include-transitive 2>&1
        $packageOutput |
            Where-Object { $_ -match 'Volo\.(Abp|CmsKit|Docs|Blogging)' } |
            ForEach-Object { Write-Output $_ }
    }

    Write-Output "`nTarget frameworks:"
    foreach ($project in $projectFiles) {
        [xml]$projectXml = Get-Content -LiteralPath $project.FullName -Raw
        $frameworks = @($projectXml.Project.PropertyGroup.TargetFramework) +
            @($projectXml.Project.PropertyGroup.TargetFrameworks) |
            Where-Object { $_ }

        foreach ($framework in $frameworks) {
            $relativePath = [System.IO.Path]::GetRelativePath($resolvedRoot, $project.FullName)
            Write-Output "  $relativePath`: $framework"
        }
    }

    Write-Output "`nFrontend manifests:"
    $packageFiles = Get-ChildItem -LiteralPath $resolvedRoot -Recurse -Filter "package.json" |
        Where-Object { $_.FullName -notmatch '[\\/](node_modules|bin|obj)[\\/]' }

    if ($packageFiles.Count -eq 0) {
        Write-Output "  No package.json files found."
    }
    else {
        foreach ($packageFile in $packageFiles) {
            Write-Output "  $([System.IO.Path]::GetRelativePath($resolvedRoot, $packageFile.FullName))"
        }
    }
}
finally {
    Pop-Location
}
