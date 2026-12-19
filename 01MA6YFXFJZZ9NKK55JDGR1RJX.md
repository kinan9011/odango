---
id: 01MA6YFXFJZZ9NKK55JDGR1RJX
title: Legacy database migration overwrites the current DB on every start if the old file cannot be deleted
status: backlog
ready: false
creator: Kinan
goal: Migration is idempotent.
context: |-
  [low] lib/utils/matrix_sdk_extensions/flutter_matrix_dart_sdk_database/builder.dart:326-333 _migrateLegacyLocation copies the old file over the new path, then deletes the old one, and drops -wal/-shm files. If the delete fails after the copy succeeded, every start overwrites the current DB with the stale legacy file. Only where old and new paths differ (Android/iOS).
  Fix: skip when the target exists; move the side files too.
definition-of-done: Migration skipped when target exists
tags:
  - bughunt
  - settings
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:18Z
updated-at: 2026-12-19T10:45:18Z
---

# Legacy database migration overwrites the current DB on every start if the old file cannot be deleted

## Definition of Done

- [ ] Migration skipped when target exists

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

