# System Architecture (`ARCHITECTURE.md`)

`<PROJECT_NAME>` separates deterministic, compute-intensive, and security-sensitive logic into a **Rust Workspace (`rust/`)** while delegating native rendering, gestures, accessibility, and platform lifecycle to **Flutter (`app/`)**.

---

## Layer Diagram

```mermaid
flowchart TD
    UI["Flutter Presentation (app/lib/features/*)<br/>Adaptive Mobile / Web / Desktop Widgets"] --> Port["CoreBridge Port (app/lib/core/bridge/core_bridge.dart)"]
    Port -->|"dart:ffi (Android / iOS / Desktop)"| FFI["core_ffi (crates/core_ffi)<br/>extern C ABI + catch_unwind + string_free"]
    Port -->|"dart:js_interop (Web)"| WASM["core_wasm (crates/core_wasm)<br/>wasm-bindgen JS Module"]
    FFI --> Core["core_domain (crates/core_domain)<br/>#![forbid(unsafe_code)] Pure Business Logic"]
    WASM --> Core
```

---

## Crate & Package Responsibilities

1. **`rust/crates/core_domain` (`project_core`):**
   - Pure, deterministic domain models and business logic (`#![forbid(unsafe_code)]`).
   - Zero OS, filesystem, UI, FFI, or `wasm-bindgen` imports; tested directly via `cargo test`.
2. **`rust/crates/core_ffi` (`project_core_ffi`):**
   - Exposes `cdylib` (Android/Windows/Linux/macOS) and `staticlib` (iOS) C-ABI symbols matching `rust/include/project_core.h`.
   - Wraps every entrypoint in `std::panic::catch_unwind`, validates pointers and UTF-8, returns structured JSON envelopes, and provides explicit `project_core_string_free`.
3. **`rust/crates/core_wasm` (`project_core_wasm`):**
   - Exposes the exact same domain operations to Flutter Web using `wasm-bindgen`.
4. **`app/lib/core/bridge/`:**
   - Conditional exports isolate `dart:ffi` (`core_bridge_io.dart`) from `dart:js_interop` (`core_bridge_web.dart`).
   - Feature screens depend exclusively on the abstract `CoreBridge` interface, enabling fast widget testing without native binaries.
5. **`app/lib/core/theme/` & `app/lib/features/`:**
   - Token-driven Material 3 UI (`AppDesignTokens`) adapting seamlessly between `compact` (`< 600px` bottom navigation), `medium` (`600..1023px` rail), and `expanded` (`>= 1024px` extended rail).
