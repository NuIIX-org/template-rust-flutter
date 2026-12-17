<#
.SYNOPSIS
    Builds the Rust Core artifacts for Desktop, Web (WASM), and Android.

.EXAMPLE
    .\scripts\build_rust.ps1 -Target windows
    .\scripts\build_rust.ps1 -Target web
    .\scripts\build_rust.ps1 -Target android
#>
[CmdletBinding()]
param(
    [ValidateSet("windows", "linux", "web", "android", "all-local")]
    [string]$Target = "windows"
)

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $PSScriptRoot
$RustDir = Join-Path $RootDir "rust"

function Build-DesktopWindows {
    Write-Host "[rust] Building project_core_ffi for Windows..."
    & cargo build --manifest-path (Join-Path $RustDir "Cargo.toml") --release -p project_core_ffi
    $outDir = Join-Path $RootDir "app\windows\rust"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    Copy-Item -Force (Join-Path $RustDir "target\release\project_core_ffi.dll") $outDir
}

function Build-WebWasm {
    Write-Host "[rust] Building project_core_wasm for Web (wasm32-unknown-unknown)..."
    $outDir = Join-Path $RootDir "app\web\wasm"
    & wasm-pack build (Join-Path $RustDir "crates\core_wasm") --target web --release --out-dir $outDir
}

function Build-AndroidJni {
    Write-Host "[rust] Building project_core_ffi for Android ABIs via cargo-ndk..."
    $outDir = Join-Path $RootDir "app\android\app\src\main\jniLibs"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    Push-Location $RustDir
    try {
        & cargo ndk -t arm64-v8a -t armeabi-v7a -t x86_64 -o $outDir build --release -p project_core_ffi
    } finally {
        Pop-Location
    }
}

switch ($Target) {
    "windows" { Build-DesktopWindows }
    "web" { Build-WebWasm }
    "android" { Build-AndroidJni }
    "all-local" {
        Build-DesktopWindows
        Build-WebWasm
    }
    default { throw "Use scripts/build_rust.sh on Linux/macOS targets." }
}
