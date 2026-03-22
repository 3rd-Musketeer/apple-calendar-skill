#!/bin/bash
# Delete events by title (exact match).
# Usage:
#   delete-event.sh --title "会议标题" --calendar "工作"

title=""
calendar=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --title) title="$2"; shift 2 ;;
        --calendar) calendar="$2"; shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

if [[ -z "$title" || -z "$calendar" ]]; then
    echo "Usage: delete-event.sh --title TITLE --calendar CALENDAR"
    exit 1
fi

osascript <<EOF
tell application "Calendar"
    tell calendar "${calendar}"
        set targetEvents to (every event whose summary is "${title}")
        set cnt to count of targetEvents
        if cnt is 0 then
            return "No events found with title '${title}'."
        end if
        repeat with e in targetEvents
            delete e
        end repeat
        return "Deleted " & cnt & " event(s) with title '${title}'."
    end tell
end tell
EOF
