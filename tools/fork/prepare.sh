#!/usr/bin/env bash
set -euo pipefail
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
version() { python3 -c 'import tomllib;print(tomllib.load(open("Cargo.toml","rb"))["package"]["version"])'; }
v=$(version)
valid='^[0-9]+\.[0-9]+\.[0-9]+$'
[[ "$v" =~ $valid ]]
if [[ "$GITHUB_EVENT_NAME" == schedule || "$SYNC" == true ]]; then
  tag=$(gh api repos/perfree/deskglaze/releases/latest --jq .tag_name)
  new=${tag#v}
  [[ "$tag" == "v$new" && "$new" =~ $valid ]]
  if [[ "$new" != "$v" && $(printf '%s\n' "$new" "$v" | sort -V | tail -1) == "$new" ]]; then
    git fetch --no-tags https://github.com/perfree/deskglaze.git "refs/tags/$tag"
    target=$(git rev-parse 'FETCH_HEAD^{commit}')
    # Never take workflow or publisher changes from the upstream automation.
    git merge --no-commit --no-ff "$target" || git rev-parse --verify MERGE_HEAD
    git restore --source=HEAD --staged --worktree -- .github tools/fork tools/release/lib release.conf
    git diff --name-only --diff-filter=U
    git write-tree >/dev/null
    [[ "$(version)" == "$new" ]]
    git commit -m "Merge perfree/deskglaze $tag with fork customizations"
    git push origin "HEAD:refs/heads/build/$tag-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
    v=$new
  fi
fi
for key in card_transparency control_transparency bar_gradient; do
  grep -F "\"$key\"" src/settings.rs >/dev/null
  grep -F "$key =" src/config.rs >/dev/null
done
grep -F 'Y3X1L2/deskglaze' src/update.rs >/dev/null
grep -F 'update-meta-fork' src/dist.rs >/dev/null
echo "version=$v" >> "$GITHUB_OUTPUT"
echo "sha=$(git rev-parse HEAD)" >> "$GITHUB_OUTPUT"
if git show-ref --verify --quiet "refs/tags/v$v"; then
  echo 'release=false' >> "$GITHUB_OUTPUT"
  if [[ "$GITHUB_EVENT_NAME" == schedule ]]; then echo 'skip=true' >> "$GITHUB_OUTPUT"; fi
else
  echo 'release=true' >> "$GITHUB_OUTPUT"
fi
