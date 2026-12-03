# SyncerScripts installer for Windows.
#
#   irm https://raw.githubusercontent.com/codelessex/SyncerScripts/main/install.ps1 | iex
#
# Downloads ssx.exe from the GitHub release and adds its folder to your user PATH.
# Optional environment variables:
#   SSX_VERSION       release tag to install (default 0.0.1)
#   SSX_RELEASE_BASE  download folder, instead of the GitHub release (for testing)

$ErrorActionPreference = 'Stop'

$Repo    = 'codelessex/SyncerScripts'
$Version = if ($env:SSX_VERSION) { $env:SSX_VERSION } else { '0.0.1' }
$Base    = if ($env:SSX_RELEASE_BASE) { $env:SSX_RELEASE_BASE } else { "https://github.com/$Repo/releases/download/$Version" }
$Asset   = 'ssx_windows_x86_64.exe'

if (-not [Environment]::Is64BitOperatingSystem) {
    throw 'Only 64-bit Windows is supported.'
}

$BinDir = Join-Path $env:LOCALAPPDATA 'ssx\bin'
$Dest   = Join-Path $BinDir 'ssx.exe'
$Tmp    = Join-Path $env:TEMP ("ssx-" + [guid]::NewGuid().ToString() + ".exe")

New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

Write-Host "Installing ssx $Version ($Asset) into $BinDir"
try {
    Invoke-WebRequest -UseBasicParsing -Uri "$Base/$Asset" -OutFile $Tmp
} catch {
    throw "download failed: $Base/$Asset (does release $Version have this file?)"
}

$sums = $null
try { $sums = (Invoke-WebRequest -UseBasicParsing -Uri "$Base/SHA256SUMS").Content } catch { }
if ($sums) {
    $line = ($sums -split "`n") | Where-Object { $_ -match "\s\*?$([regex]::Escape($Asset))\s*$" } | Select-Object -First 1
    if ($line) {
        $expected = ($line.Trim() -split '\s+')[0]
        $actual   = (Get-FileHash -Algorithm SHA256 -Path $Tmp).Hash
        if ($actual -ne $expected.ToUpper()) {
            Remove-Item -Force $Tmp
            throw "checksum mismatch for $Asset, the download may be damaged"
        }
        Write-Host 'checksum ok'
    }
} else {
    Write-Host 'note: this release has no SHA256SUMS file, skipping checksum'
}

Move-Item -Force -Path $Tmp -Destination $Dest
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries  = @()
if ($userPath) { $entries = $userPath -split ';' | Where-Object { $_ -ne '' } }
if (-not ($entries | Where-Object { $_.TrimEnd('\') -ieq $BinDir.TrimEnd('\') })) {
    $newPath = if ($userPath) { "$userPath;$BinDir" } else { $BinDir }
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    $env:Path = "$env:Path;$BinDir"
    Write-Host "Added $BinDir to your user PATH. Open a new terminal to use ssx everywhere."
}

Write-Host ''
& $Dest --version
Write-Host 'Done. Try: ssx run hello.ss'