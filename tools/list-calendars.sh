#!/bin/bash
# List all available calendars in Apple Calendar.
# Usage: list-calendars.sh

open -a Calendar 2>/dev/null
osascript -e 'tell application "Calendar" to get name of every calendar'
