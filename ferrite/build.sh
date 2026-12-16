#!/usr/bin/env bash
# Ferrite — CI giả lập trong sandbox (T-003): bootstrap toolchain nếu thiếu + build + test + clippy.
# Không phụ thuộc apt/sudo; toolchain sống tại ../tools (bên cạnh thư mục dự án).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TOOLS="$ROOT/../tools"
export RUSTUP_HOME="${RUSTUP_HOME:-$TOOLS/rustup}"
export CARGO_HOME="${CARGO_HOME:-$TOOLS/cargo}"
export PATH="$CARGO_HOME/bin:$PATH"
RUSTUP_URL="https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init"

if ! command -v cargo >/dev/null 2>&1; then
    echo "[build.sh] Thiếu cargo — bootstrap toolchain qua rustup-init..."
    mkdir -p "$TOOLS" "$CARGO_HOME"
    if [ ! -x "$TOOLS/rustup-init" ]; then
        curl -fsSL -o "$TOOLS/rustup-init" "$RUSTUP_URL"
    fi
    chmod +x "$TOOLS/rustup-init"
    "$TOOLS/rustup-init" -y --profile minimal --default-toolchain stable --no-modify-path
fi

cd "$ROOT"

echo "[build.sh] cargo build --workspace --all-targets"
cargo build --workspace --all-targets

echo "[build.sh] cargo test --workspace"
cargo test --workspace

if "$CARGO_HOME/bin/rustup" component list --installed 2>/dev/null | grep -q clippy; then
    echo "[build.sh] cargo clippy --workspace --all-targets -- -D warnings"
    cargo clippy --workspace --all-targets -- -D warnings
else
    echo "[build.sh] Bỏ qua clippy (component chưa cài)."
fi

echo "[build.sh] OK — build + test (+ clippy nếu có) đều xanh."
