#!/bin/bash

# Paths to both lock scripts
LOCK_SCRIPT_PATH="$HOME/scripts/unimatrix_lock.sh"
BINARY_LOCK_SCRIPT_PATH="$HOME/scripts/unimatrix_lock_binary.sh"

# Get the PIDs of terminals running either lock script
PIDS=$(pgrep -f "$LOCK_SCRIPT_PATH")
BINARY_PIDS=$(pgrep -f "$BINARY_LOCK_SCRIPT_PATH")

# Combine both PID lists
ALL_PIDS=$(echo -e "$PIDS\n$BINARY_PIDS" | sort -u | grep -v '^$')

# Kill if any are found
if [ -n "$ALL_PIDS" ]; then
  echo "Killing terminals running matrixlock..."
  echo "$ALL_PIDS" | xargs kill -9
else
  echo "No matrixlock terminals found."
fi

