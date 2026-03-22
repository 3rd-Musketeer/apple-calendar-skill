#!/bin/bash
# Search events by keyword across calendars.
# Usage:
#   search-events.sh "张三"
#   search-events.sh "张三" --calendar "工作"

keyword=""
calendar=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --calendar) calendar="$2"; shift 2 ;;
        *) keyword="$1"; shift ;;
    esac
done

if [[ -z "$keyword" ]]; then
    echo "Usage: search-events.sh KEYWORD [--calendar NAME]"
    exit 1
fi

osascript <<EOF
tell application "Calendar"
    set output to ""
    repeat with cal in calendars
        set calName to name of cal
        ${calendar:+if calName is \"$calendar\" then}
        set evts to (every event of cal whose summary contains "${keyword}")
        repeat with e in evts
            set output to output & calName & " | " & (summary of e) & " | " & (start date of e as string) & " - " & (end date of e as string) & "\n"
        end repeat
        ${calendar:+end if}
    end repeat
    if output is "" then
        return "No events found matching '${keyword}'."
    end if
    return output
end tell
EOF
