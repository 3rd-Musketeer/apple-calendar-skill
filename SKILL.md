---
name: apple-calendar
description: Use when the user wants to add, query, modify, or delete events in Apple Calendar, especially when parsing schedule information from chat screenshots or text messages.
---

# Apple Calendar via AppleScript

通过 shell 工具与 macOS Calendar.app 交互，从聊天记录/截图中提取日程并创建事件。

## When to Use

- 用户发送聊天截图或文字，要求添加日程
- 用户要求查询、修改、删除日历事件
- 用户要求检查时间冲突

## Tools

所有工具在 `tools/` 目录下，纯 bash + osascript，零依赖。

| 工具 | 用途 | 示例 |
|------|------|------|
| `cal.sh [weeks]` | 打印日历网格，查表确认日期 | `cal.sh` / `cal.sh 4` |
| `list-calendars.sh` | 列出所有可用日历 | `list-calendars.sh` |
| `query-events.sh DATE [END] [--calendar NAME]` | 查询时间段内事件 | `query-events.sh 2026-03-24` |
| `create-event.sh --title T --start "YYYY-MM-DD HH:MM" --end "..." [opts]` | 创建事件+提醒 | 见下方 |
| `search-events.sh KEYWORD [--calendar NAME]` | 按关键词搜索事件 | `search-events.sh "张三"` |
| `delete-event.sh --title T --calendar NAME` | 按标题删除事件 | `delete-event.sh --title "测试" --calendar "个人"` |

`create-event.sh` 完整参数：

```bash
create-event.sh \
  --title "和张三咖啡（ABC Capital）" \
  --start "2026-03-24 14:00" \
  --end "2026-03-24 16:00" \
  --calendar "工作" \
  --location "五道口六月花园咖啡" \
  --notes "备注内容" \
  --alarm 60 --alarm 15
```

## Workflow

```dot
digraph calendar_flow {
    "收到日程信息" -> "Step 1: 日期解析";
    "Step 1: 日期解析" -> "Step 2: 提取事件信息";
    "Step 2: 提取事件信息" -> "Step 3: 查冲突";
    "Step 3: 查冲突" -> "有冲突?" [label=""];
    "有冲突?" -> "告知用户" [label="yes"];
    "有冲突?" -> "Step 4: 确认" [label="no"];
    "告知用户" -> "Step 4: 确认";
    "Step 4: 确认" -> "Step 5: 创建事件";
}
```

### Step 1 — 日期解析

运行 `cal.sh` 打印日历网格，直接查表确认日期，**禁止心算**。

### Step 2 — 提取事件信息

从对话内容中提取：

| 字段 | 必须 | 说明 |
|------|------|------|
| 标题 | 是 | 含对方姓名和机构 |
| 开始时间 | 是 | 从 Step 1 查表确认绝对日期 |
| 结束时间 | 是 | 对话未提及时默认 1-2 小时 |
| 地点 | 否 | 线下会面时提取具体地址 |
| 日历 | 是 | 用 `list-calendars.sh` 确认可用日历 |
| 备注 | 否 | 对话中的补充信息（如"对方线上接入"） |
| 事件类型 | 是 | 判断：要出门 / 特别重要 / 其他 |

**不确定的字段必须向用户确认，不要猜。**

### Step 3 — 查冲突

```bash
query-events.sh 2026-03-24
```

### Step 4 — 向用户确认

展示将要创建的事件全部信息，等用户确认后再执行。

### Step 5 — 创建事件 + 设提醒

提醒策略（可叠加，不互斥）：

| 判断条件 | --alarm 参数 | 说明 |
|----------|-------------|------|
| 基础提醒 | `--alarm 30` | 所有事件默认都有 |
| 要出门的 | 追加 `--alarm 60` 或 `--alarm 120` | 根据距离远近判断 |
| 特别重要的 | 追加 `--alarm 1440` | 提前 1 天提醒 |

示例：重要的线下会面 → `--alarm 1440 --alarm 60`（提前1天 + 提前1小时）

## Known Pitfalls

| 坑 | 已如何解决 |
|----|-----------|
| AppleScript 日期不能用字符串构造 | 工具内部处理，传 "YYYY-MM-DD HH:MM" 即可 |
| Alarm 创建后无法删除 | `create-event.sh` 一次性设好提醒 |
| Calendar app 未运行时报错 | `list-calendars.sh` 会自动启动 Calendar |
| "周四" vs "下周四" 歧义 | 必须用 `cal.sh` 查表，禁止心算 |
