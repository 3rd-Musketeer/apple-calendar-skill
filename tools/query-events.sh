#!/bin/bash
# Query events in a date range across all calendars.
# Usage:
#   query-events.sh 2026-03-24                    # single day
#   query-events.sh 2026-03-24 2026-03-26         # date range
#   query-events.sh 2026-03-24 --calendar "工作"   # specific calendar

start_date=""
end_date=""
calendar=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --calendar) calendar="$2"; shift 2 ;;
        *) if [[ -z "$start_date" ]]; then start_date="$1"; elif [[ -z "$end_date" ]]; then end_date="$1"; fi; shift ;;
    esac
done

if [[ -z "$start_date" ]]; then
    echo "Usage: query-events.sh START_DATE [END_DATE] [--calendar NAME]"
    exit 1
fi

# Default end_date to same day 23:59
if [[ -z "$end_date" ]]; then
    end_date="$start_date"
fi

IFS='-' read -r sy sm sd <<< "$start_date"
IFS='-' read -r ey em ed <<< "$end_date"

if [[ -n "$calendar" ]]; then
    cal_filter="tell calendar \"$calendar\""
    cal_end="end tell"
    evt_source="every event of calendar \"$calendar\""
else
    evt_source=""
fi

osascript <<EOF
tell application "Calendar"
    set startDate to current date
    set year of startDate to $sy
    set month of startDate to $((10#$sm))
    set day of startDate to $((10#$sd))
    set hours of startDate to 0
    set minutes of startDate to 0
    set seconds of startDate to 0

    set endDate to current date
    set year of endDate to $ey
    set month of endDate to $((10#$em))
    set day of endDate to $((10#$ed))
    set hours of endDate to 23
    set minutes of endDate to 59
    set seconds of endDate to 0

    set output to ""
    repeat with cal in calendars
        set calName to name of cal
        ${calendar:+if calName is \"$calendar\" then}
        set evts to (every event of cal whose start date ≥ startDate and start date ≤ endDate)
        repeat with e in evts
            set output to output & calName & " | " & (summary of e) & " | " & (start date of e as string) & " - " & (end date of e as string) & "\n"
        end repeat
        ${calendar:+end if}
    end repeat
    if output is "" then
        return "No events found."
    end if
    return output
end tell
EOF
