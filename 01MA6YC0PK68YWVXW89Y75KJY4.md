---
id: 01MA6YC0PK68YWVXW89Y75KJY4
title: Scheduling succeeds but composer and draft remain if the chat closes during the await
status: backlog
ready: false
creator: Kinan
goal: After a successful schedule the draft is always removed.
context: |-
  [low] lib/pages/chat/scheduling/send_options_flow.dart:138-142 and :113-116: after scheduledMessages.schedule(...) succeeds, 'if (!mounted) return' skips finishOptionsSend(); the draft stored by _scheduleDraft (chat.dart:557-566) stays. Reopening the chat shows the text again, inviting a duplicate send.
  Fix: remove the draft through DraftStore.of(client) regardless of mounted.
definition-of-done: Draft removed after successful schedule even when unmounted
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:11Z
updated-at: 2026-12-19T10:43:11Z
---

# Scheduling succeeds but composer and draft remain if the chat closes during the await

## Definition of Done

- [ ] Draft removed after successful schedule even when unmounted

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

