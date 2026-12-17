//! Pure platform-agnostic business logic core for `<PROJECT_NAME>`.
//!
//! This crate forbids `unsafe` code and contains zero UI, FFI, or WASM
//! dependencies so domain rules remain deterministic and testable everywhere.

#![forbid(unsafe_code)]

use serde::{Deserialize, Serialize};
use thiserror::Error;

/// Semantic version of the Rust core crate.
pub const CORE_VERSION: &str = env!("CARGO_PKG_VERSION");

/// Domain-level validation and execution errors.
#[derive(Debug, Error, Clone, PartialEq, Eq, Serialize)]
pub enum CoreError {
    /// Input JSON failed validation or deserialization.
    #[error("invalid request payload: {0}")]
    InvalidPayload(String),
    /// Numeric slice contained no finite observations.
    #[error("metrics input must contain at least one finite sample")]
    EmptySamples,
    /// Non-finite floating point value was provided.
    #[error("non-finite value detected at index {index}")]
    NonFiniteSample {
        /// Zero-based sample index containing `NaN` or `Inf`.
        index: usize,
    },
}

/// Typed request payload accepted by the cross-platform domain engine.
#[derive(Debug, Clone, Deserialize, Serialize, PartialEq)]
pub struct AnalysisRequest {
    /// Logical workload or telemetry stream identifier.
    pub stream_id: String,
    /// Ordered finite metric samples.
    pub samples: Vec<f64>,
}

/// Deterministic summary produced by the domain engine.
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct AnalysisSummary {
    /// Echoed stream identifier.
    pub stream_id: String,
    /// Number of valid processed samples.
    pub count: usize,
    /// Minimum observed value.
    pub min: f64,
    /// Maximum observed value.
    pub max: f64,
    /// Arithmetic mean of all samples.
    pub mean: f64,
    /// Population standard deviation of all samples.
    pub std_dev: f64,
    /// Core engine version that produced this result.
    pub engine_version: String,
}

/// Serialized boundary envelope shared across FFI (`dart:ffi`) and WASM (`dart:js_interop`).
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
#[serde(tag = "status", rename_all = "snake_case")]
pub enum CoreEnvelope<T> {
    /// Operation succeeded with typed data.
    Ok {
        /// Domain result payload.
        data: T,
    },
    /// Operation failed cleanly with a typed message.
    Err {
        /// Human-readable diagnostic error message.
        error: String,
    },
}

/// Evaluates deterministic statistics over a validated metric stream.
///
/// # Errors
///
/// Returns [`CoreError`] when `stream_id` is blank, `samples` is empty, or any
/// observation is non-finite (`NaN` / `±Infinity`).
pub fn analyze_request(request: &AnalysisRequest) -> Result<AnalysisSummary, CoreError> {
    if request.stream_id.trim().is_empty() {
        return Err(CoreError::InvalidPayload(
            "stream_id must not be empty".to_owned(),
        ));
    }
    if request.samples.is_empty() {
        return Err(CoreError::EmptySamples);
    }

    let mut min_val = f64::INFINITY;
    let mut max_val = f64::NEG_INFINITY;
    let mut sum = 0.0_f64;

    for (index, &value) in request.samples.iter().enumerate() {
        if !value.is_finite() {
            return Err(CoreError::NonFiniteSample { index });
        }
        if value < min_val {
            min_val = value;
        }
        if value > max_val {
            max_val = value;
        }
        sum += value;
    }

    #[allow(clippy::cast_precision_loss)]
    let count_f64 = request.samples.len() as f64;
    let mean = sum / count_f64;
    let variance = request
        .samples
        .iter()
        .map(|&v| {
            let diff = v - mean;
            diff * diff
        })
        .sum::<f64>()
        / count_f64;

    Ok(AnalysisSummary {
        stream_id: request.stream_id.trim().to_owned(),
        count: request.samples.len(),
        min: min_val,
        max: max_val,
        mean,
        std_dev: variance.sqrt(),
        engine_version: CORE_VERSION.to_owned(),
    })
}

/// Executes [`analyze_request`] over a JSON boundary and always returns a JSON [`CoreEnvelope`].
#[must_use]
pub fn analyze_json(input_json: &str) -> String {
    let envelope: CoreEnvelope<AnalysisSummary> =
        match serde_json::from_str::<AnalysisRequest>(input_json) {
            Ok(req) => match analyze_request(&req) {
                Ok(summary) => CoreEnvelope::Ok { data: summary },
                Err(err) => CoreEnvelope::Err {
                    error: err.to_string(),
                },
            },
            Err(err) => CoreEnvelope::Err {
                error: CoreError::InvalidPayload(err.to_string()).to_string(),
            },
        };

    serde_json::to_string(&envelope)
        .unwrap_or_else(|e| format!(r#"{{"status":"err","error":"serialization failure: {e}"}}"#))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn analyzes_valid_samples_deterministically() {
        let req = AnalysisRequest {
            stream_id: "telemetry-alpha".to_owned(),
            samples: vec![10.0, 20.0, 30.0, 40.0],
        };
        let summary = analyze_request(&req);
        assert!(summary.is_ok());
        if let Ok(res) = summary {
            assert_eq!(res.count, 4);
            assert!((res.min - 10.0).abs() < f64::EPSILON);
            assert!((res.max - 40.0).abs() < f64::EPSILON);
            assert!((res.mean - 25.0).abs() < f64::EPSILON);
            assert!((res.std_dev - 11.180_339_887_498_949).abs() < 1e-12);
        }
    }

    #[test]
    fn rejects_empty_and_non_finite_inputs() {
        let empty = AnalysisRequest {
            stream_id: "s1".to_owned(),
            samples: Vec::new(),
        };
        assert_eq!(analyze_request(&empty), Err(CoreError::EmptySamples));

        let non_finite = AnalysisRequest {
            stream_id: "s1".to_owned(),
            samples: vec![1.0, f64::NAN],
        };
        assert_eq!(
            analyze_request(&non_finite),
            Err(CoreError::NonFiniteSample { index: 1 })
        );
    }

    #[test]
    fn json_boundary_encodes_errors_without_panicking() {
        let raw = analyze_json(r#"{"stream_id":"","samples":[1.0]}"#);
        assert!(raw.contains(r#""status":"err""#));

        let invalid = analyze_json("{not json}");
        assert!(invalid.contains(r#""status":"err""#));
    }
}
