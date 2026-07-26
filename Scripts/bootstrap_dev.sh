#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
vendor_dir="$project_dir/Vendor"
uv_version="0.11.32"
uv_archive="$vendor_dir/uv-aarch64-apple-darwin.tar.gz"
uv_binary="$vendor_dir/uv"

mkdir -p "$vendor_dir"

if [[ -x "$uv_binary" ]]; then
    echo "Development helper already available: $uv_binary"
    exit 0
fi

curl -fL \
    "https://github.com/astral-sh/uv/releases/download/${uv_version}/uv-aarch64-apple-darwin.tar.gz" \
    -o "$uv_archive"
expected="$(curl -fsSL \
    "https://github.com/astral-sh/uv/releases/download/${uv_version}/uv-aarch64-apple-darwin.tar.gz.sha256" \
    | awk '{print $1}')"
actual="$(shasum -a 256 "$uv_archive" | awk '{print $1}')"

if [[ "$expected" != "$actual" ]]; then
    echo "uv checksum verification failed" >&2
    exit 1
fi

extract_dir="$(mktemp -d /tmp/mlxvlm-uv.XXXXXX)"
cleanup() {
    rm -rf "$extract_dir"
}
trap cleanup EXIT

tar -xzf "$uv_archive" -C "$extract_dir"
cp "$extract_dir/uv-aarch64-apple-darwin/uv" "$uv_binary"
chmod 755 "$uv_binary"

echo "Installed uv ${uv_version}: $uv_binary"
