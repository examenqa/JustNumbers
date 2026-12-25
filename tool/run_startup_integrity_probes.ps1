# Diagnosis only. New outputs; no accepted A artifacts or release package writes.
[CmdletBinding()]
param([ValidateSet('jit','profile')][string]$Environment = 'jit')
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskDart = Join-Path $taskRoot '.toolchains/flutter-3.47.2/bin/cache/dart-sdk/bin/dart.exe'
$taskFlutter = Join-Path $taskRoot '.toolchains/flutter-3.47.2/bin/cache/flutter_tools.snapshot'
$taskEvidence = Join-Path $taskRoot '.docs/startup-integrity'
New-Item -ItemType Directory -Path $taskEvidence -Force | Out-Null
function Invoke-Probe([int]$Size, [string]$Mode, [switch]$Direct) {
    $taskLabel = "$Environment-$Mode-$Size" + $(if ($Direct) { '-direct' } else { '' })
    $taskResult = Join-Path $taskEvidence "$taskLabel.json"
    if (Test-Path -LiteralPath $taskResult) { throw "Result exists; do not overwrite: $taskLabel" }
    $taskLog = Join-Path $taskEvidence "$taskLabel.log"
    if (Test-Path -LiteralPath $taskLog) { throw "Log exists; do not overwrite: $taskLabel" }
    $taskPrevious = if ($Mode -eq 'resume') { "$Environment-interrupt-$Size" } elseif ($Mode -eq 'repeat') { "$Environment-initialized-$Size" } else { '' }
    Write-Host "Starting $taskLabel"
    if ($Environment -eq 'jit') {
        $taskArguments = @('test','--no-pub','tool/startup_integrity_probe_test.dart',"--dart-define=STARTUP_LABEL=$taskLabel","--dart-define=STARTUP_SIZE=$Size","--dart-define=STARTUP_MODE=$Mode")
        if ($taskPrevious) { $taskArguments += "--dart-define=STARTUP_PREVIOUS=$taskPrevious" }
        if ($Direct) { $taskArguments += '--dart-define=STARTUP_DIRECT=true' }
        & $taskDart $taskFlutter @taskArguments *> $taskLog
        if ($LASTEXITCODE -ne 0) { throw "Probe failed: $taskLabel" }
    } else {
        $taskExe = Join-Path $taskRoot 'build/windows/x64/runner/Profile/justnumbers.exe'
        $taskArguments = @($taskLabel,"$Size",$Mode)
        if ($taskPrevious) { $taskArguments += $taskPrevious }
        $taskProcess = Start-Process -FilePath $taskExe -ArgumentList $taskArguments -WorkingDirectory $taskRoot -WindowStyle Hidden -PassThru -RedirectStandardError $taskLog
        $taskProcess.WaitForExit()
        if ($taskProcess.ExitCode -ne 0) { throw "Profile probe failed: $taskLabel" }
    }
    $taskData = Get-Content -LiteralPath $taskResult -Raw | ConvertFrom-Json
    if (-not $taskData.correctnessPassed) { throw "Correctness failed: $taskLabel" }
    Write-Host "$taskLabel passed; total $($taskData.windows.controller_or_preparation_total.elapsedMs) ms"
}
Push-Location -LiteralPath $taskRoot
try {
    foreach ($taskSize in @(10000,100000)) {
        foreach ($taskMode in @('initialized','repeat','legacy','interrupt','resume')) { Invoke-Probe $taskSize $taskMode }
        if ($Environment -eq 'jit') { Invoke-Probe $taskSize 'initialized' -Direct }
    }
} finally { Pop-Location }
