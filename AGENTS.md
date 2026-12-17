# AI Assistant Engineering Invariants (`AGENTS.md`)

## 1. Universal Rules

- Never commit directly to `main`; use `<type>/issue-<N>-<slug>` or `<type>/<slug>` branches.
- Follow Conventional Commits (`<type>(<scope>): <imperative lowercase description>`).
- Never commit `.env`, signing keystores (`*.jks`, `*.keystore`), or staged binaries (`app/web/wasm/`, `jniLibs/`, `*.dll`, `*.so`, `*.dylib`).
- Record architectural and ABI/bridge decisions in `docs/adr/NNNN-title.md`.

## 2. Rust Core Invariants (`rust/`)

- **`core_domain` (`project_core`):** keep `#![forbid(unsafe_code)]`, zero platform/FFI/WASM/UI dependencies, and zero `.unwrap()` / `.expect()` / `panic!()` in non-test code.
- **`core_ffi` (`project_core_ffi`):** wrap every `extern "C"` function in `std::panic::catch_unwind`, document `# Safety` and `// SAFETY:` invariants, and keep allocation/free ownership symmetric (`project_core_string_free`).
- **`core_wasm` (`project_core_wasm`):** keep JSON/envelope behavior identical to `core_ffi`.

## 3. Flutter Native UI Invariants (`app/`)

- Feature widgets must depend only on `CoreBridge`, never importing `dart:ffi` or `dart:js_interop` directly.
- Never hardcode numeric colors or styles inside feature widgets; use `AppDesignTokens` (`docs/DESIGN_SYSTEM.md`).
- Support all 3 layout breakpoints (`compact`, `medium`, `expanded`) and `MediaQuery.disableAnimationsOf(context)`.

## 4. Mandatory Verification Gate

```bash
cd rust
cargo fmt --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
cargo check --target wasm32-unknown-unknown -p project_core_wasm

cd ../app
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --reporter expanded
```
