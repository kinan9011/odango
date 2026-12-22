---
id: 01MA6YEKWDZTJVXAMPRJWVDBTZ
title: Push for an unknown client_name opens a database client that is never disposed
status: backlog
ready: false
creator: Kinan
goal: A push for a stale client name is dropped without opening a database.
context: |-
  [low] lib/utils/notifications/push_helper.dart:153-160: a push whose client_name matches no live client calls ClientManager.createClient, which opens or creates a sqlcipher DB for that name; then 'Client is not logged in' is thrown and ignored; the client is never disposed. Repeats for every push from a leftover pusher (after DB reset or failed deletePusher).
  Fix: ignore the push when the name is not in the client list; dispose in finally.
definition-of-done: Unknown client name opens no DB
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:36Z
updated-at: 2026-12-19T10:44:36Z
---

# Push for an unknown client_name opens a database client that is never disposed

## Definition of Done

- [ ] Unknown client name opens no DB
- [ ] Client disposed on all paths

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

