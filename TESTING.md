# Testing Strategy (`TESTING.md`)

1. **Rust Pure Core (`rust/crates/core_domain`):** deterministic unit and error-path tests validating domain invariants with `cargo test`.
2. **FFI & WASM Boundaries (`core_ffi`, `core_wasm`):** test NULL pointers, invalid UTF-8, `project_core_string_free(NULL)`, and identical JSON envelopes across FFI and WASM.
3. **Live Rust <-> Dart FFI Integration (`app/test/core_bridge_test.dart`):** CI builds `project_core_ffi` and sets `RUST_CORE_LIB_PATH` so `flutter test` executes real native FFI round-trips.
4. **Adaptive Widget Tests (`app/test/widget_test.dart`):** inject fake `CoreBridge` and verify both compact mobile (`NavigationBar`) and desktop/wide web (`NavigationRail`) layouts.
