# Code Style Standard (`CODE_STYLE.md`)

1. **Clarity & Modularity:** Keep functions small, cohesive, and single-purpose with shallow nesting and early returns.
2. **Type & Memory Safety:** Enforce strict Rust workspace lints (`-D warnings`, zero `unwrap`/`expect` in production crates) and strict Dart analyzer rules (`strict-casts`, `strict-inference`, `strict-raw-types`).
3. **Boundary Discipline:** Never let Rust panics unwind across `extern "C"` (`std::panic::catch_unwind` required); release FFI-allocated strings in `try / finally`.
4. **Documentation:** Document all public Rust items (`missing_docs`) and public Dart APIs (`public_member_api_docs` with `///`). Comment *why*, not *what*.
5. **Formatting:** Always run `cargo fmt` and `dart format` before committing.
