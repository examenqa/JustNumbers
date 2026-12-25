# Run only after the main profiling matrix, never concurrently with it.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskExe = Join-Path $taskRoot 'build/windows/x64/runner/Profile/justnumbers.exe'
$taskCases = @(
    @('profile-cipher-10000','10000','cipher'),
    @('profile-cipher-100000','100000','cipher'),
    @('profile-initialized-10000-cache32','10000','initialized','--cache32'),
    @('profile-initialized-100000-cache32','100000','initialized','--cache32'),
    @('profile-initialized-100000-direct','100000','initialized','--direct'),
    @('profile-initialized-100000-direct-cache32','100000','initialized','--direct','--cache32')
)
foreach ($taskArgs in $taskCases) {
    $taskLabel = $taskArgs[0]
    $taskLog = Join-Path $taskRoot ".docs/startup-integrity/$taskLabel.log"
    $taskOutput = Join-Path $taskRoot ".docs/startup-integrity/$taskLabel.json"
    if ((Test-Path -LiteralPath $taskLog) -or (Test-Path -LiteralPath $taskOutput)) { throw "Existing control: $taskLabel" }
    Write-Host "Starting $taskLabel"
    $taskProcess = Start-Process -FilePath $taskExe -ArgumentList $taskArgs -WorkingDirectory $taskRoot -WindowStyle Hidden -PassThru -RedirectStandardError $taskLog
    $taskProcess.WaitForExit()
    if ($taskProcess.ExitCode -ne 0) { throw "Control failed: $taskLabel" }
    $taskResult = Get-Content -LiteralPath $taskOutput -Raw | ConvertFrom-Json
    if (-not $taskResult.correctnessPassed) { throw "Incorrect control: $taskLabel" }
    $taskMs = if ($taskResult.mode -eq 'cipher') { $taskResult.elapsedMs } else { $taskResult.windows.controller_or_preparation_total.elapsedMs }
    Write-Host "$taskLabel passed: $taskMs ms"
}
