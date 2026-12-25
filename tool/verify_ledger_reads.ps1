# Resumable, sequential synthetic acceptance; never opens private application data.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$FlutterSdk,
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]*$')][string]$LoanFixtureChild = 'loan-scale-v2'
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$taskDart = Join-Path $FlutterSdk 'bin/cache/dart-sdk/bin/dart.exe'
$taskFlutter = Join-Path $FlutterSdk 'bin/cache/flutter_tools.snapshot'
$taskRoot = Split-Path -Parent $PSScriptRoot
function Invoke-LedgerRun {
    param([string]$Family, [int]$Size, [string]$Mode, [string]$Label, [switch]$LoanScale)
    $taskChild = if ($LoanScale) { $LoanFixtureChild } else { '' }
    $taskFolder = Join-Path $taskRoot 'build/ledger-read-fixtures'
    if ($LoanScale) { $taskFolder = Join-Path $taskFolder $taskChild }
    $taskStem = if ($Family -eq 'baseline') { 'legacy-prebaseline' } else { 'ledger' }
    $taskSource = Join-Path $taskFolder "$taskStem-$Size.sqlite"
    $taskManifest = "$taskSource.json"
    $taskOutput = Join-Path $taskRoot ".docs/$Label.json"
    $taskEvidence = if ($Mode -eq 'prepare') { $taskManifest } else { $taskOutput }
    if (Test-Path -LiteralPath $taskEvidence) {
        $taskExisting = Get-Content -LiteralPath $taskEvidence -Raw | ConvertFrom-Json
        if (-not $taskExisting.correctnessPassed) { throw "Unverified existing artifact: $taskEvidence" }
        $taskHash = (Get-FileHash -LiteralPath $taskSource -Algorithm SHA256).Hash.ToLowerInvariant()
        $taskExpectedHash = if ($Mode -eq 'prepare') { $taskExisting.fileSha256 } else { $taskExisting.sourceSha256 }
        if ($taskHash -ne $taskExpectedHash) { throw "Fixture changed: $taskSource" }
        Write-Host "Verified existing evidence: $Label"
        return
    }
    $taskLog = Join-Path $taskRoot ".docs/$Label.log"
    $taskAttempt = 1
    while (Test-Path -LiteralPath $taskLog) {
        $taskLog = Join-Path $taskRoot ".docs/$Label-attempt$taskAttempt.log"
        $taskAttempt++
    }
    $taskArguments = @('test', '--no-pub', 'tool/ledger_read_benchmark_test.dart',
        "--dart-define=LEDGER_MODE=$Mode", "--dart-define=LEDGER_FAMILY=$Family", "--dart-define=LEDGER_SIZE=$Size")
    if ($Mode -ne 'prepare') { $taskArguments += "--dart-define=BENCHMARK_OUTPUT=$taskOutput" }
    if ($LoanScale) { $taskArguments += @('--dart-define=LEDGER_LOAN_SCALE=true', "--dart-define=LEDGER_FIXTURE_DIR=$taskChild") }
    Write-Host "Starting $Label"
    & $taskDart $taskFlutter @taskArguments *> $taskLog
    $taskExit = $LASTEXITCODE
    Get-Content -LiteralPath $taskLog -Tail 8
    if ($taskExit -ne 0) { throw "Acceptance stopped: $Label. See $taskLog" }
}
Push-Location -LiteralPath $taskRoot
try {
    Invoke-LedgerRun -Family reads -Size 100000 -Mode prepare -Label 'ledger-loan100k-prepare' -LoanScale
    Invoke-LedgerRun -Family reads -Size 100000 -Mode measure -Label 'ledger-loan100k-measure' -LoanScale
    foreach ($taskSize in @(10000, 100000)) {
        foreach ($taskFamily in @('reads', 'baseline')) {
            Invoke-LedgerRun -Family $taskFamily -Size $taskSize -Mode prepare -Label "ledger-$taskFamily-$taskSize-prepare"
            foreach ($taskRun in 1..3) {
                Invoke-LedgerRun -Family $taskFamily -Size $taskSize -Mode measure -Label "ledger-$taskFamily-$taskSize-run$taskRun"
            }
        }
        foreach ($taskMode in @('interrupt','resume')) {
            Invoke-LedgerRun -Family baseline -Size $taskSize -Mode $taskMode -Label "ledger-baseline-$taskSize-$taskMode"
        }
    }
    Write-Host 'All synthetic read, baseline, restart and 100k-linked-loan gates passed.'
} finally { Pop-Location }
