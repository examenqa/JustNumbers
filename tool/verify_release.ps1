# Local pre-release gate. Does not create repositories, publish, sign, or install SDKs.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$FlutterSdk, [switch]$ChecksOnly)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskDart = Join-Path $FlutterSdk 'bin/cache/dart-sdk/bin/dart.exe'
$taskFlutter = Join-Path $FlutterSdk 'bin/cache/flutter_tools.snapshot'
function Invoke-CheckedFlutter {
    param([string[]]$Arguments)
    & $taskDart $taskFlutter @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Flutter gate failed: $($Arguments -join ' ')" }
}
Push-Location -LiteralPath $taskRoot
try {
    $taskExpected = Get-Content -LiteralPath 'toolchain.lock.json' -Raw | ConvertFrom-Json
    $taskVersionText = & $taskDart $taskFlutter --version --machine
    if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect the initialized Flutter SDK.' }
    $taskVersion = $taskVersionText | ConvertFrom-Json
    foreach ($taskField in @('flutterVersion', 'frameworkRevision', 'dartSdkVersion', 'channel')) {
        if ($taskVersion.$taskField -ne $taskExpected.$taskField) {
            throw "Toolchain differs from toolchain.lock.json: $taskField. Review before updating the pin."
        }
    }
    # Enforce hosted-package hashes and refuse silent resolution changes.
    Invoke-CheckedFlutter -Arguments @('pub', 'get', '--enforce-lockfile')
    Invoke-CheckedFlutter -Arguments @('analyze', '--no-pub')
    Invoke-CheckedFlutter -Arguments @('test', '--no-pub')
    if (-not $ChecksOnly) {
        Invoke-CheckedFlutter -Arguments @('build', 'windows', '--release', '--no-pub')
        Invoke-CheckedFlutter -Arguments @('build', 'apk', '--debug', '--no-pub')
        & (Join-Path $PSScriptRoot 'package_windows.ps1')
        & $taskDart run tool/release_inventory.dart
        if ($LASTEXITCODE -ne 0) { throw 'Inventory generation failed.' }
    }
    Write-Host 'Local gate passed. Native acceptance and owned release signing remain separate requirements.'
} finally {
    Pop-Location
}
