# Cross-Platform Build & Packaging Guide (`CROSS_PLATFORM.md`)

---

## 1. Mobile: Android & iOS

### Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`)
- Install Android NDK and `cargo-ndk`:
  ```bash
  rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
  cargo install cargo-ndk --locked
  ./scripts/build_rust.sh android
  ```
- Compiled `.so` binaries land in `app/android/app/src/main/jniLibs/<abi>/libproject_core_ffi.so` (gitignored) and are packaged automatically into APKs/AABs by Gradle.
- Configure release keystore signing via `android/key.properties` before Play Store distribution.

### iOS (`aarch64-apple-ios` & Simulator `aarch64-apple-ios-sim`)
- Requires macOS + Xcode:
  ```bash
  ./scripts/build_rust.sh ios
  ```
- Produces `app/ios/RustCore/Frameworks/ProjectCore.xcframework` containing static archives (`libproject_core_ffi.a`) and `rust/include/project_core.h`.
- On iOS, `CoreBridge` loads symbols via `DynamicLibrary.process()` because iOS statically links the XCFramework into the app binary.
- Wire CocoaPods (`pod 'RustCore', :path => 'RustCore'`) in `app/ios/Podfile` once `ProjectCore.xcframework` is generated.

---

## 2. Web (`wasm32-unknown-unknown`)

- Install `wasm32-unknown-unknown` and `wasm-pack`:
  ```bash
  rustup target add wasm32-unknown-unknown
  cargo install wasm-pack --locked
  ./scripts/build_rust.sh web
  ```
- Outputs ES module artifacts into `app/web/wasm/`.
- `app/web/index.html` initializes `./wasm/project_core_wasm.js` into `window.projectCoreBridge`, consumed safely via Dart 3 `dart:js_interop` in `app/lib/core/bridge/core_bridge_web.dart`.

---

## 3. Desktop: Windows, Linux & macOS

- **Windows (`x64`):** `.\scripts\build_rust.ps1 -Target windows` compiles `project_core_ffi.dll` to `app/windows/rust/`. `app/windows/CMakeLists.txt` bundles it beside `project_app.exe`.
- **Linux (`x64`):** `./scripts/build_rust.sh linux` compiles `libproject_core_ffi.so` to `app/linux/rust/`. `app/linux/CMakeLists.txt` bundles it into `bundle/lib/`.
- **macOS (`arm64` + `x64` universal):** `./scripts/build_rust.sh macos` uses `lipo` to emit `app/macos/rust/libproject_core_ffi.dylib`. Set `RUST_CORE_LIB_PATH` in development or copy into `Runner.app/Contents/Frameworks/` in Xcode archive builds.
