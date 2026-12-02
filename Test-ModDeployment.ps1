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

$files = @(
    $metadata = Join-Path $sourceRoot 'LoadFolders.xml'
    Get-Item -LiteralPath $metadata
    foreach ($folderName in 'About', '1.7', 'Sounds', 'Textures') {
        $folderPath = Join-Path $sourceRoot $folderName
        if (Test-Path -LiteralPath $folderPath -PathType Container) {
            Get-ChildItem -LiteralPath $folderPath -Recurse -File |
                Where-Object { $_.Extension -in '.dll', '.xml' }
        }
    }
)

$sourcePrefix = $sourceRoot + [IO.Path]::DirectorySeparatorChar
$failures = foreach ($file in $files) {
    $relativePath = $file.FullName.Substring($sourcePrefix.Length)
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
}

if ($failures) {
    throw ("Deployment verification failed: $destinationRoot" + [Environment]::NewLine +
        ($failures -join [Environment]::NewLine))
}

Write-Output "Verified deployment ($($files.Count) DLL/XML files): $destinationRoot"
