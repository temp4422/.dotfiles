#!/bin/bash

# Ensure destination directory exists
mkdir -p "$HOME/Pictures"

# Define the file path for saving the screenshot
FILENAME="$HOME/Pictures/screenshot_$(date +%Y-%m-%d_%H-%M-%S).jpg"

# Take a screenshot interactively (-i) and save it to a file
screencapture -t jpg -i "$FILENAME"

# Exit cleanly if the user canceled the screenshot
[ -s "$FILENAME" ] || exit 0

# Use AppleScript to copy the image to the clipboard
osascript -e 'on run argv' \
  -e 'set the clipboard to (read (POSIX file (item 1 of argv)) as JPEG picture)' \
  -e 'end run' -- "$FILENAME"