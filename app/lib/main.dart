import 'package:flutter/material.dart';
import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/theme/app_tokens.dart';
import 'package:project_app/features/workbench/presentation/workbench_screen.dart';

/// Application entrypoint injecting the platform-specific [CoreBridge].
void main() {
  final CoreBridge bridge = createPlatformCoreBridge();
  runApp(CrossPlatformRustApp(bridge: bridge));
}

/// Root [MaterialApp] themed with light/dark [AppDesignTokens].
class CrossPlatformRustApp extends StatelessWidget {
  /// Creates the root application widget with an injected [CoreBridge].
  const CrossPlatformRustApp({required this.bridge, super.key});

  /// Bridge port used by feature screens.
  final CoreBridge bridge;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '<PROJECT_NAME>',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: WorkbenchScreen(bridge: bridge),
      );
}
