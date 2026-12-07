#!/usr/bin/env bash
set -euo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
RECORDER="$REPO/demo/record.sh"
failed=0

committed_media=$(git -C "$REPO" ls-files |
  grep -iE '\.(png|jpe?g|gif|webp|bmp|tiff?|mp4|webm|mov|mkv|avi|cast)$|^(media|captures)/' | sed 's/^/  /' || true)
if [ -n "$committed_media" ]; then
  echo "demo media belong in release assets, not the repository:" >&2
  echo "$committed_media" >&2
  failed=1
fi

if [ -e "$RECORDER" ]; then
  if ! grep -qF "VALUES ('active_theme', 'doom')" "$RECORDER"; then
    echo "demo/record.sh must set thurbox's active_theme to the literal doom" >&2
    failed=1
  fi
  if grep -qE '\$\{?THEME\b' "$RECORDER"; then
    echo "demo/record.sh must not read the thurbox theme from a variable" >&2
    failed=1
  fi
fi

exit "$failed"
