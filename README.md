# compareFilesHash

Check a downloaded file against its published hash without eyeballing two long strings.

Two shell scripts for macOS and Linux (Ubuntu/WSL2), plus PowerShell versions for Windows. `comphash` compares a file's hash with the one the publisher gave you and tells you whether they match. `gethash` prints every common hash for a file.

## Scripts

| Script | What it does |
|---|---|
| `comphash` | Compares a file against an expected hash, reports match or mismatch. |
| `gethash` | Prints SHA-1, SHA-256, SHA-512 and MD5 for one or more files. |
| `comphash.ps1` | PowerShell version of `comphash`. |
| `gethash.ps1` | PowerShell version of `gethash`. |

Supported algorithms: SHA-1, SHA-256, SHA-512, MD5.

## Requirements

- macOS or Linux: bash. Uses `md5sum`/`sha*sum` on Linux, `md5`/`shasum` on macOS automatically.
- Windows: Windows PowerShell 5.1+ or PowerShell 7 (built-in `Get-FileHash`).

## Install (macOS/Linux)

```sh
mkdir -p "$HOME/bin"
ln -s "/path/to/compareFilesHash/comphash" "$HOME/bin/comphash"
ln -s "/path/to/compareFilesHash/gethash" "$HOME/bin/gethash"
```

Make sure `$HOME/bin` is on your `PATH`.

## Usage

Non-interactive (scriptable):

```sh
comphash ~/Downloads/app.dmg <published-hash>          # algorithm detected from hash length
comphash ~/Downloads/app.dmg <published-hash> sha256   # explicit algorithm
gethash file1 file2 file3
```

Interactive (no arguments, prompts for file and hash):

```sh
comphash
gethash
```

Exit codes: `0` match, `1` mismatch, `2` usage/input error. So you can use it in scripts:

```sh
comphash app.dmg "$EXPECTED_SHA256" && echo "OK, installing"
```

PowerShell:

```powershell
.\comphash.ps1 -File .\app.zip -Hash <published-hash>
.\comphash.ps1 .\app.zip <published-hash>            # positional, same as above
.\gethash.ps1 .\app.zip
```

Hash comparison is case-insensitive and ignores whitespace, so pasted or upper-case hashes work. If the algorithm is not given, it is detected from the hash length: 32 hex chars = MD5, 40 = SHA-1, 64 = SHA-256, 128 = SHA-512.

## Caution

A matching hash only proves the file matches the hash you were given. If the download site is compromised, the published hash may be too. Treat this as one integrity check, not proof a file is trustworthy.

## License

GPL-3.0. See [LICENSE](LICENSE).