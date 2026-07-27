#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
app_dir="$project_dir/Artifacts/MLX-VLM Benchmark.app"

test -d "$app_dir"
test -x "$app_dir/Contents/MacOS/MLXVLMWorkbench"
test -x "$app_dir/Contents/Resources/bin/uv"
test -f "$app_dir/Contents/Resources/benchmark_backend.py"
test -f "$app_dir/Contents/Resources/AppIcon.icns"
test -f "$app_dir/Contents/Resources/THIRD_PARTY_NOTICES.md"

plutil -lint "$app_dir/Contents/Info.plist"
test "$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$app_dir/Contents/Info.plist")" = "14.0"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app_dir/Contents/Info.plist")" = "1.6"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app_dir/Contents/Info.plist")" = "7"
test "$(file "$app_dir/Contents/MacOS/MLXVLMWorkbench" | grep -c 'arm64')" -ge 1
codesign --verify --deep --strict --verbose=2 "$app_dir"
"$app_dir/Contents/Resources/bin/uv" --version
/usr/bin/python3 -m py_compile "$app_dir/Contents/Resources/benchmark_backend.py"
if rg -n '[一-龥]' "$project_dir/Sources/MLXVLMWorkbench"; then
    echo "Non-English CJK text found in the SwiftUI front end." >&2
    exit 1
fi
test ! -d "$app_dir/Contents/Resources/model"
test "$(find "$project_dir/samples/images" -maxdepth 1 -type f -name '*.png' | wc -l | tr -d ' ')" = "5"
test "$(find "$project_dir/samples/spreadsheets" -maxdepth 1 -type f -name '*.xlsx' | wc -l | tr -d ' ')" = "5"
test "$(find "$app_dir/Contents/Resources/Samples/images" -maxdepth 1 -type f -name '*.png' | wc -l | tr -d ' ')" = "5"
test "$(find "$app_dir/Contents/Resources/Samples/spreadsheets" -maxdepth 1 -type f -name '*.xlsx' | wc -l | tr -d ' ')" = "5"
test "$(find "$app_dir/Contents/Resources/Samples/spreadsheet-previews" -maxdepth 1 -type f -name '*.png' | wc -l | tr -d ' ')" = "5"

echo "Bundle verification passed."
