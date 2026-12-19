---
id: 01MA6YFQXFY447JFRM86PB34MW
title: Logout of one of several accounts leaves its notifications; session backup key depends on the app name setting
status: backlog
ready: false
creator: Kinan
goal: "Logout removes that account's notifications and its session backup, whatever the app name setting."
context: |-
  [low, privacy] Two faults.
  1. lib/utils/logout_cleanup.dart:79-94 and lib/widgets/matrix.dart:512-520: cancelNotifications runs only when lastAccount. Logging out one of several accounts leaves its notifications with message previews in the shade although the doc says they are cleaned.
  2. lib/utils/init_with_restore.dart:63-69 and :79: the session-backup key is built from AppSettings.applicationName.value, which MDM, config.json and the advanced config viewer can change. After a rename logout deletes the wrong key; the old backup (access token and pickled olm account) stays. The full reset (account_secret_purge.dart, contains('_session_backup_')) does catch it.
  Fix: cancel that account's notifications by id/tag; constant prefix for the backup key.
definition-of-done: Per-account notification cancel on logout
tags:
  - bughunt
  - settings
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:13Z
updated-at: 2026-12-19T10:45:13Z
---

# Logout of one of several accounts leaves its notifications; session backup key depends on the app name setting

## Definition of Done

- [ ] Per-account notification cancel on logout
- [ ] Backup key independent of application name

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

