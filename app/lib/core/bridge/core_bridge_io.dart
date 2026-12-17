import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';

typedef _NativeVersionC = Pointer<Utf8> Function();
typedef _NativeVersionDart = Pointer<Utf8> Function();

typedef _NativeAnalyzeC = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _NativeAnalyzeDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef _NativeStringFreeC = Void Function(Pointer<Utf8>);
typedef _NativeStringFreeDart = void Function(Pointer<Utf8>);

/// Creates the native `dart:ffi` [CoreBridge] for Android, iOS, Windows, Linux, and macOS.
CoreBridge createCoreBridgeImpl() => FfiCoreBridge.tryOpen();

/// Native FFI implementation backed by `project_core_ffi`.
class FfiCoreBridge implements CoreBridge {
  FfiCoreBridge._(DynamicLibrary lib)
      : _versionFn = lib.lookupFunction<_NativeVersionC, _NativeVersionDart>(
          'project_core_version',
        ),
        _analyzeFn = lib.lookupFunction<_NativeAnalyzeC, _NativeAnalyzeDart>(
          'project_core_analyze_json',
        ),
        _freeFn = lib.lookupFunction<_NativeStringFreeC, _NativeStringFreeDart>(
          'project_core_string_free',
        );

  /// Attempts to open the compiled Rust library, falling back cleanly if unbuilt.
  static CoreBridge tryOpen() {
    try {
      final DynamicLibrary library = _openDynamicLibrary();
      return FfiCoreBridge._(library);
    } on ArgumentError catch (err) {
      return _MissingNativeBridge(err.message.toString());
    }
  }

  static DynamicLibrary _openDynamicLibrary() {
    final String? overridePath = Platform.environment['RUST_CORE_LIB_PATH'];
    if (overridePath != null && overridePath.isNotEmpty) {
      return DynamicLibrary.open(overridePath);
    }
    if (Platform.isIOS) {
      return DynamicLibrary.process();
    }
    if (Platform.isAndroid) {
      return DynamicLibrary.open('libproject_core_ffi.so');
    }
    if (Platform.isWindows) {
      return _openFirstExisting(<String>[
        'project_core_ffi.dll',
        'rust/target/release/project_core_ffi.dll',
        '../rust/target/release/project_core_ffi.dll',
      ]);
    }
    if (Platform.isMacOS) {
      return _openFirstExisting(<String>[
        'libproject_core_ffi.dylib',
        'rust/target/release/libproject_core_ffi.dylib',
        '../rust/target/release/libproject_core_ffi.dylib',
      ]);
    }
    if (Platform.isLinux) {
      return _openFirstExisting(<String>[
        'libproject_core_ffi.so',
        'rust/target/release/libproject_core_ffi.so',
        '../rust/target/release/libproject_core_ffi.so',
      ]);
    }
    return DynamicLibrary.process();
  }

  static DynamicLibrary _openFirstExisting(List<String> candidates) {
    for (final String candidate in candidates) {
      if (File(candidate).existsSync()) {
        return DynamicLibrary.open(candidate);
      }
    }
    return DynamicLibrary.open(candidates.first);
  }

  final _NativeVersionDart _versionFn;
  final _NativeAnalyzeDart _analyzeFn;
  final _NativeStringFreeDart _freeFn;

  @override
  String get backendLabel => 'Native FFI (${Platform.operatingSystem})';

  @override
  bool get isAvailable => true;

  @override
  String coreVersion() => _versionFn().toDartString();

  @override
  Future<AnalysisSummary> analyze(AnalysisRequest request) async {
    final Pointer<Utf8> inputPtr = request.toJsonString().toNativeUtf8();
    Pointer<Utf8> outputPtr = nullptr;
    try {
      outputPtr = _analyzeFn(inputPtr);
      if (outputPtr == nullptr) {
        throw const CoreBridgeException('Rust FFI returned a NULL pointer.');
      }
      return decodeCoreEnvelope(outputPtr.toDartString());
    } finally {
      malloc.free(inputPtr);
      if (outputPtr != nullptr) {
        _freeFn(outputPtr);
      }
    }
  }
}

class _MissingNativeBridge implements CoreBridge {
  const _MissingNativeBridge(this._reason);

  final String _reason;

  @override
  String get backendLabel => 'Native FFI (library not built)';

  @override
  bool get isAvailable => false;

  @override
  String coreVersion() => 'not-built';

  @override
  Future<AnalysisSummary> analyze(AnalysisRequest request) async {
    throw CoreBridgeException(
      'Native Rust FFI library is not built ($_reason). Run scripts/build_rust first.',
    );
  }
}
