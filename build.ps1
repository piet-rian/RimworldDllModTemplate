[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$RimWorldDir = (Join-Path ${env:ProgramFiles(x86)} 'Steam/steamapps/common/RimWorld'),
    [string]$HarmonyDir = (Join-Path ${env:ProgramFiles(x86)} 'Steam/steamapps/workshop/content/294100/2009463077')
)

$ErrorActionPreference = 'Stop'
$gamePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RimWorldDir)
$harmonyPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($HarmonyDir)
$project = Join-Path $PSScriptRoot 'Source/RimworldDllModTemplate.csproj'

Push-Location -LiteralPath $PSScriptRoot
try {
    dotnet format whitespace . --folder --include Source/ --verify-no-changes
    $formatExitCode = $LASTEXITCODE
} finally {
    Pop-Location
}
if ($formatExitCode -ne 0) {
    Write-Output "Whitespace check failed (exit code $formatExitCode). See the diagnostics above."
    exit $formatExitCode
}

$logPath = Join-Path ([IO.Path]::GetTempPath()) ("rimworld-mod-build-{0}.log" -f [guid]::NewGuid().ToString('N'))
dotnet build $project -c Release --verbosity quiet -p:EnforceCodeStyleInBuild=true -warnaserror "-p:RimWorldDir=$gamePath" "-p:HarmonyDir=$harmonyPath" "-flp:LogFile=$logPath;Verbosity=normal;Encoding=UTF-8"
$buildExitCode = $LASTEXITCODE
if ($buildExitCode -eq 0) {
    Write-Output "Release build succeeded. DLL output: $(Join-Path $PSScriptRoot '1.7/Core/Assemblies')"
} else {
    Write-Output "Release build failed (exit code $buildExitCode)."
}
if (Test-Path -LiteralPath $logPath -PathType Leaf) {
    Write-Output "Build log: $logPath"
}
exit $buildExitCode
