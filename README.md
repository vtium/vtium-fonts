# vtium-fonts

The fonts that vtium makes. [vtium](https://github.com/vtium/vtium) is a terminal for the Linux console, and these fonts work in any other program too.

| Font | What it is |
|---|---|
| [Cullet Mono](cullet-mono/README.md) | Terminus as an outline font, with Nerd Fonts' icons and segmented digits. It comes in Regular and Bold. |

There is no release here yet. vtium's own releases carry both faces, and you can build them yourself:

```sh
make          # builds the faces into target/cullet-mono, in a container when it can
make test     # checks the builder
```

The build is reproducible. Every source is pinned by its SHA-256, and so are the two faces that must come out. `make` fails when they differ by a byte.

## What belongs here

The builders, their pinned sources and the notices that the fonts carry. How vtium chooses a font for a character, and how it draws one, stays in vtium. vtium builds its own copy of Cullet Mono until this repository has a release for it to pin.

The history before 24 December 2026 comes from vtium's repository, where these files lived. Moving it left the commits' signatures behind. The originals are [there](https://github.com/vtium/vtium/tree/092a12d43/tools/cullet-mono), and the comments that name an ADR mean [vtium's decision records](https://github.com/vtium/vtium/tree/main/docs/architecture).

## License

The code that builds the fonts is under the [MIT license](LICENSE). Cullet Mono is under the [SIL Open Font License 1.1](LICENSES/OFL-1.1.txt), and its icons are under the licenses in [its notices](cullet-mono/notices/NOTICES.txt). Ship those notices with the font.
