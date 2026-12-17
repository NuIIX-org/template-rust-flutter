import 'package:project_app/core/bridge/core_models.dart';
import 'package:project_app/core/bridge/core_bridge_stub.dart'
    if (dart.library.ffi) 'package:project_app/core/bridge/core_bridge_io.dart'
    if (dart.library.js_interop) 'package:project_app/core/bridge/core_bridge_web.dart';

/// Platform-agnostic port connecting Flutter UI to the Rust core engine.
abstract interface class CoreBridge {
  /// Human-readable runtime backend identifier (`Native FFI`, `WebAssembly`, or `Unavailable`).
  String get backendLabel;

  /// Whether the native or WASM Rust binary is currently loaded and callable.
  bool get isAvailable;

  /// Semantic version exposed by the underlying Rust crate.
  String coreVersion();

  /// Executes deterministic metric analysis in Rust and returns a typed [AnalysisSummary].
  Future<AnalysisSummary> analyze(AnalysisRequest request);
}

/// Creates the appropriate [CoreBridge] implementation for the active platform.
CoreBridge createPlatformCoreBridge() => createCoreBridgeImpl();
