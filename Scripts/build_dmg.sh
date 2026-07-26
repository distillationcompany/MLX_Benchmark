#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
artifacts_dir="$project_dir/Artifacts"
app_name="MLX-VLM Benchmark.app"
app_dir="$artifacts_dir/$app_name"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app_dir/Contents/Info.plist")"
dmg_path="$artifacts_dir/MLX-VLM-Benchmark-${version}.dmg"
staging_dir="$(mktemp -d /tmp/mlxvlm-dmg.XXXXXX)"

cleanup() {
    rm -rf "$staging_dir"
}
trap cleanup EXIT

test -d "$app_dir"
ditto "$app_dir" "$staging_dir/$app_name"
ln -s /Applications "$staging_dir/Applications"

hdiutil create \
    -volname "MLX-VLM Benchmark" \
    -srcfolder "$staging_dir" \
    -format UDZO \
    -ov \
    "$dmg_path"

sign_identity="${DEVELOPER_ID_APPLICATION:--}"
if [[ "$sign_identity" != "-" ]]; then
    codesign --force --sign "$sign_identity" --timestamp "$dmg_path"
fi

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$dmg_path" \
        --keychain-profile "$NOTARY_PROFILE" \
        --wait
    xcrun stapler staple "$dmg_path"
    xcrun stapler validate "$dmg_path"
fi

echo "$dmg_path"
