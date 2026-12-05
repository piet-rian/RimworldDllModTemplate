[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Mandatory)]
    [string]$ModDirectory
)

$ErrorActionPreference = 'Stop'
$destination = Get-Item -LiteralPath $ModDirectory
if ($destination -isnot [IO.DirectoryInfo]) {
    throw "Mod deployment path is not a directory: $ModDirectory"
}

$sourceRoot = [IO.Path]::GetFullPath($PSScriptRoot)
$destinationRoot = $destination.FullName
if ($sourceRoot -eq $destinationRoot) {
    throw "Specify the deployed Mod directory: $destinationRoot"
}

$assembliesPath = Join-Path $sourceRoot '1.7/Core/Assemblies'
if (-not (Test-Path -LiteralPath $assembliesPath -PathType Container)) {
    throw "Build the Mod first. Assembly directory is missing: $assembliesPath"
}
$assemblies = @(Get-ChildItem -LiteralPath $assembliesPath -Filter '*.dll' -File)
if ($assemblies.Count -eq 0) {
    throw "Build the Mod first. No DLLs found in: $assembliesPath"
}

$loadFoldersPath = Join-Path $sourceRoot 'LoadFolders.xml'
if (-not (Test-Path -LiteralPath $loadFoldersPath -PathType Leaf)) {
    throw "Source LoadFolders.xml is missing: $loadFoldersPath"
}

function Get-ModFiles([string]$root) {
    $loadFolders = Join-Path $root 'LoadFolders.xml'
    if (Test-Path -LiteralPath $loadFolders -PathType Leaf) {
        Get-Item -LiteralPath $loadFolders
    }

    foreach ($folderName in 'About', '1.7', 'Sounds', 'Textures', 'Assemblies', 'Defs', 'Languages', 'Patches') {
        $folderPath = Join-Path $root $folderName
        if (Test-Path -LiteralPath $folderPath -PathType Container) {
            Get-ChildItem -LiteralPath $folderPath -Recurse -File |
                Where-Object { $_.Extension -in '.dll', '.xml' }
        }
    }
}

$files = @(Get-ModFiles $sourceRoot)
$sourcePrefix = $sourceRoot + [IO.Path]::DirectorySeparatorChar
$destinationPrefix = $destinationRoot + [IO.Path]::DirectorySeparatorChar
$expectedPaths = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$failures = @(foreach ($file in $files) {
    $relativePath = $file.FullName.Substring($sourcePrefix.Length)
    [void]$expectedPaths.Add($relativePath)
    $deployedPath = Join-Path $destinationRoot $relativePath
    if (-not (Test-Path -LiteralPath $deployedPath -PathType Leaf)) {
        "Missing: $relativePath"
        continue
    }

    $sourceHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    $deployedHash = (Get-FileHash -LiteralPath $deployedPath -Algorithm SHA256).Hash
    if ($sourceHash -ne $deployedHash) {
        "Hash mismatch: $relativePath"
    }
})

$failures += @(foreach ($file in Get-ModFiles $destinationRoot) {
    $relativePath = $file.FullName.Substring($destinationPrefix.Length)
    if (-not $expectedPaths.Contains($relativePath)) {
        "Unexpected: $relativePath"
    }
})

if ($failures) {
    throw ("Deployment verification failed: $destinationRoot" + [Environment]::NewLine +
        ($failures -join [Environment]::NewLine))
}

Write-Output "Verified deployment ($($files.Count) DLL/XML files): $destinationRoot"
