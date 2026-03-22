# AppleScript Calendar 原子操作速查

经过验证的代码片段，可直接使用。

## 列出所有日历

```applescript
tell application "Calendar" to get name of every calendar
```

## 查询事件

查询指定时间段内所有日历的事件：

```applescript
tell application "Calendar"
    set startDate to current date
    set year of startDate to 2026
    set month of startDate to 3
    set day of startDate to 24
    set hours of startDate to 14
    set minutes of startDate to 0
    set seconds of startDate to 0

    set endDate to current date
    set year of endDate to 2026
    set month of endDate to 3
    set day of endDate to 24
    set hours of endDate to 23
    set minutes of endDate to 59
    set seconds of endDate to 0

    set allEvents to {}
    repeat with cal in calendars
        set evts to (every event of cal whose start date ≥ startDate and start date ≤ endDate)
        repeat with e in evts
            set end of allEvents to (summary of e) & " | " & (start date of e as string) & " - " & (end date of e as string)
        end repeat
    end repeat
    return allEvents
end tell
```

## 创建事件（含提醒）

创建事件时一并设置提醒，`trigger interval` 单位为分钟，负数表示事件前：

```applescript
tell application "Calendar"
    set startDate to current date
    set year of startDate to 2026
    set month of startDate to 3
    set day of startDate to 24
    set hours of startDate to 14
    set minutes of startDate to 0
    set seconds of startDate to 0

    set endDate to current date
    set year of endDate to 2026
    set month of endDate to 3
    set day of endDate to 24
    set hours of endDate to 16
    set minutes of endDate to 0
    set seconds of endDate to 0

    tell calendar "工作"
        set newEvent to make new event with properties {summary:"会议标题", start date:startDate, end date:endDate, location:"地点"}
        -- 提前 60 分钟提醒
        make new display alarm at end of display alarms of newEvent with properties {trigger interval:-60}
        -- 可叠加多个提醒
        make new display alarm at end of display alarms of newEvent with properties {trigger interval:-1440}
        return uid of newEvent
    end tell
end tell
```

常用 trigger interval 值：

| 提前时间 | trigger interval |
|----------|-----------------|
| 5 分钟 | -5 |
| 15 分钟 | -15 |
| 30 分钟 | -30 |
| 1 小时 | -60 |
| 2 小时 | -120 |
| 1 天 | -1440 |

## 搜索事件（按关键词）

```applescript
tell application "Calendar"
    tell calendar "工作"
        set results to (every event whose summary contains "关键词")
        repeat with e in results
            log (summary of e) & " | " & (start date of e as string)
        end repeat
    end tell
end tell
```

## 删除事件

```applescript
tell application "Calendar"
    tell calendar "工作"
        set targetEvents to (every event whose summary is "会议标题")
        repeat with e in targetEvents
            delete e
        end repeat
    end tell
end tell
```

## 修改事件

```applescript
tell application "Calendar"
    tell calendar "工作"
        set targetEvents to (every event whose summary is "会议标题")
        repeat with e in targetEvents
            set start date of e to newStartDate
            set end date of e to newEndDate
            set location of e to "新地点"
        end repeat
    end tell
end tell
```

## 日期构造模板

AppleScript 不支持字符串直接构造日期，必须用 `current date` 逐字段设置：

```applescript
set d to current date
set year of d to 2026
set month of d to 3
set day of d to 24
set hours of d to 14
set minutes of d to 0
set seconds of d to 0
```
