---
id: 01MA6YFJ8BMX89KARSNHYJPH6H
title: Reporting a room from the public room dialog passes the alias where a room id is expected
status: backlog
ready: false
creator: Kinan
goal: Report resolves the alias to a room id first and fails clearly when it cannot.
context: |-
  [medium] lib/widgets/adaptive_dialogs/public_room_dialog.dart:129-136: client.reportRoom(RoomId(resolved?.roomId ?? roomLink), reason). roomLink is the alias whenever one exists (:146-147). _search throws noRoomsFound when the alias is not in the public directory (common for unlisted rooms), resolved is null, '#alias:server' goes to /rooms/{roomId}/report and the server rejects it.
  Repro: open a matrix.to/#/#unlisted:server link, tap Report, enter a reason: error.
  Fix: resolve with getRoomIdByAlias first; do not report when no room id is known.
definition-of-done: Alias resolved to room id before report
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:07Z
updated-at: 2026-12-19T10:45:07Z
---

# Reporting a room from the public room dialog passes the alias where a room id is expected

## Definition of Done

- [ ] Alias resolved to room id before report
- [ ] Clear error when unresolved

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

