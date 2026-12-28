# Create the personal Android signing key once. Never overwrites an existing key.
[CmdletBinding()]
param(
    [string]$KeyDirectory = (Join-Path $env:USERPROFILE 'JustNumbers-signing')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskProperties = Join-Path $taskRoot 'android/key.properties'
$taskStore = Join-Path $KeyDirectory 'justnumbers.jks'
$taskAlias = 'justnumbers'

foreach ($taskExisting in @($taskProperties, $taskStore)) {
    if (Test-Path -LiteralPath $taskExisting) {
        throw "Already exists, nothing changed: $taskExisting"
    }
}

$taskCandidates = @()
if ($env:JAVA_HOME) { $taskCandidates += Join-Path $env:JAVA_HOME 'bin/keytool.exe' }
$taskCandidates += 'C:/Program Files/Android/Android Studio/jbr/bin/keytool.exe'
$taskOnPath = Get-Command keytool -ErrorAction SilentlyContinue
if ($taskOnPath) { $taskCandidates += $taskOnPath.Source }
$taskKeytool = $taskCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $taskKeytool) { throw 'keytool was not found. Install Android Studio or set JAVA_HOME.' }

$taskBytes = New-Object byte[] 32
$taskRandom = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try { $taskRandom.GetBytes($taskBytes) } finally { $taskRandom.Dispose() }
$taskPassword = -join ($taskBytes | ForEach-Object { $_.ToString('x2') })

New-Item -ItemType Directory -Path $KeyDirectory -Force | Out-Null
# Pass the password through the environment, not the visible command line.
$env:JUSTNUMBERS_NEW_KEY_PASSWORD = $taskPassword
# keytool writes progress to stderr, which Windows PowerShell 5 would treat as a failure.
$ErrorActionPreference = 'Continue'
try {
    & $taskKeytool -genkeypair -storetype PKCS12 -keystore $taskStore -alias $taskAlias `
        -keyalg RSA -keysize 4096 -validity 36500 -dname 'CN=JustNumbers personal build' `
        '-storepass:env' JUSTNUMBERS_NEW_KEY_PASSWORD
    $taskExit = $LASTEXITCODE
} finally {
    $ErrorActionPreference = 'Stop'
    Remove-Item Env:JUSTNUMBERS_NEW_KEY_PASSWORD
}
if ($taskExit -ne 0) { throw "keytool failed with exit code $taskExit." }

$taskLines = @(
    "storeFile=$($taskStore.Replace('\', '/'))"
    "storePassword=$taskPassword"
    "keyAlias=$taskAlias"
    "keyPassword=$taskPassword"
)
# No byte-order mark: Java would read it as part of the first property name.
[System.IO.File]::WriteAllLines($taskProperties, $taskLines, (New-Object System.Text.UTF8Encoding($false)))
Copy-Item -LiteralPath $taskProperties -Destination (Join-Path $KeyDirectory 'key.properties')

Write-Host "Created the signing key in $KeyDirectory"
Write-Host 'Back up that folder. Without it, a new build cannot update the app already on your phone.'
