# gethash.ps1 - print SHA-1, SHA-256, SHA-512 and MD5 for one or more files.
# Windows PowerShell 5.1+ / PowerShell 7.
# Usage: .\gethash.ps1 <file> [more files...]   (prompts if no file given)

param(
    [Parameter(Position = 0, ValueFromRemainingArguments)]
    [string[]]$Path
)

if (-not $Path) {
    $Path = Read-Host "Enter path to file"
    $Path = @($Path)
}

$rc = 0
foreach ($f in $Path) {
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) {
        Write-Error "File not found: $f"
        $rc = 1
        continue
    }
    Write-Host "== $f"
    foreach ($algo in 'SHA1', 'SHA256', 'SHA512', 'MD5') {
        $h = (Get-FileHash -LiteralPath $f -Algorithm $algo).Hash.ToLower()
        Write-Host ("{0,-8} {1}" -f ($algo + ':'), $h)
    }
}
exit $rc