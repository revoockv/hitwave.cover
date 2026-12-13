#!/usr/bin/env bash
# Writes the notes of GitHub releases again from CHANGELOG.md and the files that each release has now. An edit made on
# GitHub by hand is replaced: change CHANGELOG.md instead. CI runs it (ci.yml, release-notes.yml); needs a signed-in gh.
#   tool/publish_release_notes.sh v1.3.0    one release
#   tool/publish_release_notes.sh           every release
set -euo pipefail
cd "$(dirname "$0")/.."

tags="$*"
[[ -n "$tags" ]] || tags="$(gh release list --limit 1000 --json tagName --jq '.[].tagName')"
notes="$(mktemp "${TMPDIR:-/tmp}/release-notes.XXXXXX")"
trap 'rm -f "$notes"' EXIT

for tag in $tags; do
  files="$(gh release view "$tag" --json assets --jq '.assets[].name')"
  # The names have no spaces (CI gives them), so they split into arguments.
  # shellcheck disable=SC2086
  tool/release_notes.sh "${tag#v}" $files > "$notes"
  gh release edit "$tag" --notes-file "$notes" >/dev/null
  echo "✓ $tag"
done
