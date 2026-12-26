# vtium-fonts

The fonts that vtium makes. [vtium](https://github.com/vtium/vtium) is a terminal for the Linux console, and these fonts work in any other program too.

| Font | What it is |
|---|---|
| [Cullet Mono](cullet-mono/README.md) | Terminus as an outline font, with Nerd Fonts' icons and segmented digits. It comes in Regular and Bold. |

vtium installs Cullet Mono itself. For another program, look for the font among the [releases](https://github.com/vtium/vtium-fonts/releases). When no release of Cullet Mono is listed there, [build it](#build-it).

A release of Cullet Mono holds the two faces, `CulletMono-Regular.ttf` and `CulletMono-Bold.ttf`, as files of their own. `CulletMono-NOTICES.txt` beside them holds the notices and licenses of the font and its icons. Keep it with the two files when you pass them on. The archive `cullet-mono-VERSION.tar.gz` holds the faces and the notices together, with a record of the build. The source and `SHA256SUMS`, a list of checksums, are there too. Releases whose tag starts with `test-fonts` hold [copies of other people's fonts](test-fonts/README.md) for vtium's tests.

## Install Cullet Mono

Download the archive from the release, and run this in the folder that holds it. It installs the font for your user on a system with [fontconfig](https://www.freedesktop.org/wiki/Software/fontconfig/), as nearly every Linux desktop has:

```sh
mkdir -p ~/.local/share/fonts/cullet-mono
tar -xzf cullet-mono-[0-9]*[0-9].tar.gz --strip-components=1 -C ~/.local/share/fonts/cullet-mono
fc-cache ~/.local/share/fonts
fc-list "Cullet Mono"
```

The last command lists both faces. Then choose the font `Cullet Mono` in your terminal's settings. A terminal that is already open may need to start again before it finds the font. To remove the font, delete the folder `~/.local/share/fonts/cullet-mono`.

## Check a download

Put `SHA256SUMS` from the same release beside your files. This command compares the files that you have with the list:

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

GitHub also keeps a signed statement of how each file was made. The [GitHub CLI](https://cli.github.com/) checks that this repository's workflow made your file:

```sh
gh attestation verify CulletMono-Regular.ttf --repo vtium/vtium-fonts
```

[Releasing](docs/releasing.md#check-a-file-of-a-release) shows how to check the tag and the commit as well.

## Build it

```sh
make          # builds the faces into target/cullet-mono, in a container when it can
make test     # checks the builder and the release scripts
```

The build is reproducible. Every source is pinned by its SHA-256, and so are the two faces that must come out. `make` fails when they differ by a byte.

## What belongs here

The builders, their pinned sources and the notices that the fonts carry. The table of the test fonts is here too. How vtium chooses a font for a character, and how it draws one, stays in vtium. vtium builds its own copy of Cullet Mono until it pins a release from here.

The history before 24 December 2026 comes from vtium's repository, where these files lived. Moving it left the commits' signatures behind. The originals are [there](https://github.com/vtium/vtium/tree/092a12d43/tools/cullet-mono), and the comments that name an ADR mean [vtium's decision records](https://github.com/vtium/vtium/tree/main/docs/architecture).

## License

The code that builds the fonts is under the [MIT license](LICENSE). Cullet Mono is under the [SIL Open Font License 1.1](LICENSES/OFL-1.1.txt), and its icons are under the licenses in [its notices](cullet-mono/notices/NOTICES.txt). Ship those notices with the font. A release has them as one text, `CulletMono-NOTICES.txt`.
