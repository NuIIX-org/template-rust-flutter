//! WebAssembly (`wasm-bindgen`) adapter for [`project_core`] used by Flutter Web.

#![forbid(unsafe_code)]

use project_core::{analyze_json as core_analyze_json, CORE_VERSION};
use wasm_bindgen::prelude::wasm_bindgen;

/// Returns the semantic version of the compiled WebAssembly Rust core.
#[wasm_bindgen]
#[must_use]
pub fn core_version() -> String {
    CORE_VERSION.to_owned()
}

/// Evaluates a JSON `AnalysisRequest` and returns a JSON `CoreEnvelope`.
#[wasm_bindgen]
#[must_use]
pub fn analyze_json(input_json: &str) -> String {
    core_analyze_json(input_json)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn wasm_facade_matches_core_domain() {
        assert_eq!(core_version(), CORE_VERSION);
        let out = analyze_json(r#"{"stream_id":"web-check","samples":[1.0,3.0]}"#);
        assert!(out.contains(r#""status":"ok""#));
        assert!(out.contains(r#""mean":2.0"#));
    }
}
