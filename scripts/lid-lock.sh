#!/usr/bin/env bash
# Lock the GNOME session every time the lid closes.
#
# GNOME only locks as a side effect of suspending, so nothing locks the session
# when the lid-toggle fish function keeps the laptop running with the lid closed.
# lid-toggle runs this script for as long as it holds the lid inhibitor.
# Locking does not suspend: network and background processes keep running.

set -u

gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower |
  while read -r line; do
    if [[ "$line" == *"'LidIsClosed': <true>"* ]]; then
      echo "Lid closed, locking the session"
      busctl --user call org.gnome.ScreenSaver /org/gnome/ScreenSaver org.gnome.ScreenSaver Lock ||
        echo "error: could not lock the session" >&2
    fi
  done

# The monitor never returns on its own. Exiting releases the inhibitor, so the
# laptop goes back to suspending (and locking) rather than staying open unlocked.
exit 1
