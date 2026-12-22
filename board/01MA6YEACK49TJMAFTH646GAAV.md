---
id: 01MA6YEACK49TJMAFTH646GAAV
title: "Notification actions (reply, mark read, mute) and previews bypass the app lock"
status: backlog
ready: false
creator: Kinan
goal: "With an app PIN set, notification actions and previews do not expose or act on chat content."
context: |-
  [medium, permissions] lib/utils/notifications/notification_background_handler.dart:201-226, push_helper.dart:343-373, show_local_notification.dart:76-92. Reply, mark as read and mute run with no app-lock check from any isolate (iOS foreground:true opens the app behind the PIN but the action already ran). Decrypted E2EE plaintext, sender and room name are always shown; only Android visibility:private applies, and only on the system lock screen. grep finds no lock state anywhere in lib/utils/notifications.
  Repro: set an app PIN, reply to a message from the notification shade while the app is locked.
  Fix direction: drop actions and redact body while a PIN is set, or check the lock in the tap handler. May need a product decision.
definition-of-done: Behaviour with PIN set is decided and implemented for actions and previews
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:26Z
updated-at: 2026-12-19T10:44:26Z
---

# Notification actions (reply, mark read, mute) and previews bypass the app lock

## Definition of Done

- [ ] Behaviour with PIN set is decided and implemented for actions and previews

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

