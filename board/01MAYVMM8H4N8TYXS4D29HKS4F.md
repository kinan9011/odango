---
id: 01MAYVMM8H4N8TYXS4D29HKS4F
title: A notification reply that cannot be sent is lost without notice
status: backlog
ready: false
creator: Kinan
goal: A reply typed in a notification is either sent or the user learns that it was not
context: |-
  A reply typed into an Android notification disappears when the server cannot be reached for 15 seconds.
  The user sees no error and believes the reply was sent.
  Where: lib/utils/notifications/notification_background_handler.dart, notificationTap, case reply. room.sendTextEvent returns null when the send timed out (setting sendTimelineEventTimeout, default 15 s). The result is ignored.
  It only happens while the app is not running: the action then runs in a background isolate with its own client.
  Older than the upstream merge: from 9c260313c, 2025-10-09. The bug hunt of YWNN0E reproduced it with a test at the default setting.
definition-of-done: "When sendTextEvent returns null for a notification reply, the user sees that it was not sent and the typed text is not lost"
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MAYKPP11DDASP4R0AHYWNN0E
commits: []
created-at: 2026-12-28T17:37:14Z
updated-at: 2026-12-28T17:37:14.001Z
updated-by: Kinan
---

# A notification reply that cannot be sent is lost without notice

## Definition of Done

- [ ] When sendTextEvent returns null for a notification reply, the user sees that it was not sent and the typed text is not lost
- [ ] A test covers a reply whose send times out

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

