# Test fonts

vtium's tests draw with fonts that other people make. They fetch each font from the site that offers it and check its SHA-256. A release named `test-fonts-v` and a number holds a copy of those fonts, in case a site goes away. The copies are a reserve: vtium's tests do not fetch from here.

These are copies for vtium's tests. To use one of the fonts yourself, get it from its author. [NOTICES.txt](NOTICES.txt) gives each author's address, copyright and license.

## pins.tsv

[`pins.tsv`](pins.tsv) has one row for each file, with eight tab-separated columns:

| Column | What it holds |
|---|---|
| `file` | the file's name in the release |
| `bytes` | the file's size |
| `sha256` | the SHA-256 of the file's bytes, which vtium's own code pins too |
| `license` | the license texts in [`licenses/`](licenses) that cover the file, without `.txt` and separated by a space |
| `url` | the address that vtium's tests fetch the file from, or the archive that holds it |
| `member` | the file's path in the archive at `url` |
| `archive_bytes` | the archive's size |
| `archive_sha256` | the SHA-256 of the archive's bytes, which vtium's own code pins too |

Most rows name a file that is copied whole, archives included, and have a dash in the last three columns. When vtium needs only one file of a large archive, or when other files in the archive are under a license that a release cannot carry, the row names that one file. `make test-fonts-files` then checks the archive against its pin, takes the file out, and checks the file against its own. Such an archive must be a `.zip` file.

The folder [`kept/`](kept) holds a file whose site does not answer GitHub's machines. `make test-fonts-files` takes it from there and does not fetch it, and it checks the file against its row all the same. int10h.org sent a run there 235 bytes in place of the font pack, so `Px437_IBM_VGA_9x16.ttf` is there. Its license, CC BY-SA 4.0, is in [`licenses/`](licenses/Oldschool-PC-Fonts-LICENSE.txt).

## Files left out

| File | Why |
|---|---|
| `FontPatcher.zip`, Nerd Fonts 3.4.0 | It holds the Font Logos icons, which carry no license. [Nerd Fonts' license audit](https://github.com/ryanoasis/nerd-fonts/blob/v3.4.0/license-audit.md) lists them as unlicensed. |
| `SymbolsNerdFontMono-Regular.ttf`, Nerd Fonts 3.4.0 | It holds the same icons, at U+F300 to U+F381. |
| The rest of `oldschool_pc_font_pack_v2.2_linux.zip` | The pack is under CC BY-SA 4.0 as a whole, but the name tables of its four AT&T PC6300 fonts give CC BY-NC-SA 4.0, which forbids commercial use. The tests draw only with `Px437_IBM_VGA_9x16.ttf`. |
| The rest of `PkgTTF-IosevkaTerm-34.9.1.zip` | The tests draw only with `IosevkaTerm-Regular.ttf`, and the archive's other 53 faces take 174 MB. |

## Changing the files

1. Add, change or remove the row in `pins.tsv`. Every name must be unique, so two versions of one font need two names.
2. Read the font's license in the file's own name table and in its author's repository. In an archive, read the name table of every font, because one font can be under another license than the rest. Leave out a file when its license does not allow copies or commercial use, or when part of it has no license.
3. Give the file an entry in `NOTICES.txt`, with its name on a line of its own. Put a license text that is not there yet into `licenses/`.
4. Raise the number in `VERSION`, so that the changed files get a release of their own. Never replace a file of a published release, because others may have pinned it.
5. Run `make test-fonts-files` and `make test-fonts-check`.

[docs/releasing.md](../docs/releasing.md) says how to publish the release.
