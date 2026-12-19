---
id: 01MA6YEQRGFFV5KND8KQFTVFG1
title: "Notification settings page: capitalize() on empty rule id, unbounded wait for push rules, stale toggles"
status: backlog
ready: false
creator: Kinan
goal: Notification settings render and update reliably for odd server rules.
context: |-
  [low] Three small faults.
  - lib/utils/matrix_sdk_extensions/push_rule_extensions.dart:122-125 capitalize() on an empty string throws RangeError for a server rule id ending in '.', breaking the settings build.
  - lib/pages/settings_notifications/settings_notifications.dart:117-129 and :208-218: wait for the m.push_rules sync has no timeout, toggles can stay disabled.
  - lib/pages/settings_notifications/settings_notifications_view.dart:42: pushRules captured outside the StreamBuilder, remote rule changes show stale toggle values.
definition-of-done: All three fixed
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:40Z
updated-at: 2026-12-19T10:44:40Z
---

# Notification settings page: capitalize() on empty rule id, unbounded wait for push rules, stale toggles

## Definition of Done

- [ ] All three fixed

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

