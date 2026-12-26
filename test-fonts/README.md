# Test fonts

vtium's tests draw with fonts that other people make. They fetch each font from its author's site and check its SHA-256. A release named `test-fonts-v` and a number holds a copy of those files, so the tests have a second place to fetch them from when a site does not answer.

These are copies for vtium's tests. To use one of the fonts yourself, get it from its author. [NOTICES.txt](NOTICES.txt) gives each author's address, copyright and license.

## pins.tsv

[`pins.tsv`](pins.tsv) has one row for each file, with five tab-separated columns:

| Column | What it holds |
|---|---|
| `file` | the file's name in the release |
| `bytes` | the file's size |
| `sha256` | the SHA-256 of the file's bytes, which vtium's own code pins too |
| `license` | the license texts in [`licenses/`](licenses) that cover the file, without `.txt` and separated by a space |
| `url` | the address that vtium's tests fetch the file from |

A row names the file as vtium downloads it. So when vtium takes one face out of an archive, the row names the archive.

## Files left out

| File | Why |
|---|---|
| `FontPatcher.zip`, Nerd Fonts 3.4.0 | It holds the Font Logos icons, which carry no license. [Nerd Fonts' license audit](https://github.com/ryanoasis/nerd-fonts/blob/v3.4.0/license-audit.md) lists them as unlicensed. |
| `SymbolsNerdFontMono-Regular.ttf`, Nerd Fonts 3.4.0 | It holds the same icons, at U+F300 to U+F381. |

## Changing the files

1. Add, change or remove the row in `pins.tsv`. Every name must be unique, so two versions of one font need two names.
2. Read the font's license in the file itself and in its author's repository. Leave out a file when its license does not allow copies, or when part of it has no license.
3. Give the file an entry in `NOTICES.txt`, with its name on a line of its own. Put a license text that is not there yet into `licenses/`.
4. Raise the number in `VERSION`, because a published release does not change.
5. Run `make test-fonts-files` and `make test-fonts-check`.

[docs/releasing.md](../docs/releasing.md) says how to publish the release.
