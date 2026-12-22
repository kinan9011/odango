---
id: 01MA6YENT1H3YCJ0DXB7F898XC
title: setupPush returns early on the first not-logged-in client and skips later accounts and launch-tap routing
status: backlog
ready: false
creator: Kinan
goal: Every logged-in account gets push setup and openRoomFromNotification always runs.
context: |-
  [low] lib/utils/notifications/background_push.dart:282-291: 'return' (not 'continue') on the first client that is not loggedIn or on upAction, skipping pusher setup of remaining accounts and openRoomFromNotification().
  Sibling: when clientName is null notificationId is roomId.hashCode, while the MessagingStyle lookup and cancel-on-read use '${client.clientName}_$roomId' (push_helper.dart:261 and :533, cancel_notifications_on_sync.dart:73), so messages do not stack and are never cleared.
  Fix: continue instead of return; consistent notification id.
definition-of-done: Loop continues over remaining accounts
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:38Z
updated-at: 2026-12-19T10:44:38Z
---

# setupPush returns early on the first not-logged-in client and skips later accounts and launch-tap routing

## Definition of Done

- [ ] Loop continues over remaining accounts
- [ ] Notification id consistent between show and cancel

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

