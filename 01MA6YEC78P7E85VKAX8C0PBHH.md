---
id: 01MA6YEC78P7E85VKAX8C0PBHH
title: Startup does not wait for the background notification-tap isolate; two writers on one database
status: backlog
ready: false
creator: Kinan
goal: Main isolate never syncs on the same database as a running notification-tap client.
context: |-
  [medium] lib/utils/notifications/notification_background_handler.dart:50-56, lib/main.dart:63 and :105-125. waitForPushIsolateDone only sleeps 300ms if the port exists; nobody listens for the 'DONE' message runBackgroundClientTask sends to its own port. The background client's init starts a sync (matrix client.dart:2385) while the main isolate opens the same SQLite DB and syncs too. Two taps in quick succession: registerPortWithName fails silently for the second, the first finally removes the mapping while the second task still runs; the ReceivePort is never closed.
  Repro: kill the app, reply from a notification, open the app within ~1s.
  Impact on E2EE (olm account pickle overwrite) reasoned, not proven.
  Fix: await 'DONE' with a timeout, or skip the sync in the background client.
definition-of-done: Main isolate waits for DONE (with timeout)
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:28Z
updated-at: 2026-12-19T10:44:28Z
---

# Startup does not wait for the background notification-tap isolate; two writers on one database

## Definition of Done

- [ ] Main isolate waits for DONE (with timeout)
- [ ] Second tap does not corrupt the port mapping; port closed

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

