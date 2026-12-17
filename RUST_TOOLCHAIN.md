# Rust Toolchain & FFI Standards (`RUST_TOOLCHAIN.md`)

Static verification and FFI boundary rules for `rust/`:

| Check | Command |
| :--- | :--- |
| Format | `cargo fmt --check` |
| Linter (zero warnings) | `cargo clippy --workspace --all-targets -- -D warnings` |
| Unit & FFI tests | `cargo test --workspace` |
| WASM compile check | `cargo check --target wasm32-unknown-unknown -p project_core_wasm` |

## Enabled Workspace Lints (`rust/Cargo.toml`)

- `unsafe_op_in_unsafe_fn = "deny"` and `clippy::undocumented_unsafe_blocks = "deny"`
- `clippy::unwrap_used = "deny"`, `clippy::expect_used = "deny"`, `clippy::panic = "deny"`
- `clippy::pedantic = "warn"` across all workspace crates
- `#![forbid(unsafe_code)]` inside pure `project_core` and `project_core_wasm`
