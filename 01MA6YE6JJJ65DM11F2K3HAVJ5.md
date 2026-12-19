---
id: 01MA6YE6JJJ65DM11F2K3HAVJ5
title: Push lock timeout releases the lock while work keeps running; call ring loop trips it
status: backlog
ready: false
creator: Kinan
goal: "The 30s push budget cancels or isolates work; a ringing call does not post a 'New message' placeholder."
context: |-
  [medium] lib/utils/notifications/push_helper.dart:56-63 and :126. _pushLock.synchronized(() => _tryPushHelper(...).timeout(30s)) releases the lock on timeout but _tryPushHelper keeps running: next push runs concurrently (read-modify-write of the active MessagingStyle notification, :281-285 and :405, loses messages); finally stops the background_push foreground service while work still runs; catch shows the 'open app to read' placeholder replacing the room's MessagingStyle notification.
  Example: _showIncomingCall (:566-586) loops oneShotSync until the RTC lifetime ends (default 30s, measured after event loading), so an unanswered ring almost always trips the timeout and a 'New message' placeholder is posted over the incoming call.
  Also: lifetime is taken uncapped from the sender's event (:555; sibling lib/widgets/incoming_call_dialog.dart:49). SDK offers cappedLifetime (max 2 min). A room member can keep CallKit ringing and the sync loop running arbitrarily long; a huge value can make DateTime.now().add throw.
  Class: timeout around a critical section does not cancel the work inside.
  Fix: run the ring loop outside the lock or with its own budget; use cappedLifetime.
definition-of-done: Timeout does not leave work running unlocked
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:22Z
updated-at: 2026-12-19T10:44:22Z
---

# Push lock timeout releases the lock while work keeps running; call ring loop trips it

## Definition of Done

- [ ] Timeout does not leave work running unlocked
- [ ] cappedLifetime used at both sites

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

