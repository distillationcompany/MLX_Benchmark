#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
dmg_path="${1:-"$project_dir/Artifacts/MLX-VLM-Benchmark-1.6.dmg"}"
mount_dir="$(mktemp -d /tmp/mlxvlm-dmg-mount.XXXXXX)"
attached=0

cleanup() {
    if [[ "$attached" == "1" ]]; then
        hdiutil detach "$mount_dir" -quiet || true
    fi
    rmdir "$mount_dir" 2>/dev/null || true
}
trap cleanup EXIT

test -f "$dmg_path"
hdiutil attach "$dmg_path" -nobrowse -readonly -mountpoint "$mount_dir" -quiet
attached=1

app_dir="$mount_dir/MLX-VLM Benchmark.app"
test -d "$app_dir"
test -L "$mount_dir/Applications"
test "$(readlink "$mount_dir/Applications")" = "/Applications"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app_dir/Contents/Info.plist")" = "1.6"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app_dir/Contents/Info.plist")" = "7"
codesign --verify --deep --strict --verbose=2 "$app_dir"

if [[ "${REQUIRE_NOTARIZATION:-0}" == "1" ]]; then
    xcrun stapler validate "$dmg_path"
    spctl --assess --type open --context context:primary-signature -v "$dmg_path"
fi

echo "DMG verification passed."
