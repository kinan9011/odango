---
id: 01MA6YAQXN980SHTYN4FTBHEEJ
title: Incoming call dialog can pop twice and close the screen behind it
status: backlog
ready: false
creator: Kinan
goal: The dialog closes exactly once.
context: |-
  [low] lib/widgets/incoming_call_dialog.dart:34-54: user taps decline/accept (context.pop), then a sync or the timeout fires within the ~200ms exit animation while mounted is still true; a second Navigator.of(context).pop() closes the page underneath.
  Class: double pop on a route that is animating out.
  Fix direction: _closed flag or ModalRoute.of(context)?.isCurrent.
definition-of-done: Second pop is a no-op
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:29Z
updated-at: 2026-12-19T10:42:29Z
---

# Incoming call dialog can pop twice and close the screen behind it

## Definition of Done

- [ ] Second pop is a no-op
- [ ] Test taps decline then fires timeout, underlying route stays

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

