---
id: 01MA6YBTVQ0CV7Z90PJYSTPGFX
title: Scheduled messages reload can delete the record of a message just rescheduled
status: backlog
ready: false
creator: Kinan
goal: load() removes a local entry only if it still matches the snapshot it compared.
context: |-
  [low] lib/utils/scheduling/scheduled_messages.dart:309-315: load() takes the 'local' snapshot before await _api.list(), then calls _store.remove(entry.id) without checking the stored entry still has the same delayId. A refresh in flight (timer or revision listener, scheduled_messages_page.dart:94,:140) plus a reschedule (cancel old delay, store new under same id) removes the NEW local record when the list response lacks the old delay id. The server still sends the message but it appears as 'from another device'; in encrypted rooms it has no preview and cannot be rescheduled.
  Class: read-modify-write across an await.
  Fix: conditional remove via _store.update matching delayId and mode.
definition-of-done: Conditional remove by delayId and mode
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:05Z
updated-at: 2026-12-19T10:43:05Z
---

# Scheduled messages reload can delete the record of a message just rescheduled

## Definition of Done

- [ ] Conditional remove by delayId and mode
- [ ] Test: reschedule during in-flight load keeps the record

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

