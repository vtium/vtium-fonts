# Cullet Mono, built from the sources that cullet-mono/pins.tsv pins.
# FontForge runs in a pinned container image when docker or podman answers,
# and on this machine otherwise. RUN=host or RUN=container chooses one.
OUT := $(or $(CARGO_TARGET_DIR),target)/cullet-mono
TOOL := cargo run --quiet --release --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool --

.PHONY: faces check-faces test help
faces: ## Build both faces into target/cullet-mono, and check them against their pins (needs the network once)
	$(TOOL) build --out $(OUT) $(if $(RUN),--run $(RUN))

check-faces: ## Check the faces that make built, without building them again
	$(TOOL) check $(OUT)

test: ## Check the builder: its format, its lints and its tests
	cargo fmt --manifest-path cullet-mono/Cargo.toml --check
	cargo clippy --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool --all-targets -- -D warnings
	cargo test --locked --manifest-path cullet-mono/Cargo.toml --target-dir target/tool

help: ## List the targets
	@sed -n 's/^\([a-z-]*\):.*## \(.*\)/  \1\t\2/p' $(MAKEFILE_LIST) | expand -t 16
