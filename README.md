# Apple Calendar Skill

A Claude Code skill that manages Apple Calendar events via AppleScript shell tools. Designed for AI agents to reliably create, query, and manage calendar events from natural language — such as chat screenshots or text messages.

## Requirements

- macOS (uses native `osascript` and `date -j`)
- Apple Calendar.app
- Bash

No other dependencies.

## Quick Start

```bash
# List available calendars
./tools/list-calendars.sh

# Print a 2-week calendar grid (date ↔ weekday mapping)
./tools/cal.sh

# Query events on a specific day
./tools/query-events.sh 2026-03-24

# Create an event with reminders
./tools/create-event.sh \
  --title "Coffee with Alice" \
  --start "2026-03-24 14:00" \
  --end "2026-03-24 16:00" \
  --calendar "Work" \
  --location "Starbucks" \
  --alarm 60

# Search events by keyword
./tools/search-events.sh "Alice"

# Delete an event
./tools/delete-event.sh --title "Coffee with Alice" --calendar "Work"
```

## Tools

| Tool | Description |
|------|-------------|
| `cal.sh [weeks]` | Print calendar grid with date-weekday mapping and day offsets from today. Default 2 weeks. |
| `list-calendars.sh` | List all calendars available in Apple Calendar. |
| `query-events.sh DATE [END_DATE] [--calendar NAME]` | Query events in a date range. Single date queries that whole day. |
| `create-event.sh` | Create an event with optional location, notes, and multiple reminders. |
| `search-events.sh KEYWORD [--calendar NAME]` | Search events by keyword across all or a specific calendar. |
| `delete-event.sh --title TITLE --calendar NAME` | Delete events by exact title match. |

### `create-event.sh` Options

| Option | Required | Description |
|--------|----------|-------------|
| `--title TEXT` | Yes | Event title |
| `--start "YYYY-MM-DD HH:MM"` | Yes | Start datetime |
| `--end "YYYY-MM-DD HH:MM"` | Yes | End datetime |
| `--calendar NAME` | No | Calendar name (default: 个人) |
| `--location TEXT` | No | Location |
| `--notes TEXT` | No | Notes/description |
| `--alarm MINUTES` | No | Reminder N minutes before event. Repeatable for multiple reminders. |

## For AI Agents

This repo is a [Claude Code skill](https://docs.anthropic.com/en/docs/claude-code). The `SKILL.md` file contains the full agent workflow:

1. **Date resolution** — Use `cal.sh` to map relative dates ("Thursday") to absolute dates. Never calculate mentally.
2. **Information extraction** — Parse event details from conversation context.
3. **Conflict check** — Query existing events before creating.
4. **User confirmation** — Always confirm before creating.
5. **Create with reminders** — Reminder strategy is stackable:
   - All events: 30 min before
   - Going out: + 1-2 hours before
   - Important: + 1 day before

See `SKILL.md` for the complete SOP and `applescript-ref.md` for the underlying AppleScript reference.

## Project Structure

```
apple-calendar-skill/
├── README.md              # This file
├── SKILL.md               # Agent skill definition (SOP + reminder strategy)
├── applescript-ref.md      # AppleScript code reference
└── tools/
    ├── cal.sh              # Calendar grid printer
    ├── list-calendars.sh   # List calendars
    ├── query-events.sh     # Query events by date range
    ├── create-event.sh     # Create event with reminders
    ├── search-events.sh    # Search events by keyword
    └── delete-event.sh     # Delete events by title
```

## Limitations

- macOS only (AppleScript + BSD `date`)
- Alarms cannot be modified after creation via AppleScript — set them correctly at creation time
- `delete-event.sh` matches by exact title; use `search-events.sh` first to verify
