# <PROJECT_NAME>

[![Cross-Platform CI](https://github.com/NuIIX-org/template-rust-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/NuIIX-org/template-rust-flutter/actions/workflows/ci.yml)
[![CodeQL](https://github.com/NuIIX-org/template-rust-flutter/actions/workflows/codeql.yml/badge.svg)](https://github.com/NuIIX-org/template-rust-flutter/actions/workflows/codeql.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/NuIIX-org/template-rust-flutter)

> Production **Rust Core + Flutter Native UI** template targeting **Mobile (Android & iOS)**, **Web (WASM)**, and **Desktop (Windows, Linux, macOS)** from a single deterministic core and Clean Architecture UI.

---

## Target Platform Matrix

| Platform Family | Targets | Rust Artifact | Dart / Flutter Bridge | Packaging / Bundling |
| :--- | :--- | :--- | :--- | :--- |
| **Mobile** | Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `libproject_core_ffi.so` (`cargo-ndk`) | `dart:ffi` (`DynamicLibrary.open`) | Gradle `app/android/app/src/main/jniLibs/` |
| **Mobile** | iOS (`aarch64-apple-ios`, `sim`) | `ProjectCore.xcframework` (`staticlib`) | `dart:ffi` (`DynamicLibrary.process`) | `RustCore.podspec` / XCFramework |
| **Web** | Modern Browsers (`wasm32-unknown-unknown`) | `project_core_wasm` (`wasm-bindgen`) | `dart:js_interop` (`window.projectCoreBridge`) | ES module loader in `app/web/index.html` |
| **Desktop** | Windows (`x64`) | `project_core_ffi.dll` | `dart:ffi` (`DynamicLibrary.open`) | `app/windows/CMakeLists.txt` bundle install |
| **Desktop** | Linux (`x64`) | `libproject_core_ffi.so` | `dart:ffi` (`DynamicLibrary.open`) | `app/linux/CMakeLists.txt` bundle install |
| **Desktop** | macOS (`arm64` / `x64` universal) | `libproject_core_ffi.dylib` (`lipo`) | `dart:ffi` (`DynamicLibrary.open`) | `app/macos/rust/` bundle |

---

## Quick Start

```bash
# 1. Verify the Rust workspace
cd rust
cargo fmt --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace

# 2. Build Rust artifact for your target (windows | linux | macos | ios | android | web)
./scripts/build_rust.sh linux   # or .\scripts\build_rust.ps1 -Target windows

# 3. Verify Flutter UI + live FFI integration tests
cd app
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --reporter expanded
```

---

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — 3-crate Cargo workspace, C-ABI/WASM bridges, memory ownership, and layer diagram
- [CROSS_PLATFORM.md](CROSS_PLATFORM.md) — Build & signing instructions for Android, iOS, Web WASM, and Desktop
- [AGENTS.md](AGENTS.md) — AI assistant architectural invariants and mandatory verification gates
- [CODE_STYLE.md](CODE_STYLE.md) — Rust + Dart clean code and safety rules
- [RUST_TOOLCHAIN.md](RUST_TOOLCHAIN.md) — Cargo workspace lints, FFI safety, and WASM guide
- [DART_ANALYZER.md](DART_ANALYZER.md) — Strict Dart static analysis and formatting guide
- [GIT_WORKFLOW.md](GIT_WORKFLOW.md) — Branching, Conventional Commits, and Squash & Merge workflow
- [TESTING.md](TESTING.md) — Testing pyramid across Rust unit, live FFI round-trip, and Flutter adaptive UI tests
- [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) — WCAG 2.1 AA tokens, touch targets, and responsive breakpoints
- [docs/adr/README.md](docs/adr/README.md) — Architecture Decision Records
