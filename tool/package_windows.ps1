# Package known build outputs, never arbitrary files beside the executable.
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskRelease = Join-Path $taskRoot 'build/windows/x64/runner/Release'
$taskNames = @('justnumbers.exe', 'flutter_windows.dll', 'sqlcipher.dll',
    'flutter_secure_storage_windows_plugin.dll', 'local_auth_windows_plugin.dll',
    'flutter_local_notifications_windows.dll',
    'native_assets.json', 'data')
$taskInputs = @($taskNames | ForEach-Object {
    $taskPath = Join-Path $taskRelease $_
    if (-not (Test-Path -LiteralPath $taskPath)) { throw "Missing Windows build output: $_" }
    $taskPath
})
# Refuse unexpected diagnostic/ledger files in the generated data subtree.
$taskUnexpected = @(Get-ChildItem -LiteralPath (Join-Path $taskRelease 'data') -File -Recurse |
    Where-Object { $_.Name -eq 'NONE' -or $_.Extension -in @('.log', '.sqlite', '.jnbak', '.jnsync') })
if ($taskUnexpected.Count -gt 0) { throw 'Unexpected private/diagnostic file in the generated data directory.' }
$taskDestination = Join-Path $taskRoot 'build/packages'
New-Item -ItemType Directory -Path $taskDestination -Force | Out-Null
$taskZip = Join-Path $taskDestination 'JustNumbers-windows-unsigned.zip'
Compress-Archive -LiteralPath $taskInputs -DestinationPath $taskZip -Force
$taskArchive = [System.IO.Compression.ZipFile]::OpenRead($taskZip)
try {
    if (@($taskArchive.Entries | Where-Object { $_.Name -eq 'NONE' }).Count -gt 0) {
        throw 'Diagnostic file found in distribution package.'
    }
} finally { $taskArchive.Dispose() }
Write-Host "Created clean unsigned Windows package: $taskZip"
Write-Host 'Any historical NONE diagnostic in the original build folder was left untouched.'
