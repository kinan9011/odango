---
id: 01MA6YBMRYNCGKW0WB0X7MV9QG
title: Timeline loads after the chat page is gone and concurrent loads leak subscriptions
status: backlog
ready: false
creator: Kinan
goal: _getTimeline cancels stale or orphaned timelines and does nothing after dispose.
context: |-
  [low-medium] lib/pages/chat/chat.dart:883-917. No mounted check after await roomsLoading / accountDataLoading / room.getTimeline (:894-900). After dispose() (:1125-1126 cancels and nulls) the new Timeline is assigned and never cancelled; its sync subscriptions live as long as the client. requestKeys and markUnread(false) (:917-918) still run on a gone page.
  Second race: concurrent _getTimeline calls each cancel only the old timeline before awaiting (:893); the first assigned is overwritten without cancel. Callers: _tryLoadTimeline, setSendingClient (:1176), scrollToEventId reload (:1848), scrollDown (:1884). _startEditingEvent (:1946) calls setSendingClient on every edit even if the client is unchanged, reloading the timeline each time (upstream behaviour).
  Repro: open a chat during app start or slow DB load and leave at once; or tap a reply to an unloaded event while the initial load is running.
  Fix direction: after each await 'if (!mounted) { t.cancelSubscriptions(); return; }'; generation token so stale results are cancelled; skip setSendingClient when unchanged.
definition-of-done: No timeline survives dispose
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:58Z
updated-at: 2026-12-19T10:42:58Z
---

# Timeline loads after the chat page is gone and concurrent loads leak subscriptions

## Definition of Done

- [ ] No timeline survives dispose
- [ ] Concurrent loads cancel the losing timeline

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

