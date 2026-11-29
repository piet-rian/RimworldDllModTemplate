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
    exit $formatExitCode
}

dotnet build $project -c Release -p:EnforceCodeStyleInBuild=true -warnaserror "-p:RimWorldDir=$gamePath" "-p:HarmonyDir=$harmonyPath"
exit $LASTEXITCODE
