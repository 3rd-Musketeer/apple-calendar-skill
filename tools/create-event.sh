#!/bin/bash
# Create a calendar event with optional reminders.
# Usage:
#   create-event.sh --title "Coffee" --start "2026-03-24 14:00" --end "2026-03-24 16:00" \
#     --calendar "工作" --location "五道口" --alarm 60 --alarm 15 --notes "备注"

title=""
start_str=""
end_str=""
calendar="个人"
location=""
notes=""
alarms=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --title) title="$2"; shift 2 ;;
        --start) start_str="$2"; shift 2 ;;
        --end) end_str="$2"; shift 2 ;;
        --calendar) calendar="$2"; shift 2 ;;
        --location) location="$2"; shift 2 ;;
        --notes) notes="$2"; shift 2 ;;
        --alarm) alarms+=("$2"); shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

if [[ -z "$title" || -z "$start_str" || -z "$end_str" ]]; then
    echo "Usage: create-event.sh --title TITLE --start 'YYYY-MM-DD HH:MM' --end 'YYYY-MM-DD HH:MM' [options]"
    echo "Options:"
    echo "  --calendar NAME    Calendar name (default: 个人)"
    echo "  --location TEXT    Location"
    echo "  --notes TEXT       Notes"
    echo "  --alarm MINUTES    Reminder before event (can repeat, e.g. --alarm 60 --alarm 15)"
    exit 1
fi

# Parse start datetime
start_date="${start_str%% *}"
start_time="${start_str#* }"
IFS='-' read -r sy sm sd <<< "$start_date"
IFS=':' read -r sH sM <<< "$start_time"

# Parse end datetime
end_date="${end_str%% *}"
end_time="${end_str#* }"
IFS='-' read -r ey em ed <<< "$end_date"
IFS=':' read -r eH eM <<< "$end_time"

# Build alarm lines
alarm_script=""
for a in "${alarms[@]}"; do
    alarm_script="${alarm_script}
        make new display alarm at end of display alarms of newEvent with properties {trigger interval:-${a}}"
done

# Build optional properties
props="summary:\"${title}\", start date:startDate, end date:endDate"
[[ -n "$location" ]] && props="${props}, location:\"${location}\""
[[ -n "$notes" ]] && props="${props}, description:\"${notes}\""

osascript <<EOF
tell application "Calendar"
    set startDate to current date
    set year of startDate to $sy
    set month of startDate to $((10#$sm))
    set day of startDate to $((10#$sd))
    set hours of startDate to $((10#$sH))
    set minutes of startDate to $((10#$sM))
    set seconds of startDate to 0

    set endDate to current date
    set year of endDate to $ey
    set month of endDate to $((10#$em))
    set day of endDate to $((10#$ed))
    set hours of endDate to $((10#$eH))
    set minutes of endDate to $((10#$eM))
    set seconds of endDate to 0

    tell calendar "${calendar}"
        set newEvent to make new event with properties {${props}}
        ${alarm_script}
        return "Created: " & summary of newEvent & " | " & (start date of newEvent as string) & " - " & (end date of newEvent as string) & " | uid: " & uid of newEvent
    end tell
end tell
EOF
