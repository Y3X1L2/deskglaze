#!/usr/bin/env bash
set -euo pipefail
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
parents=()
if git show-ref --verify --quiet refs/remotes/origin/dist-v1; then
  git show origin/dist-v1:app-v1.json > previous.json
  parents=(-p origin/dist-v1)
fi
node tools/fork/manifest.mjs "$1"
if [[ -f app-v1.json ]]; then
  blob=$(git hash-object -w app-v1.json)
  tree=$(printf '100644 blob %s\tapp-v1.json\n' "$blob" | git mktree)
  commit=$(git commit-tree "$tree" "${parents[@]}" -m "Publish signed fork update metadata")
  git push origin "$commit:refs/heads/dist-v1"
fi
