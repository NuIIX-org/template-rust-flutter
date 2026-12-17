//! C-ABI FFI adapter for [`project_core`] used by Flutter Native platforms
//! (`Android`, `iOS`, `Windows`, `Linux`, `macOS`).
//!
//! All `extern "C"` entry points wrap work in [`std::panic::catch_unwind`] so
//! Rust panics can never unwind across the C ABI boundary.

use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::panic;
use std::ptr;

use project_core::{analyze_json, CORE_VERSION};

fn to_c_string_ptr(payload: &str) -> *mut c_char {
    match CString::new(payload) {
        Ok(cstr) => cstr.into_raw(),
        Err(_) => CString::new(r#"{"status":"err","error":"interior NUL byte in output"}"#)
            .map_or(ptr::null_mut(), CString::into_raw),
    }
}

/// Returns a static NUL-terminated UTF-8 string containing the core version.
///
/// The returned pointer is statically allocated and MUST NOT be passed to
/// [`project_core_string_free`].
#[no_mangle]
pub extern "C" fn project_core_version() -> *const c_char {
    // Null-terminated static string computed at compile time.
    concat!(env!("CARGO_PKG_VERSION"), "\0")
        .as_ptr()
        .cast::<c_char>()
}

/// Evaluates a JSON `AnalysisRequest` and returns a newly allocated C string
/// containing a JSON `CoreEnvelope`.
///
/// # Safety
///
/// - `input_json` must be either `NULL` or a valid NUL-terminated UTF-8 C string.
/// - Non-null returned pointers must be released exactly once via
///   [`project_core_string_free`].
#[no_mangle]
pub unsafe extern "C" fn project_core_analyze_json(input_json: *const c_char) -> *mut c_char {
    let result = panic::catch_unwind(|| {
        if input_json.is_null() {
            return to_c_string_ptr(r#"{"status":"err","error":"input pointer is null"}"#);
        }

        // SAFETY: Caller guarantees `input_json` is a valid NUL-terminated C string.
        let c_str = unsafe { CStr::from_ptr(input_json) };
        match c_str.to_str() {
            Ok(utf8) => to_c_string_ptr(&analyze_json(utf8)),
            Err(_) => to_c_string_ptr(r#"{"status":"err","error":"input is not valid UTF-8"}"#),
        }
    });

    match result {
        Ok(ptr) => ptr,
        Err(_) => {
            to_c_string_ptr(r#"{"status":"err","error":"internal panic captured at FFI boundary"}"#)
        }
    }
}

/// Releases a heap-allocated C string previously returned by [`project_core_analyze_json`].
///
/// # Safety
///
/// - `ptr` must be `NULL` or a pointer returned by [`project_core_analyze_json`]
///   that has not already been freed.
#[no_mangle]
pub unsafe extern "C" fn project_core_string_free(ptr: *mut c_char) {
    if ptr.is_null() {
        return;
    }
    // SAFETY: Caller transfers ownership of a pointer previously created via `CString::into_raw`.
    let _ = unsafe { CString::from_raw(ptr) };
}

/// Compile-time sanity check exposing the underlying domain version.
#[must_use]
pub fn domain_version() -> &'static str {
    CORE_VERSION
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn handles_null_and_valid_round_trip() {
        // SAFETY: Passing explicit NULL pointer as documented.
        let null_res = unsafe { project_core_analyze_json(ptr::null()) };
        assert!(!null_res.is_null());
        // SAFETY: `null_res` was returned by `project_core_analyze_json`.
        let null_text = unsafe { CStr::from_ptr(null_res) }.to_str();
        assert!(null_text.is_ok_and(|s| s.contains("input pointer is null")));
        // SAFETY: Releasing `null_res` once.
        unsafe { project_core_string_free(null_res) };

        let payload = CString::new(r#"{"stream_id":"ci-ffi","samples":[2.0,4.0,6.0]}"#);
        assert!(payload.is_ok());
        if let Ok(req) = payload {
            // SAFETY: `req` is a valid NUL-terminated CString.
            let out_ptr = unsafe { project_core_analyze_json(req.as_ptr()) };
            assert!(!out_ptr.is_null());
            // SAFETY: `out_ptr` is valid until `project_core_string_free`.
            let out_text = unsafe { CStr::from_ptr(out_ptr) }.to_str();
            assert!(out_text
                .is_ok_and(|s| s.contains(r#""status":"ok""#) && s.contains(r#""mean":4.0"#)));
            // SAFETY: Releasing `out_ptr` once.
            unsafe { project_core_string_free(out_ptr) };
        }

        // SAFETY: NULL free must be a no-op.
        unsafe { project_core_string_free(ptr::null_mut()) };
    }
}
