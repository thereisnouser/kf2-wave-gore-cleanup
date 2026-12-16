# Adapted from Trader Anywhere; see LICENSE-Installer.txt.
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$dist = Join-Path $PSScriptRoot 'dist'
$binary = Join-Path $dist 'BrewedPC\Script\WaveGoreCleanup.u'
$expectedSha256 = '788716F56238334C7134A5BC4768F50C86BCF37BB3C6EF5599D7E5952A8468E6'

$files = @(
    $binary
    (Join-Path $PSScriptRoot 'install.ps1')
    (Join-Path $PSScriptRoot 'install.cmd')
    (Join-Path $PSScriptRoot 'LICENSE')
    (Join-Path $PSScriptRoot 'LICENSE-Installer.txt')
)
foreach ($file in $files) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf) -or (Get-Item -LiteralPath $file).Length -eq 0) {
        throw "Missing or empty release file: $file. Use the approved v0.1.1 build and include both license files."
    }
}

if ((Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash -ne $expectedSha256) {
    throw 'Build hash differs from the approved v0.1.1 release candidate.'
}

$zip = Join-Path $dist 'WaveGoreCleanup-0.1.1.zip'
$temporary = Join-Path $dist ('WaveGoreCleanup-' + [guid]::NewGuid().ToString('N') + '.zip')
try {
    Compress-Archive -LiteralPath $files -DestinationPath $temporary
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($temporary)
    try {
        $actual = @($archive.Entries | ForEach-Object { $_.FullName } | Sort-Object)
        $expected = @('install.cmd', 'install.ps1', 'WaveGoreCleanup.u', 'LICENSE', 'LICENSE-Installer.txt' | Sort-Object)
        if (($actual -join '|') -cne ($expected -join '|')) {
            throw 'Unexpected release archive contents.'
        }
        $entry = $archive.GetEntry('WaveGoreCleanup.u')
        $stream = $entry.Open()
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $archivedHash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '')
        }
        finally {
            $sha.Dispose()
            $stream.Dispose()
        }
        if ($archivedHash -ne $expectedSha256) {
            throw 'Packaged binary hash does not match the build output.'
        }
    }
    finally {
        $archive.Dispose()
    }
    Copy-Item -LiteralPath $temporary -Destination $zip -Force
}
finally {
    if (Test-Path -LiteralPath $temporary -PathType Leaf) {
        Remove-Item -LiteralPath $temporary
    }
}

Write-Host "Release archive: $zip" -ForegroundColor Green
