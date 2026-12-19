---
id: 01MA6YBJRWR0XZGCQ5C03KZ4KA
title: Report and Delete on an undecryptable message do nothing or throw
status: backlog
ready: false
creator: Kinan
goal: Report and Delete work on undecryptable messages from the long-press menu.
context: |-
  [medium] Menu offers actions the runner cannot perform. lib/pages/chat/events/message.dart:114 enables the menu for undecryptable events (only !redacted checked); canReport: sent and canRedact have no readability check. runMessageAction (lib/pages/chat/message_action_runner.dart:34-35, :79-86) calls c.selectOnly(event), which refuses undecryptable events (chat.dart:1914-1917). Then reportEventAction hits selectedEvents.single on an empty list (uncaught StateError) and redactEventsAction sees an empty selection, null reason, returns false (chat.dart:1602, :1655).
  Repro: long-press an undecryptable message (typical spam form), pick Report or Delete: nothing happens.
  Sibling: lib/pages/image_viewer/image_viewer.dart:138 uses the same canRedact.
  Fix direction: pass the event explicitly to report/redact, or let selectOnly accept it for these actions.
definition-of-done: Report and Delete work on an undecryptable event
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:56Z
updated-at: 2026-12-19T10:42:56Z
---

# Report and Delete on an undecryptable message do nothing or throw

## Definition of Done

- [ ] Report and Delete work on an undecryptable event
- [ ] No uncaught StateError
- [ ] Test for undecryptable event menu actions

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

