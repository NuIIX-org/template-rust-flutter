# GitHub Copilot Code Review Instructions

Follow [`AGENTS.md`](../AGENTS.md), [`ARCHITECTURE.md`](../ARCHITECTURE.md), [`RUST_TOOLCHAIN.md`](../RUST_TOOLCHAIN.md), [`DART_ANALYZER.md`](../DART_ANALYZER.md), and [`docs/DESIGN_SYSTEM.md`](../docs/DESIGN_SYSTEM.md) when reviewing Pull Requests.

## PR Review Checklist (Rust Core + Flutter Native UI)

1. **Rust Core & FFI Safety:**
   - Ensure `rust/crates/core_domain` keeps `#![forbid(unsafe_code)]` with zero UI/FFI/WASM imports and zero `.unwrap()` / `.expect()` / `panic!()`.
   - Verify all `extern "C"` functions in `core_ffi` wrap execution in `std::panic::catch_unwind`, validate `NULL`/UTF-8, document `# Safety` + `// SAFETY:`, and pair heap allocations with `project_core_string_free`.
2. **Cross-Platform Parity (Mobile, Web, Desktop):**
   - Confirm feature code depends only on `CoreBridge` and never imports `dart:ffi` or `dart:js_interop` directly.
   - Verify any contract changes update both `core_ffi` and `core_wasm` identically, as well as `rust/include/project_core.h`.
3. **Flutter UI & Accessibility:**
   - Reject hardcoded colors or styles; require `AppDesignTokens.of(context)`.
   - Verify adaptive layouts (`compact`/`medium`/`expanded`), `>= 48dp` touch targets, and `AppDesignTokens.motionDuration`.
4. **Tests & ADRs:**
   - Require Rust tests, live FFI or widget tests, and `docs/adr/` updates for ABI or architectural changes.
