# comphash.ps1 - compare a file against its published hash.
# Windows PowerShell 5.1+ / PowerShell 7.
#
# Usage: .\comphash.ps1 -File <path> [-Hash <hash>] [-Algorithm md5|sha1|sha256|sha512]
#   Omit -Hash to be prompted. Omit -Algorithm and it is detected from the
#   hash length (32=md5, 40=sha1, 64=sha256, 128=sha512).
#
# Exit: 0 match, 1 mismatch, 2 usage/input error.

param(
    [Parameter(Position = 0)]
    [string]$File,

    [Parameter(Position = 1)]
    [string]$Hash,

    [Parameter(Position = 2)]
    [ValidatePattern('(?i)^(md5|sha1|sha256|sha512)$')]
    [string]$Algorithm
)

function Get-AlgoFromLength([string]$h) {
    switch ($h.Length) {
        32   { 'MD5' }
        40   { 'SHA1' }
        64   { 'SHA256' }
        128  { 'SHA512' }
        default { $null }
    }
}

if (-not $File) {
    $File = Read-Host "Enter path to file"
}
if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
    Write-Error "File not found: $File"
    exit 2
}

if (-not $Hash) {
    $Hash = Read-Host "Enter expected hash"
}
$Hash = ($Hash -replace '\s', '').ToLower()
if (-not $Hash) {
    Write-Error "No hash entered."
    exit 2
}

if (-not $Algorithm) {
    $Algorithm = Get-AlgoFromLength $Hash
}
if (-not $Algorithm) {
    $choice = Read-Host "Hash length unrecognized. Algorithm (md5/sha1/sha256/sha512)"
    if ($choice -notmatch '^(?i)(md5|sha1|sha256|sha512)$') {
        Write-Error "Invalid algorithm: $choice"
        exit 2
    }
    $Algorithm = $choice
}

try {
    $actual = (Get-FileHash -LiteralPath $File -Algorithm $Algorithm.ToUpper()).Hash.ToLower()
} catch {
    Write-Error $_
    exit 2
}

if ($actual -eq $Hash) {
    Write-Host "MATCH ($($Algorithm.ToUpper()))"
    Write-Host "  expected: $Hash"
    Write-Host "  actual:   $actual"
    exit 0
} else {
    Write-Host "MISMATCH ($($Algorithm.ToUpper()))"
    Write-Host "  expected: $Hash"
    Write-Host "  actual:   $actual"
    exit 1
}