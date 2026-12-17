import 'dart:async';

import 'package:flutter/material.dart';
import 'package:project_app/core/bridge/core_bridge.dart';
import 'package:project_app/core/bridge/core_models.dart';
import 'package:project_app/core/theme/app_tokens.dart';

/// Adaptive cross-platform workbench validating Mobile, Web, and Desktop layouts.
class WorkbenchScreen extends StatefulWidget {
  /// Creates a [WorkbenchScreen] backed by [bridge].
  const WorkbenchScreen({required this.bridge, super.key});

  /// Active platform bridge (`dart:ffi` on Native or `dart:js_interop` on Web).
  final CoreBridge bridge;

  @override
  State<WorkbenchScreen> createState() => _WorkbenchScreenState();
}

class _WorkbenchScreenState extends State<WorkbenchScreen> {
  final TextEditingController _streamController = TextEditingController(
    text: 'cross-platform-telemetry',
  );
  final TextEditingController _samplesController = TextEditingController(
    text: '12.5, 18.0, 22.5, 15.0, 32.0',
  );

  int _selectedNavIndex = 0;
  bool _isRunning = false;
  AnalysisSummary? _lastSummary;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.bridge.isAvailable) {
      unawaited(_runAnalysis());
    }
  }

  @override
  void dispose() {
    _streamController.dispose();
    _samplesController.dispose();
    super.dispose();
  }

  List<double>? _parseSamples(String raw) {
    final List<String> parts = raw
        .split(',')
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return null;
    }
    final List<double> values = <double>[];
    for (final String part in parts) {
      final double? parsed = double.tryParse(part);
      if (parsed == null) {
        return null;
      }
      values.add(parsed);
    }
    return values;
  }

  Future<void> _runAnalysis() async {
    final List<double>? parsed = _parseSamples(_samplesController.text);
    if (parsed == null) {
      setState(() {
        _errorMessage = 'Enter comma-separated numeric samples.';
        _lastSummary = null;
      });
      return;
    }

    setState(() {
      _isRunning = true;
      _errorMessage = null;
    });

    try {
      final AnalysisSummary result = await widget.bridge.analyze(
        AnalysisRequest(
          streamId: _streamController.text.trim(),
          samples: parsed,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _lastSummary = result;
        _isRunning = false;
      });
    } on CoreBridgeException catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = err.message;
        _isRunning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppDesignTokens tokens = AppDesignTokens.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isCompact =
            constraints.maxWidth < AppDesignTokens.compactBreakpoint;
        final Widget content = _buildContent(context, tokens, isCompact);

        if (isCompact) {
          return Scaffold(
            appBar: AppBar(title: const Text('<PROJECT_NAME>')),
            body: SafeArea(child: content),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedNavIndex,
              onDestinationSelected: (int idx) =>
                  setState(() => _selectedNavIndex = idx),
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.memory_outlined),
                  label: 'Rust Core',
                ),
                NavigationDestination(
                  icon: Icon(Icons.devices_outlined),
                  label: 'Targets',
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: _selectedNavIndex,
                  extended: constraints.maxWidth >=
                      AppDesignTokens.expandedBreakpoint,
                  onDestinationSelected: (int idx) =>
                      setState(() => _selectedNavIndex = idx),
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.memory_outlined),
                      label: Text('Rust Core'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.devices_outlined),
                      label: Text('Targets'),
                    ),
                  ],
                ),
                VerticalDivider(width: 1, color: tokens.borderSubtle),
                Expanded(child: content),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppDesignTokens tokens,
    bool isCompact,
  ) {
    final EdgeInsets padding = EdgeInsets.all(
      isCompact ? AppDesignTokens.spaceMd : AppDesignTokens.spaceLg,
    );
    if (_selectedNavIndex == 1) {
      return ListView(
        padding: padding,
        children: <Widget>[
          _SurfaceCard(
            tokens: tokens,
            title: 'Cross-Platform Target Matrix',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Active Bridge: ${widget.bridge.backendLabel}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mobile: Android (.so via cargo-ndk) + iOS (XCFramework staticlib)',
                  style: TextStyle(color: tokens.textSecondary),
                ),
                Text(
                  'Web: Flutter Web + Rust wasm-bindgen (wasm32-unknown-unknown)',
                  style: TextStyle(color: tokens.textSecondary),
                ),
                Text(
                  'Desktop: Windows (.dll) + Linux (.so) + macOS (.dylib)',
                  style: TextStyle(color: tokens.textSecondary),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: padding,
      children: <Widget>[
        _SurfaceCard(
          tokens: tokens,
          title: 'Rust Core Runtime Status',
          child: Row(
            children: <Widget>[
              Icon(
                widget.bridge.isAvailable
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                color:
                    widget.bridge.isAvailable ? tokens.success : tokens.warning,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.bridge.backendLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      'Core version: ${widget.bridge.coreVersion()}',
                      style: TextStyle(color: tokens.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDesignTokens.spaceMd),
        _SurfaceCard(
          tokens: tokens,
          title: 'Compute Metrics via Rust Core',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _streamController,
                decoration: const InputDecoration(
                  labelText: 'Stream ID',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _samplesController,
                decoration: const InputDecoration(
                  labelText: 'Samples (comma-separated)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDesignTokens.minTouchTarget,
                ),
                child: FilledButton(
                  onPressed: _isRunning ? null : _runAnalysis,
                  child: Text(_isRunning ? 'Running...' : 'Evaluate in Rust'),
                ),
              ),
              if (_errorMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: TextStyle(color: tokens.danger)),
              ],
              if (_lastSummary != null) ...<Widget>[
                const SizedBox(height: 16),
                Text(
                  'Count: ${_lastSummary!.count} | Mean: ${_lastSummary!.mean.toStringAsFixed(2)} | '
                  'StdDev: ${_lastSummary!.stdDev.toStringAsFixed(2)} | '
                  'Range: [${_lastSummary!.min.toStringAsFixed(2)}, ${_lastSummary!.max.toStringAsFixed(2)}]',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.tokens,
    required this.title,
    required this.child,
  });

  final AppDesignTokens tokens;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: AppDesignTokens.motionDuration(
          context,
          const Duration(milliseconds: 160),
        ),
        padding: const EdgeInsets.all(AppDesignTokens.spaceMd),
        decoration: BoxDecoration(
          color: tokens.surfaceBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}
