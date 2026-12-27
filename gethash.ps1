# gethash.ps1 - print SHA-1, SHA-256, SHA-512 and MD5 for one or more files.
# Windows PowerShell 5.1+ / PowerShell 7.
# Usage: .\gethash.ps1 <file> [more files...]   (prompts if no file given)

param(
    [Parameter(Position = 0, ValueFromRemainingArguments)]
    [string[]]$Path,

    [Alias('h')]
    [switch]$Help
)

if ($Help) {
    @'
Usage: gethash.ps1 <file> [more files...]

Prints SHA1, SHA256, SHA512 and MD5 for each file.
With no file, prompts for a path.

Exit codes: 0 ok, 1 if any file missing.
'@ | Write-Host
    exit 0
}

if (-not $Path) {
    $Path = Read-Host "Enter path to file"
    $Path = @($Path)
}

$rc = 0
foreach ($f in $Path) {
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) {
        Write-Host "File not found: $f" -ForegroundColor Red
        $rc = 1
        continue
    }
    Write-Host "== $f" -ForegroundColor Green
    foreach ($algo in 'SHA1', 'SHA256', 'SHA512', 'MD5') {
        $h = (Get-FileHash -LiteralPath $f -Algorithm $algo).Hash.ToLower()
        Write-Host ("{0,-8} {1}" -f ($algo + ':'), $h)
    }
}
exit $rc