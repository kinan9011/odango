---
id: 01MA6YFVJ96WEY7R4F0VPWHPQD
title: Creating a public space fails when the derived alias is taken or invalid
status: backlog
ready: false
creator: Kinan
goal: Public space creation sanitises the alias and recovers from M_ROOM_IN_USE.
context: |-
  [low] lib/pages/new_group/new_group.dart:121-123: alias = name.trim().toLowerCase().replaceAll(' ', '_'). A name already in use on the server (M_ROOM_IN_USE) or containing ':', tabs or other invalid alias characters fails the whole create with a generic error. Two public spaces called 'Test' on one server cannot both be created.
  Fix: sanitise the alias; on M_ROOM_IN_USE retry without an alias or with a suffix.
definition-of-done: Alias sanitised
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:17Z
updated-at: 2026-12-19T10:45:17Z
---

# Creating a public space fails when the derived alias is taken or invalid

## Definition of Done

- [ ] Alias sanitised
- [ ] M_ROOM_IN_USE handled

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

