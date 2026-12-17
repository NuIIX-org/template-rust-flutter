import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';

/// Fallback stub bridge when neither FFI nor JS interop is available.
CoreBridge createCoreBridgeImpl() => const _UnavailableCoreBridge();

class _UnavailableCoreBridge implements CoreBridge {
  const _UnavailableCoreBridge();

  @override
  String get backendLabel => 'Unavailable';

  @override
  bool get isAvailable => false;

  @override
  String coreVersion() => 'unloaded';

  @override
  Future<AnalysisSummary> analyze(AnalysisRequest request) async {
    throw const CoreBridgeException(
      'Unsupported target: neither dart:ffi nor dart:js_interop is available.',
    );
  }
}
