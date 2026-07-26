#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
artifacts_dir="$project_dir/Artifacts"
app_dir="$artifacts_dir/MLX-VLM Benchmark.app"
contents_dir="$app_dir/Contents"
resources_dir="$contents_dir/Resources"
macos_dir="$contents_dir/MacOS"
vendor_dir="$project_dir/Vendor"
uv_binary="$vendor_dir/uv"

"$project_dir/Scripts/bootstrap_dev.sh"

cd "$project_dir"
MACOSX_DEPLOYMENT_TARGET=14.0 swift build -c release --product MLXVLMWorkbench

rm -rf "$app_dir"
mkdir -p "$artifacts_dir" "$macos_dir" "$resources_dir/bin"
cp "$project_dir/.build/release/MLXVLMWorkbench" "$macos_dir/MLXVLMWorkbench"
cp "$project_dir/AppBundle/Info.plist" "$contents_dir/Info.plist"
cp "$project_dir/Backend/benchmark_backend.py" "$resources_dir/benchmark_backend.py"
cp "$project_dir/THIRD_PARTY_NOTICES.md" "$resources_dir/THIRD_PARTY_NOTICES.md"
cp "$uv_binary" "$resources_dir/bin/uv"
ditto "$project_dir/samples" "$resources_dir/Samples"
find "$resources_dir/Samples" -name '.DS_Store' -delete
chmod 755 "$macos_dir/MLXVLMWorkbench" "$resources_dir/bin/uv"

icon_work="$(mktemp -d /tmp/mlxvlm-icon.XXXXXX)"
swift "$project_dir/Tools/IconRenderer.swift" "$icon_work/icon_1024x1024.png"
iconset="$icon_work/AppIcon.iconset"
mkdir -p "$iconset"
sips -z 16 16 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_16x16.png" >/dev/null
sips -z 32 32 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_16x16@2x.png" >/dev/null
sips -z 32 32 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_32x32.png" >/dev/null
sips -z 64 64 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_32x32@2x.png" >/dev/null
sips -z 128 128 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_128x128.png" >/dev/null
sips -z 256 256 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_256x256.png" >/dev/null
sips -z 512 512 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$icon_work/icon_1024x1024.png" --out "$iconset/icon_512x512.png" >/dev/null
cp "$icon_work/icon_1024x1024.png" "$iconset/icon_512x512@2x.png"
iconutil -c icns "$iconset" -o "$resources_dir/AppIcon.icns"

sign_identity="${DEVELOPER_ID_APPLICATION:--}"
if [[ "$sign_identity" == "-" ]]; then
    codesign --force --deep --sign - "$app_dir"
else
    codesign --force --sign "$sign_identity" --options runtime --timestamp "$resources_dir/bin/uv"
    codesign --force --sign "$sign_identity" --options runtime --timestamp "$macos_dir/MLXVLMWorkbench"
    codesign --force --sign "$sign_identity" --options runtime --timestamp "$app_dir"
fi
touch "$app_dir"

echo "$app_dir"
