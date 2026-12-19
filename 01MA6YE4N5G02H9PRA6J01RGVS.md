---
id: 01MA6YE4N5G02H9PRA6J01RGVS
title: "Push helper: null assertion after swallowed sync timeout throws and shows a fake notification"
status: backlog
ready: false
creator: Kinan
goal: A push whose sync timed out or has no devices is handled without TypeError.
context: |-
  [medium] lib/utils/notifications/push_helper.dart:182-189. oneShotSync().timeout(8s).catchError((_) => null) swallows the timeout, then 'client.onSync.value!' (:187) runs; onSync is a CachedStreamController whose value stays null until one sync finished in this process. Line 188 'clientName!': notification.clientName is null when the push has no 'devices' (_onUpMessage sets data['devices'] ??= [] on purpose, background_push.dart:447).
  Reached more often than the comment says: getEventByPushNotification also returns null for an already-read event (returnNullIfSeen, matrix client.dart:2109).
  Result: TypeError goes to the outer catch (not Timeout/IO/Matrix); on Android a 'Push Helper has crashed' report is written; if the push has a roomId a fake 'New message / open app to read' notification appears for an already-read message; error is rethrown out of the UP callback; stale notifications never cancelled.
  Repro: Android detached background mode on slow network (no sync finishes in 8s), read a message on another device so the server pushes again; or a UP distributor that strips 'devices'.
  Fix: if onSync.value is null skip/return; use client.clientName instead of notification.clientName!.
definition-of-done: No null assertion on onSync.value or clientName
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:20Z
updated-at: 2026-12-19T10:44:20Z
---

# Push helper: null assertion after swallowed sync timeout throws and shows a fake notification

## Definition of Done

- [ ] No null assertion on onSync.value or clientName
- [ ] Test or manual repro with timeout and missing devices

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

