import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';

void main() {
  group('CoreEnvelope contract', () {
    test('decodes valid ok envelope', () {
      const String payload =
          '{"status":"ok","data":{"stream_id":"alpha","count":3,"min":1.0,"max":5.0,"mean":3.0,"std_dev":1.63299,"engine_version":"0.1.0"}}';
      final AnalysisSummary summary = decodeCoreEnvelope(payload);
      expect(summary.streamId, 'alpha');
      expect(summary.count, 3);
      expect(summary.mean, closeTo(3.0, 1e-9));
    });

    test('throws CoreBridgeException on err envelope', () {
      const String payload =
          '{"status":"err","error":"metrics input must contain at least one finite sample"}';
      expect(
        () => decodeCoreEnvelope(payload),
        throwsA(isA<CoreBridgeException>()),
      );
    });
  });

  test('executes live Rust FFI round-trip when RUST_CORE_LIB_PATH is set',
      () async {
    final String? nativeLib = Platform.environment['RUST_CORE_LIB_PATH'];
    if (nativeLib == null || nativeLib.isEmpty) {
      return;
    }

    final CoreBridge bridge = createPlatformCoreBridge();
    expect(bridge.isAvailable, isTrue);
    expect(bridge.coreVersion(), isNotEmpty);

    final AnalysisSummary result = await bridge.analyze(
      const AnalysisRequest(
        streamId: 'live-ffi-test',
        samples: <double>[2.0, 4.0, 6.0],
      ),
    );
    expect(result.count, 3);
    expect(result.mean, closeTo(4.0, 1e-9));
  });
}
