#!/usr/bin/env bash
# Builds the WebAssembly bundle for flutter_nnnoiseless into web/pkg.
#
# Requirements: rustup and cargo. The pinned nightly below and the
# wasm-bindgen CLI matching rust/Cargo.lock are installed if missing.
#
# The build is reproducible on the same kind of host: CI rebuilds it on an
# Apple Silicon Mac and fails if the committed web/pkg differs, so build it
# on one too (cargo hashes the host triple into symbol names, so a Linux or
# Intel build differs only in those names but still fails the check).
# Change NIGHTLY deliberately and commit the rebuilt web/pkg with it.
#
# The nightly + build-std dance is required because the wasm runs with
# threading (flutter_rust_bridge dispatches calls to a Web Worker pool),
# which needs shared memory and an atomics-enabled std.
set -euo pipefail

cd "$(dirname "$0")/.."

WBG_VERSION=$(grep -A1 'name = "wasm-bindgen"' rust/Cargo.lock | grep version | head -1 | cut -d'"' -f2)
if ! wasm-bindgen --version 2>/dev/null | grep -q "$WBG_VERSION"; then
  echo "Installing wasm-bindgen-cli $WBG_VERSION (must match rust/Cargo.lock)..."
  cargo install wasm-bindgen-cli --version "$WBG_VERSION" --locked
fi

NIGHTLY=nightly-2026-07-18
rustup toolchain install "$NIGHTLY" --profile minimal \
  --component rust-src --target wasm32-unknown-unknown
export RUSTUP_TOOLCHAIN=$NIGHTLY

# Panic locations embed source paths; trim-paths strips the machine-specific
# parts. (Not --remap-path-prefix in RUSTFLAGS: cargo hashes RUSTFLAGS into
# symbol names, so machine paths there still change the output.)
export CARGO_PROFILE_RELEASE_TRIM_PATHS=all

export RUSTFLAGS='-C target-feature=+atomics,+bulk-memory,+mutable-globals -C link-arg=--import-memory -C link-arg=--shared-memory -C link-arg=--max-memory=1073741824 -C link-arg=--export=__heap_base -C link-arg=--export=__tls_base -C link-arg=--export=__wasm_init_tls -C link-arg=--export=__tls_size -C link-arg=--export=__tls_align'

cargo build \
  --manifest-path rust/Cargo.toml \
  --target wasm32-unknown-unknown \
  --release \
  -Z trim-paths \
  -Z build-std=std,panic_abort

wasm-bindgen rust/target/wasm32-unknown-unknown/release/rust_lib_flutter_nnnoiseless.wasm \
  --out-dir web/pkg \
  --target no-modules \
  --no-typescript \
  --out-name rust_lib_flutter_nnnoiseless

# wasm-pack would normally do this; the stray .gitignore ("*") must not ship,
# because pub excludes gitignored files from the package.
rm -f web/pkg/.gitignore

echo "Done: $(ls -la web/pkg/rust_lib_flutter_nnnoiseless_bg.wasm | awk '{print $5}') bytes"
