#!/bin/bash
# Make the capture filename prefixes configurable so recordings can be named
# "sr_<timestamp>.mp4" instead of the hardcoded "screenrecording-<timestamp>.mp4".
#
# Upstream hardcodes the prefix in the filename, so the only knob is the output
# directory. This rewrites the filename lines to honour
# OMARCHY_SCREENSHOT_PREFIX / OMARCHY_SCREENRECORD_PREFIX, defaulting to the
# stock names when unset (so unpatched behaviour is preserved).
#
# The actual values are exported from ~/.config/hypr/hyprland.lua via hl.env.
#
# Idempotent: safe to run repeatedly. Re-applied after Omarchy upgrades by
# ~/.config/omarchy/hooks/post-update.d/.

set -euo pipefail

SHOT="${OMARCHY_SCREENSHOT_BIN:-/usr/bin/omarchy-capture-screenshot}"
REC="${OMARCHY_SCREENRECORD_BIN:-/usr/bin/omarchy-capture-screenrecording}"
MARKER="omarchy-patch:capture-filename-prefix"

patch_file() {
  local file=$1 old=$2 new=$3 patched sudo=()
  [[ -f $file ]] || { echo "not found: $file" >&2; return 1; }
  grep -q "$MARKER" "$file" && { echo "already patched: $file"; return 0; }
  grep -qF "$old" "$file" || { echo "pattern not found in $file: $old" >&2; return 1; }

  # Literal (non-regex) replacement of the first matching line, with a marker
  # comment above it so re-runs are no-ops.
  patched=$(awk -v old="$old" -v new="$new" -v marker="# $MARKER" '
    !done && (at = index($0, old)) {
      match($0, /^[[:space:]]*/)
      print substr($0, 1, RLENGTH) marker
      $0 = substr($0, 1, at - 1) new substr($0, at + length(old))
      done = 1
    }
    { print }
  ' "$file") || return 1

  # Never install a script that doesn't parse.
  bash -n <<<"$patched" || { echo "patched script is invalid: $file" >&2; return 1; }

  # tee writes in place, so the file keeps its owner and mode.
  [[ -w $file ]] || sudo=(sudo)
  printf '%s\n' "$patched" | "${sudo[@]}" tee "$file" >/dev/null || return 1
  echo "patched: $file"
}

# The two files are patched independently: an upstream rewrite of one must not
# stop the other from being patched.
failed=0

patch_file "$REC" \
  'local filename="$OUTPUT_DIR/screenrecording-$(date' \
  'local filename="$OUTPUT_DIR/${OMARCHY_SCREENRECORD_PREFIX:-screenrecording-}$(date' || failed=1

# Newer Omarchy hands screenshots to Omasnap, which names the file itself, so
# the wrapper has no filename line to patch.
if grep -q 'exec omasnap' "$SHOT"; then
  echo "skipped: $SHOT (Omasnap names the file)"
else
  patch_file "$SHOT" \
    'FILENAME="screenshot-$(date' \
    'FILENAME="${OMARCHY_SCREENSHOT_PREFIX:-screenshot-}$(date' || failed=1
fi

exit "$failed"
