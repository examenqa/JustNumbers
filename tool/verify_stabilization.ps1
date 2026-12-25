# Stabilization verification. No installation, dependency resolution, or data reset.
[CmdletBinding()]
param(
    [ValidateSet('baseline', 'regressions', 'all')]
    [string]$Suite = 'all',
    [string]$FlutterSdk
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Expected failing regressions must retain their native exit codes.
$PSNativeCommandUseErrorActionPreference = $false

$taskRoot = Split-Path -Parent $PSScriptRoot
if (-not $FlutterSdk) {
    $taskFlutterCommand = Get-Command flutter -ErrorAction Stop
    $FlutterSdk = Split-Path -Parent (Split-Path -Parent $taskFlutterCommand.Source)
}
$taskDart = Join-Path $FlutterSdk 'bin/cache/dart-sdk/bin/dart.exe'
$taskFlutterTool = Join-Path $FlutterSdk 'bin/cache/flutter_tools.snapshot'
foreach ($taskRequiredFile in @($taskDart, $taskFlutterTool)) {
    if (-not (Test-Path -LiteralPath $taskRequiredFile -PathType Leaf)) {
        throw "Flutter SDK is not initialized: $taskRequiredFile"
    }
}

$taskResults = [ordered]@{}
Push-Location -LiteralPath $taskRoot
try {
    & $taskDart $taskFlutterTool analyze --no-pub
    $taskResults['analysis'] = $LASTEXITCODE
    if ($Suite -eq 'all') {
        Write-Host 'FULL SUITE: all tests, no exclusions.'
        & $taskDart $taskFlutterTool test --no-pub
        $taskResults['all'] = $LASTEXITCODE
    }
    if ($Suite -eq 'baseline') {
        Write-Host 'BASELINE ONLY: excludes explicitly tagged stabilization regressions.'
        & $taskDart $taskFlutterTool test --no-pub --exclude-tags stabilization
        $taskResults['baseline'] = $LASTEXITCODE
    }
    if ($Suite -eq 'regressions') {
        Write-Host 'REGRESSIONS: desired behavior; no failure is converted to success.'
        & $taskDart $taskFlutterTool test --no-pub test/stabilization
        $taskResults['regressions'] = $LASTEXITCODE
    }
} finally {
    Pop-Location
}
foreach ($taskResult in $taskResults.GetEnumerator()) {
    Write-Host ("{0}: exit {1}" -f $taskResult.Key, $taskResult.Value)
}
if (@($taskResults.Values | Where-Object { $_ -ne 0 }).Count -gt 0) {
    exit 1
}
exit 0
