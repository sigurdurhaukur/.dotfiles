#!/bin/bash
# Auto-detect keyboard and start kmonad with the correct input device.
# Run this script instead of launching kmonad directly.

CONFIG="/Users/sigurdurhaukur/.config/haukur-keymaps.kbd"
TMPCONFIG="/tmp/kmonad-active.kbd"
LIST_KEYBOARDS="/Users/sigurdurhaukur/.config/list-keyboards"

# Ask for the sudo password up front, in the foreground. The sudo calls
# below use -n so they fail fast instead of hanging in the background
# waiting for a password prompt that can never be shown.
if ! sudo -v; then
  echo "ERROR: sudo authentication failed (run from a real terminal)." >&2
  exit 1
fi

# Priority order: external keyboards first, internal as fallback.
# Add/remove names here as needed (must match list-keyboards output exactly).
PRIORITY=(
  "Ducky One 3 SF RGB"
  "Ducky One2 SF RGB"
  "Apple Internal Keyboard / Trackpad"
)

CONNECTED=$("$LIST_KEYBOARDS" 2>&1)
KEYBOARD=""
for kb in "${PRIORITY[@]}"; do
  if echo "$CONNECTED" | grep -qF "$kb"; then
    KEYBOARD="$kb"
    break
  fi
done

if [ -z "$KEYBOARD" ]; then
  echo "ERROR: No known keyboard detected. Connected devices:" >&2
  echo "$CONNECTED" >&2
  exit 1
fi

echo "Detected keyboard: $KEYBOARD"

# Replace only the uncommented input line in the config.
sed "s|^  input (iokit-name \"[^\"]*\")|  input (iokit-name \"$KEYBOARD\")|" "$CONFIG" > "$TMPCONFIG"

# Kill any running kmonad instance (runs as root, so pkill needs sudo).
if sudo -n pkill -x kmonad 2>/dev/null; then
  echo "Stopped existing kmonad."
  sleep 0.5
fi

echo "Starting kmonad with: $TMPCONFIG"
# Run in background so callers (e.g. watch-keyboard.sh) are not blocked.
sudo -n kmonad "$TMPCONFIG" &
echo "kmonad PID: $!"
