#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-linux}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_DIR="${ROOT_DIR}/rust"

case "${TARGET}" in
  linux)
    cargo build --manifest-path "${RUST_DIR}/Cargo.toml" --release -p project_core_ffi
    mkdir -p "${ROOT_DIR}/app/linux/rust"
    cp -f "${RUST_DIR}/target/release/libproject_core_ffi.so" "${ROOT_DIR}/app/linux/rust/"
    ;;
  macos)
    rustup target add aarch64-apple-darwin x86_64-apple-darwin
    cargo build --manifest-path "${RUST_DIR}/Cargo.toml" --release --target aarch64-apple-darwin -p project_core_ffi
    cargo build --manifest-path "${RUST_DIR}/Cargo.toml" --release --target x86_64-apple-darwin -p project_core_ffi
    mkdir -p "${ROOT_DIR}/app/macos/rust"
    lipo -create \
      "${RUST_DIR}/target/aarch64-apple-darwin/release/libproject_core_ffi.dylib" \
      "${RUST_DIR}/target/x86_64-apple-darwin/release/libproject_core_ffi.dylib" \
      -output "${ROOT_DIR}/app/macos/rust/libproject_core_ffi.dylib"
    ;;
  ios)
    rustup target add aarch64-apple-ios aarch64-apple-ios-sim
    cargo build --manifest-path "${RUST_DIR}/Cargo.toml" --release --target aarch64-apple-ios -p project_core_ffi
    cargo build --manifest-path "${RUST_DIR}/Cargo.toml" --release --target aarch64-apple-ios-sim -p project_core_ffi
    XC_OUT="${ROOT_DIR}/app/ios/RustCore/Frameworks/ProjectCore.xcframework"
    rm -rf "${XC_OUT}"
    mkdir -p "$(dirname "${XC_OUT}")"
    xcodebuild -create-xcframework \
      -library "${RUST_DIR}/target/aarch64-apple-ios/release/libproject_core_ffi.a" \
      -headers "${RUST_DIR}/include" \
      -library "${RUST_DIR}/target/aarch64-apple-ios-sim/release/libproject_core_ffi.a" \
      -headers "${RUST_DIR}/include" \
      -output "${XC_OUT}"
    ;;
  android)
    mkdir -p "${ROOT_DIR}/app/android/app/src/main/jniLibs"
    (
      cd "${RUST_DIR}"
      cargo ndk -t arm64-v8a -t armeabi-v7a -t x86_64 -o "${ROOT_DIR}/app/android/app/src/main/jniLibs" build --release -p project_core_ffi
    )
    ;;
  web)
    wasm-pack build "${RUST_DIR}/crates/core_wasm" --target web --release --out-dir "${ROOT_DIR}/app/web/wasm"
    ;;
  *)
    echo "Unknown target: ${TARGET} (expected: linux|macos|ios|android|web)" >&2
    exit 1
    ;;
esac
