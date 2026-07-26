#!/bin/zsh
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"

git rev-parse --is-inside-work-tree >/dev/null

forbidden_pattern='(^|/)(\.build|Artifacts|Vendor|model|outputs|DerivedData|node_modules|__pycache__)(/|$)|\.app(/|$)|\.dmg$|\.DS_Store$|\.py[co]$'
candidate_list="$(mktemp /tmp/mlxvlm-git-candidates.XXXXXX)"
cleanup() {
    rm -f "$candidate_list"
}
trap cleanup EXIT

{
    git ls-files
    git ls-files --others --exclude-standard
} | sort -u > "$candidate_list"

if rg -n "$forbidden_pattern" "$candidate_list"; then
    echo "Generated or local-only content is present in the Git candidate set." >&2
    exit 1
fi

oversized=0
while IFS= read -r candidate_path; do
    [[ -f "$candidate_path" ]] || continue
    size="$(stat -f '%z' "$candidate_path")"
    if (( size >= 100000000 )); then
        echo "GitHub-sized file limit exceeded: $candidate_path ($size bytes)" >&2
        oversized=1
    fi
done < "$candidate_list"

if (( oversized != 0 )); then
    exit 1
fi

echo "Repository verification passed."
echo "Git candidate files: $(wc -l < "$candidate_list" | tr -d ' ')"
