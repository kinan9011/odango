---
id: 01MA6YFGDEHFYD051FCKCJF4MS
title: New group/space and notes room creation leave orphan rooms when a later step fails
status: backlog
ready: false
creator: Kinan
goal: "A failure after room creation is rolled back or retried per step, never leaving duplicate orphans."
context: |-
  [medium] lib/pages/new_group/new_group.dart:82-110 (_createGroup), :115-136 (_createSpace), then _addToSpace :139-151: createGroupChat succeeds, then setSpaceChild throws (no power level in the space, network error, or the space_id space not found - that check only runs AFTER creation). Error shown, loading reset; each retry creates another orphan room the user is already in. No cleanup/leave anywhere.
  Siblings: lib/pages/space_overview/space_overview.dart:259-281 addAnnouncementsRoom (restricted 'Announcements' room left outside the space); lib/utils/matrix_sdk_extensions/notes_room_extension.dart:27-40 (createGroupChat, then addTag twice, then addToDirectChat; if the tag fails the room is tagged only in memory, after restart it is a plain empty group and next 'save to notes' creates another).
  Fix: check the space exists and canChangeStateEvent(SpaceChild) before creating; on later failure leave/forget the new room or keep its id and retry only the failed step.
definition-of-done: Pre-checks before creation
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:05Z
updated-at: 2026-12-19T10:45:05Z
---

# New group/space and notes room creation leave orphan rooms when a later step fails

## Definition of Done

- [ ] Pre-checks before creation
- [ ] Later-step failure does not leave an orphan or duplicate on retry
- [ ] Same for addAnnouncementsRoom and notes room

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

