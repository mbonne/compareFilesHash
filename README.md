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

## Install

The common theme: keep the repo wherever you clone it, and put one bin directory on your `PATH` with symlinks (or the repo folder itself) pointing into it. Then every tool is callable from anywhere, and `git pull` in the repo updates everything.

### macOS/Linux

Use `~/.local/bin` (already on `PATH` by default on Ubuntu; add it yourself on macOS):

```sh
REPO="$HOME/src/compareFilesHash"   # wherever you cloned it
mkdir -p "$HOME/.local/bin"
ln -s "$REPO/comphash" "$HOME/.local/bin/comphash"
ln -s "$REPO/gethash"  "$HOME/.local/bin/gethash"
```

If `~/.local/bin` is not on your `PATH` (macOS, or older Ubuntu), add to `~/.bashrc` or `~/.zshrc`:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

### Windows (PowerShell)

No symlink convention without admin rights, so use one common bin directory on `PATH` and copy the scripts into it:

```powershell
$repo = "C:\tools\compareFilesHash"   # wherever you cloned it
$bin  = "C:\tools\bin"                # your one common script/bin dir

New-Item -ItemType Directory -Force -Path $bin | Out-Null
Copy-Item "$repo\comphash.ps1", "$repo\gethash.ps1" -Destination $bin -Force

# add $bin to user PATH once:
[Environment]::SetEnvironmentVariable(
    "Path", "$([Environment]::GetEnvironmentVariable('Path', 'User'));$bin", "User")
```

Open a new terminal, then call from anywhere:

```powershell
comphash.ps1 .\app.zip <published-hash>
gethash.ps1 .\app.zip
```

Note: copies do not update on `git pull`. Re-run the `Copy-Item` line after pulling, or keep the repo folder itself on `PATH` instead if you prefer live updates.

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

Run with `-h` (or `--help`) for usage tips. Match prints in green, mismatch in red (colors disabled when output is piped, so script output stays clean).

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