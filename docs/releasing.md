# Releasing from vtium-fonts

This repository publishes two kinds of release: a font that it builds, and the copies of the outside fonts that vtium's tests fetch. Both start with a tag that the maintainer signs. A workflow makes the files, attests them and attaches them to a draft, and the maintainer publishes the draft.

A tag names what it releases, because the repository can hold more fonts later. The version has one home, the file `VERSION` in the folder of that name:

| Release | Tag | Version |
|---|---|---|
| Cullet Mono | `cullet-mono-v` and the version | [`cullet-mono/VERSION`](../cullet-mono/VERSION) |
| The test fonts | `test-fonts-v` and a number | [`test-fonts/VERSION`](../test-fonts/VERSION) |

## Before the first tag

The maintainer turns on immutable releases once, before the first tag. GitHub then refuses any change to a published release's files and tag. On the repository's page, open **Settings**, scroll down to **Releases**, and select **Enable release immutability**. The setting covers only releases that are published after it is on. This command says whether it is on:

```sh
gh api repos/vtium/vtium-fonts/immutable-releases --jq .enabled
```

A draft stays open to changes, so the steps below work the same way with the setting on. [GitHub's page on immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases) says what it protects.

## What a release holds

A release of Cullet Mono:

| File | What it is |
|---|---|
| `CulletMono-Regular.ttf`, `CulletMono-Bold.ttf` | The two faces, the ones that `cullet-mono/pins.tsv` pins |
| `CulletMono-NOTICES.txt` | The notices and licenses of the font and its icons as one text, for the two files above |
| `cullet-mono-VERSION.tar.gz` | Both faces with their notices and licenses, and `build.tsv`, the record of the build |
| `cullet-mono-VERSION-source.tar.gz` | This repository at the tag |
| `SHA256SUMS` | The SHA-256 of each file above |

A release of the test fonts:

| File | What it is |
|---|---|
| each file that `test-fonts/pins.tsv` names | An unchanged copy of the file |
| `NOTICES.txt`, and the license texts it names | The copyright and license of each file |
| `pins.tsv` | The table itself, with the address that each file comes from. [The test fonts' README](../test-fonts/README.md#pinstsv) explains it |
| `SHA256SUMS` | The SHA-256 of each file above |

The files of Cullet Mono are the same bytes each time they are made from one commit. The faces are built from the source archive, so a change that is not committed cannot reach them. They are always built in the pinned image, so the record of the build is the same on every machine too. It has to match [`cullet-mono/build.tsv`](../cullet-mono/build.tsv).

## Rehearse a release

A rehearsal makes the files of a branch and checks them, and publishes nothing. Anyone who can write to the repository can start one:

```sh
gh workflow run release-vendor.yml --ref BRANCH -f release=cullet-mono
gh workflow run release-vendor.yml --ref BRANCH -f release=test-fonts
```

The command returns at once, while the run goes on. A few seconds later, this waits until the newest run of the branch ends, and fails if the run fails:

```sh
gh run watch --exit-status "$(gh run list --workflow release-vendor.yml --branch BRANCH --limit 1 --json databaseId --jq '.[0].databaseId')"
```

The same run is on the repository's page under **Actions**, **Release files**.

You can do the same on your own machine, for the commit that is checked out. The first pair needs docker or podman:

```sh
make release-files && make release-files-check
make test-fonts-files && make test-fonts-check
```

A site that offers a font is sometimes slow. So `make test-fonts-files` tries for up to 40 minutes, and what it has fetched stays in `~/.cache/vtium/test-fonts` for the next run. `PATIENCE=SECONDS` sets another time. A run on GitHub keeps what it fetched in the repository's Actions cache in the same way. A file is used only when its SHA-256 is the pinned one.

`RELEASE_DIR=DIR` puts the files in another folder than `target/release-files` or `target/test-fonts`.

## Make a release

1. Open a pull request that prepares the release, and merge it into main once its checks pass. Set the version in `cullet-mono/VERSION` or `test-fonts/VERSION`. Write the release notes in [`docs/releases/cullet-mono.md`](releases/cullet-mono.md) or [`docs/releases/test-fonts.md`](releases/test-fonts.md). Each file holds the notes of the version that `VERSION` names, and the older notes stay on their releases. Give links their full address, because GitHub shows the same text on the release.
2. Rehearse the release on main, as [above](#rehearse-a-release), and wait until the run passes.
3. Check out main's merge of that pull request, and name what you release in `name`, `cullet-mono` or `test-fonts`:

   ```sh
   name=cullet-mono
   tag=$name-v$(cat $name/VERSION)
   ```

4. Sign the tag, check it, and push it:

   ```sh
   git tag -a -s -m "$tag" "$tag"
   git tag -v "$tag"
   git push origin "$tag"
   ```

5. Save the draft. For Cullet Mono:

   ```sh
   gh release create "$tag" --draft --verify-tag --title "Cullet Mono $(cat $name/VERSION)" --notes-file docs/releases/$name.md
   ```

   For the test fonts, add `--prerelease`. GitHub never shows a pre-release as the latest release, so people who look for a font find Cullet Mono:

   ```sh
   gh release create "$tag" --draft --verify-tag --prerelease --title "Test fonts $(cat $name/VERSION)" --notes-file docs/releases/$name.md
   ```

6. Start the workflow on the tag:

   ```sh
   gh workflow run release-vendor.yml --ref "$tag" -f draft=true
   ```

   It stops before it makes anything unless the maintainer's key signed the tag, the tag matches the version in `VERSION`, and its commit is on main. If it fails for another reason, start it again. It replaces the files that it attached.
7. Wait until the run passes. The command in step 6 returns at once, and the draft has no files until the run has attached and checked them. A few seconds after step 6, run this for either kind of release:

   ```sh
   run=$(gh run list --workflow release-vendor.yml --event workflow_dispatch --branch "$tag" --limit 1 --json databaseId --jq '.[0].databaseId')
   gh run watch "$run" --exit-status && echo "The run passed."
   ```

   Go on only when it prints "The run passed." If it does not, `gh run view "$run" --log-failed` shows why.
8. Read the draft in the browser:

   ```sh
   gh release view "$tag" --web
   ```

9. Publish the draft. With immutable releases on, its files can no longer change after this:

   ```sh
   gh release edit "$tag" --draft=false
   ```

   The workflow then checks the published release once more, in a run that `gh run list --workflow release-vendor.yml --event release` lists.

## Check a file of a release

`sha256sum --check SHA256SUMS` compares the files with the list. GitHub's attestation says which workflow made a file, from which tag and commit:

```sh
gh attestation verify CulletMono-Regular.ttf --repo vtium/vtium-fonts \
  --signer-workflow vtium/vtium-fonts/.github/workflows/release-vendor.yml \
  --source-ref "refs/tags/$tag" --deny-self-hosted-runners
```

`--source-digest <commit>` also ties the file to the commit you expect. To check the tag itself, use the maintainer's public key in `tools/release/allowed_signers`:

```sh
git -c gpg.ssh.allowedSignersFile=tools/release/allowed_signers tag -v "$tag"
```
