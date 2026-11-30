#!/bin/bash
# Watch for keyboard changes and auto-restart kmonad when a different
# keyboard is connected or disconnected.

START_SCRIPT="/Users/sigurdurhaukur/.config/start-kmonad.sh"
LIST_KEYBOARDS="/Users/sigurdurhaukur/.config/list-keyboards"
POLL_INTERVAL=3

echo "Watching for keyboard changes (poll every ${POLL_INTERVAL}s)..."

last_keyboard=""

while true; do
  # Sort so order doesn't matter; pipe-join for a single comparable string.
  current_keyboard=$("$LIST_KEYBOARDS" 2>&1 | grep -v "Karabiner" | sort | tr '\n' '|')

  if [ "$current_keyboard" != "$last_keyboard" ]; then
    if [ -n "$last_keyboard" ]; then
      echo "Keyboard changed — restarting kmonad."
      echo "  was: $last_keyboard"
      echo "  now: $current_keyboard"
    else
      echo "Initial keyboard set: $current_keyboard"
    fi
    last_keyboard="$current_keyboard"

    # start-kmonad.sh kills any existing kmonad, picks the right keyboard,
    # writes /tmp/kmonad-active.kbd, and launches kmonad in the background.
    "$START_SCRIPT"
  fi

  sleep "$POLL_INTERVAL"
done
