# Sends public package coordinates/versions only to OSV. Never sends source,
# credentials, paths, financial records or device identifiers.
[CmdletBinding()]
param(
    [string]$AndroidInventory = '.docs/android-native-inventory.json',
    [string]$DartInventory = '.docs/release-inventory.json',
    [string]$Output = '.docs/dependency-advisories.json'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$taskNative = Get-Content -LiteralPath $AndroidInventory -Raw | ConvertFrom-Json
$taskDart = Get-Content -LiteralPath $DartInventory -Raw | ConvertFrom-Json
$taskPackages = @(
    foreach ($item in $taskNative.modules) {
        @{ name = "$($item.group):$($item.name)"; version = $item.version; ecosystem = 'Maven' }
    }
    foreach ($item in $taskDart.dartPackages) {
        if ($item.source -eq 'hosted') {
            @{ name = $item.name; version = $item.version; ecosystem = 'Pub' }
        }
    }
)
$taskQueries = @($taskPackages | ForEach-Object {
    @{ package = @{ name = $_.name; ecosystem = $_.ecosystem }; version = $_.version }
})
$taskResponse = Invoke-RestMethod -Method Post -Uri 'https://api.osv.dev/v1/querybatch' `
    -ContentType 'application/json' -Body (@{ queries = $taskQueries } | ConvertTo-Json -Depth 8 -Compress)
if ($taskResponse.results.Count -ne $taskQueries.Count) { throw 'Incomplete OSV query response.' }
$taskMatches = @()
for ($index = 0; $index -lt $taskPackages.Count; $index++) {
    $result = $taskResponse.results[$index]
    $resultProperties = @($result.PSObject.Properties | ForEach-Object { $_.Name })
    if ($resultProperties -contains 'next_page_token') {
        throw 'OSV result requires pagination; do not mark this audit complete.'
    }
    if ($resultProperties -contains 'vulns') {
        $taskMatches += @{ package = $taskPackages[$index]; advisories = @($result.vulns) }
    }
}
$taskDetails = @($taskMatches | ForEach-Object { $_.advisories } | ForEach-Object { $_.id } | Sort-Object -Unique | ForEach-Object {
    Invoke-RestMethod -Uri "https://api.osv.dev/v1/vulns/$_"
})
$taskReport = @{
    format = 'justnumbers-public-dependency-advisory-check-v1'
    checkedAtUtc = [DateTime]::UtcNow.ToString('o')
    source = 'https://api.osv.dev/v1/querybatch'
    packagesQueried = $taskPackages.Count
    packages = $taskPackages
    matches = $taskMatches
    details = $taskDetails
    limitations = @('No match is not proof of safety. OSV coverage varies by ecosystem.',
        'Excludes native C/C++ binary internals and unresolved Apple dependency graphs.',
        'Flutter engine/SQLCipher/provider security requires separate upstream review.')
}
$taskReport | ConvertTo-Json -Depth 80 | Set-Content -LiteralPath $Output -Encoding utf8
Write-Host "Queried $($taskPackages.Count) public package versions; $($taskMatches.Count) matched packages."
