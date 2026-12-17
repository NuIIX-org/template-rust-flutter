import 'dart:convert';

/// Input payload forwarded to the Rust core engine.
class AnalysisRequest {
  /// Creates an [AnalysisRequest] for a metric stream.
  const AnalysisRequest({required this.streamId, required this.samples});

  /// Logical stream identifier.
  final String streamId;

  /// Ordered finite sample measurements.
  final List<double> samples;

  /// Serializes this request into JSON for FFI or WASM transport.
  String toJsonString() =>
      jsonEncode(<String, Object?>{'stream_id': streamId, 'samples': samples});
}

/// Deterministic summary computed by the Rust `project_core` crate.
class AnalysisSummary {
  /// Creates an [AnalysisSummary].
  const AnalysisSummary({
    required this.streamId,
    required this.count,
    required this.min,
    required this.max,
    required this.mean,
    required this.stdDev,
    required this.engineVersion,
  });

  /// Parses an [AnalysisSummary] from decoded JSON map fields.
  factory AnalysisSummary.fromJson(Map<String, dynamic> json) =>
      AnalysisSummary(
        streamId: json['stream_id'] as String,
        count: (json['count'] as num).toInt(),
        min: (json['min'] as num).toDouble(),
        max: (json['max'] as num).toDouble(),
        mean: (json['mean'] as num).toDouble(),
        stdDev: (json['std_dev'] as num).toDouble(),
        engineVersion: json['engine_version'] as String,
      );

  /// Echoed stream identifier.
  final String streamId;

  /// Sample count.
  final int count;

  /// Minimum observed sample.
  final double min;

  /// Maximum observed sample.
  final double max;

  /// Arithmetic mean.
  final double mean;

  /// Population standard deviation.
  final double stdDev;

  /// Rust crate version.
  final String engineVersion;
}

/// Typed exception raised when the Rust core reports a validation or transport failure.
class CoreBridgeException implements Exception {
  /// Creates a [CoreBridgeException] with a diagnostic [message].
  const CoreBridgeException(this.message);

  /// Diagnostic error details.
  final String message;

  @override
  String toString() => 'CoreBridgeException: $message';
}

/// Parses a serialized Rust `CoreEnvelope<AnalysisSummary>` payload.
AnalysisSummary decodeCoreEnvelope(String rawJson) {
  final Object? decoded = jsonDecode(rawJson);
  if (decoded is! Map<String, dynamic>) {
    throw const CoreBridgeException('Unexpected response envelope format.');
  }
  final Object? status = decoded['status'];
  if (status == 'ok') {
    final Object? data = decoded['data'];
    if (data is Map<String, dynamic>) {
      return AnalysisSummary.fromJson(data);
    }
    throw const CoreBridgeException('Missing data object in core envelope.');
  }
  final String errorMsg =
      decoded['error'] as String? ?? 'Unknown Rust core error.';
  throw CoreBridgeException(errorMsg);
}
