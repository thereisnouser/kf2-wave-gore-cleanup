[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ChangeNote,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[0-9A-Fa-f]{64}$')]
    [string]$ExpectedSha256
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Prepare updates to the existing item only. Never authenticate or upload here.
$workshopId = '3845518084'
$appId = '232090'
$binary = Join-Path $PSScriptRoot 'dist\BrewedPC\Script\WaveGoreCleanup.u'

if (-not (Test-Path -LiteralPath $binary -PathType Leaf) -or
    (Get-Item -LiteralPath $binary).Length -eq 0) {
    throw "Required build missing or empty: $binary"
}
if ((Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash -ne $ExpectedSha256) {
    throw 'Build hash differs from the approved release candidate.'
}
# Keep the proven ASCII VDF format and reject characters requiring escaping.
if ($ChangeNote -match '[^\x20-\x7E]|["\\]') {
    throw 'ChangeNote must contain printable ASCII without quotes or backslashes.'
}

$stage = Join-Path $PSScriptRoot ('dist\workshop-update-' + [guid]::NewGuid().ToString('N'))
$content = Join-Path $stage 'content'
$scriptDir = Join-Path $content 'BrewedPC\Script'
if ($content -match '[^\x20-\x7E]|"') {
    throw 'Use an ASCII repository path without quotation marks for SteamCMD staging.'
}
New-Item -ItemType Directory -Path $scriptDir -Force | Out-Null
$stagedBinary = Join-Path $scriptDir 'WaveGoreCleanup.u'
Copy-Item -LiteralPath $binary -Destination $stagedBinary
if ((Get-FileHash -LiteralPath $stagedBinary -Algorithm SHA256).Hash -ne $ExpectedSha256) {
    throw 'Staged package does not match the approved release candidate.'
}

$vdfPath = Join-Path $stage 'workshop-update.vdf'
$vdf = @(
    '"workshopitem"'
    '{'
    ('    "appid" "{0}"' -f $appId)
    ('    "publishedfileid" "{0}"' -f $workshopId)
    ('    "contentfolder" "{0}"' -f $content)
    ('    "changenote" "{0}"' -f $ChangeNote)
    '}'
)
[System.IO.File]::WriteAllLines($vdfPath, [string[]]$vdf, [System.Text.Encoding]::ASCII)
Write-Host "Workshop item: $workshopId"
Write-Host "Content: $content"
Write-Host "SHA256: $ExpectedSha256"
Write-Host 'Preparation only. Nothing was uploaded.'
Write-Host 'In SteamCMD, sign in to the item owner account and run:'
Write-Host ('workshop_build_item "{0}"' -f $vdfPath)
