# Cullet Mono, built from the sources that cullet-mono/pins.tsv pins, and the
# files of this repository's releases.
# FontForge runs in a pinned container image when docker or podman answers,
# and on this machine otherwise. RUN=host or RUN=container chooses one.
OUT := $(or $(CARGO_TARGET_DIR),target)/cullet-mono
TOOL := cargo run --quiet --release --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool --

.PHONY: faces check-faces test help
faces: ## Build both faces into target/cullet-mono, and check them against their pins (needs the network once)
	$(TOOL) build --out $(OUT) $(if $(RUN),--run $(RUN))

check-faces: ## Check the faces that make built, without building them again
	$(TOOL) check $(OUT)

test: release-test ## Check the builder and the releases: the format, the lints and the tests
	cargo fmt --manifest-path cullet-mono/Cargo.toml --check
	cargo clippy --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool --all-targets -- -D warnings
	cargo test --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool

# The files of a release (docs/releasing.md). A name that VERSION does not
# give holds the commit, so that nobody takes a rehearsal's files for a
# release's.
RELEASE_DIR ?= target/$(if $(findstring test-fonts,$@),test-fonts,release-files)
.PHONY: release-files release-files-check test-fonts-files test-fonts-check release-test
release-files release-files-check: export VERSION ?= $(shell cat cullet-mono/VERSION)+$(shell git rev-parse --short=12 HEAD)
release-files: ## Write the files of a Cullet Mono release for the commit HEAD names into RELEASE_DIR=DIR (needs docker or podman)
	tools/release/files write cullet-mono '$(RELEASE_DIR)'

release-files-check: ## Check the files that make release-files wrote
	tools/release/files check cullet-mono '$(RELEASE_DIR)'

test-fonts-files: ## Fetch the test fonts into RELEASE_DIR=DIR, and check them against test-fonts/pins.tsv
	tools/release/files write test-fonts '$(RELEASE_DIR)'

test-fonts-check: ## Check the files that make test-fonts-files wrote
	tools/release/files check test-fonts '$(RELEASE_DIR)'

release-test: ## Test the checks of a release's tag and files, and the table of the test fonts
	tools/release/files table
	tools/release/test

help: ## List the targets
	@sed -n 's/^\([a-z-]*\):.*## \(.*\)/  \1\t\2/p' $(MAKEFILE_LIST) | expand -t 22
