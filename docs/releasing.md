# Releasing from vtium-fonts

This repository publishes two kinds of release: a font that it builds, and the copies of the outside fonts that vtium's tests fetch. Both start with a tag that the maintainer signs. A workflow makes the files, attests them and attaches them to a draft, and the maintainer publishes the draft.

A tag names what it releases, because the repository can hold more fonts later. The version has one home, the file `VERSION` in the folder of that name:

| Release | Tag | Version |
|---|---|---|
| Cullet Mono | `cullet-mono-v` and the version | [`cullet-mono/VERSION`](../cullet-mono/VERSION) |
| The test fonts | `test-fonts-v` and a number | [`test-fonts/VERSION`](../test-fonts/VERSION) |

## What a release holds

A release of Cullet Mono:

| File | What it is |
|---|---|
| `CulletMono-Regular.ttf`, `CulletMono-Bold.ttf` | The two faces, the ones that `cullet-mono/pins.tsv` pins |
| `cullet-mono-VERSION.tar.gz` | Both faces with their notices and licenses, and `build.tsv`, the record of the build |
| `cullet-mono-VERSION-source.tar.gz` | This repository at the tag |
| `SHA256SUMS` | The SHA-256 of each file above |

A release of the test fonts:

| File | What it is |
|---|---|
| each file that `test-fonts/pins.tsv` names | A copy of the file, byte for byte |
| `NOTICES.txt`, and the license texts it names | The copyright and license of each file |
| `pins.tsv` | The table itself, with the address that each file comes from |
| `SHA256SUMS` | The SHA-256 of each file above |

The files of Cullet Mono are the same bytes each time they are made from one commit. The faces are built from the source archive, so a change that is not committed cannot reach them. They are always built in the pinned image, and `build.tsv` names the image, so that file is the same on every machine too.

## Rehearse a release

A rehearsal makes the files of a branch and checks them, and publishes nothing. Anyone who can write to the repository can start one:

```sh
gh workflow run release-vendor.yml --ref BRANCH -f release=cullet-mono
gh workflow run release-vendor.yml --ref BRANCH -f release=test-fonts
```

You can do the same on your own machine, for the commit that is checked out. The first pair needs docker or podman:

```sh
make release-files && make release-files-check
make test-fonts-files && make test-fonts-check
```

`RELEASE_DIR=DIR` puts the files in another folder than `target/release-files` or `target/test-fonts`.

## Make a release

1. Open a pull request that prepares the release, and merge it into main once its checks pass. Set the version in `cullet-mono/VERSION` or `test-fonts/VERSION`. Write the release notes in [`docs/releases/cullet-mono.md`](releases/cullet-mono.md) or [`docs/releases/test-fonts.md`](releases/test-fonts.md). Each file holds the notes of the version that `VERSION` names, and the older notes stay on their releases. Give links their full address, because GitHub shows the same text on the release.
2. Rehearse the release on main, as above, and wait until the run passes.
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
7. Read the draft and publish it:

   ```sh
   gh release edit "$tag" --draft=false
   ```

   The workflow then checks the published release once more.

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
