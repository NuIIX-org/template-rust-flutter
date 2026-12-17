import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';

/// Creates the Flutter Web (`dart:js_interop` + `wasm-bindgen`) [CoreBridge].
CoreBridge createCoreBridgeImpl() => const WebWasmCoreBridge();

extension type _JsProjectCoreBridge(JSObject _) implements JSObject {
  external JSString version();
  external JSString analyzeJson(JSString inputJson);
}

/// WebAssembly bridge delegating to `window.projectCoreBridge`.
class WebWasmCoreBridge implements CoreBridge {
  /// Creates a [WebWasmCoreBridge].
  const WebWasmCoreBridge();

  _JsProjectCoreBridge? get _jsBridge {
    final JSAny? candidate = globalContext['projectCoreBridge'];
    if (candidate == null || candidate.isUndefinedOrNull) {
      return null;
    }
    return candidate as _JsProjectCoreBridge;
  }

  @override
  String get backendLabel => 'WebAssembly (wasm-bindgen)';

  @override
  bool get isAvailable => _jsBridge != null;

  @override
  String coreVersion() {
    final _JsProjectCoreBridge? bridge = _jsBridge;
    if (bridge == null) {
      return 'wasm-not-loaded';
    }
    return bridge.version().toDart;
  }

  @override
  Future<AnalysisSummary> analyze(AnalysisRequest request) async {
    final _JsProjectCoreBridge? bridge = _jsBridge;
    if (bridge == null) {
      throw const CoreBridgeException(
        'Rust WASM bundle is not loaded. Build via scripts/build_rust and reload.',
      );
    }
    final String rawEnvelope =
        bridge.analyzeJson(request.toJsonString().toJS).toDart;
    return decodeCoreEnvelope(rawEnvelope);
  }
}
