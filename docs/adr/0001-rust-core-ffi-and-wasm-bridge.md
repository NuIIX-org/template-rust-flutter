# ADR-0001: Rust Core Workspace + C-ABI FFI & WASM Bridge for Native UI

- **Date:** 2026-12-18
- **Status:** Accepted
- **Owner:** `@NuIIX`

## Context

`<PROJECT_NAME>` targets **Mobile (Android & iOS)**, **Web (WASM)**, and **Desktop (Windows, Linux, macOS)** while sharing a deterministic, memory-safe business core in Rust and a unified native UI in Flutter.

## Considered Alternatives

1. **Pure Dart core:** duplicates systems/crypto logic and misses Rust's zero-cost abstractions and compile-time safety guarantees.
2. **Codegen-heavy RPC frameworks:** couple workspace builds to external code generator CLIs before `cargo test` or `flutter test` can run.
3. **3-crate Rust Workspace (`core_domain`, `core_ffi`, `core_wasm`) behind an abstract Dart `CoreBridge` port:** zero external codegen lock-in, explicit C-ABI ownership (`catch_unwind` + `string_free`), and native `dart:js_interop` on Web.

## Decision

Split the Rust workspace into `core_domain` (`#![forbid(unsafe_code)]`), `core_ffi` (`cdylib` + `staticlib` C-ABI), and `core_wasm` (`wasm-bindgen`), connected to Flutter UI exclusively through the abstract `CoreBridge` interface (`dart:ffi` on Native, `dart:js_interop` on Web).

## Consequences

### Positive
- Every domain invariant compiles and tests natively with `cargo test --workspace` in seconds.
- Live Rust FFI round-trips execute inside `flutter test` in CI via `RUST_CORE_LIB_PATH`.

### Trade-offs & Risks
- Large binary/high-frequency payloads should graduate from JSON envelopes to zero-copy structs or typed buffers if profiling indicates serialization overhead.

### Verification
- Enforced via `cargo clippy -- -D warnings`, `cargo check --target wasm32-unknown-unknown`, `flutter analyze --fatal-infos --fatal-warnings`, and `ci.yml` cross-platform builds.
