#!/bin/bash

# Lock screen function
lock_screen() {
  loginctl lock-session
  kill "$UNIMATRIX_PID" 2>/dev/null
  stty sane
  exit
}

# Fullscreen current terminal window
fullscreen_terminal() {
  sleep 1  # Give time for the terminal to be recognized
  WIN_ID=$(xdotool getactivewindow)
  xdotool windowfocus "$WIN_ID"
  xdotool key --window "$WIN_ID" F11
}

# Trap Ctrl+C, terminal close, and termination signals
trap 'lock_screen' SIGINT SIGHUP SIGTERM

# Fullscreen this terminal
fullscreen_terminal

# Sleep delay to allow launching on second monitor
echo "10 seconds to move windows to desired monitor before activation..."
sleep 10  # Give user time to prepare

# Set terminal to raw mode to capture all keys
stty -echo -icanon time 0 min 0
unimatrix -as90 -u'01' &
UNIMATRIX_PID=$!

# Monitor window focus and lock when focus changes
MONITORED_WIN_ID=$(xdotool getwindowfocus)

monitor_focus() {
  while true; do
    CURRENT_WIN_ID=$(xdotool getwindowfocus)
    if [ "$CURRENT_WIN_ID" != "$MONITORED_WIN_ID" ]; then
      lock_screen
    fi
    sleep 0.5  # Delay between checks to reduce CPU usage
  done
}

monitor_focus &

# Start window monitoring in background
monitor_window() {
  while true; do
    # Check if window is minimized or not fullscreen
    STATE=$(xprop -id "$WIN_ID" _NET_WM_STATE 2>/dev/null)
    if echo "$STATE" | grep -q '_NET_WM_STATE_HIDDEN'; then
      lock_screen
    fi
    if ! xprop -id "$WIN_ID" | grep -q "_NET_WM_STATE_FULLSCREEN"; then
      lock_screen
    fi
    sleep 1
  done
}
monitor_window &

# Wait for any keypress
while true; do
  if read -rsn1; then
    lock_screen
  fi
done

