import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';
import 'package:project_app/main.dart';

class _FakeCoreBridge implements CoreBridge {
  @override
  String get backendLabel => 'Test Double';

  @override
  bool get isAvailable => true;

  @override
  String coreVersion() => '0.1.0-test';

  @override
  Future<AnalysisSummary> analyze(AnalysisRequest request) async =>
      AnalysisSummary(
        streamId: request.streamId,
        count: request.samples.length,
        min: 12.5,
        max: 32.0,
        mean: 20.0,
        stdDev: 6.84,
        engineVersion: coreVersion(),
      );
}

void main() {
  testWidgets('renders adaptive workbench across mobile and desktop widths', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(CrossPlatformRustApp(bridge: _FakeCoreBridge()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.textContaining('Mean: 20.00'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
