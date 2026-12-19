---
id: 01MA6YAXTSW45TG15KWRPAZ2KR
title: "Multi-select delete redacts every event with the first selected event's account"
status: backlog
ready: false
creator: Kinan
goal: Each selected event is redacted with the client that owns it; failures are reported.
context: |-
  [medium] lib/pages/chat/chat.dart:1682-1687 uses selectedEvents.first.senderId, not event.senderId, to pick the client. Also 'if (client == null) return;' (:1686-1688) silently stops the loop and reports success.
  Repro: two bundle accounts A and B in a room where neither is moderator; select A's older message and B's message, Delete: B's event goes through client A, server 403.
  Verified by reading canRedactEvents (:1717) and the sort in onSelectMessage (:2039).
  Fix direction: look up the client per event by event.senderId; throw instead of returning on null.
definition-of-done: Per-event client lookup
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:35Z
updated-at: 2026-12-19T10:42:35Z
---

# Multi-select delete redacts every event with the first selected event's account

## Definition of Done

- [ ] Per-event client lookup
- [ ] Null client surfaces an error

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

