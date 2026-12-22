---
id: 01MA6YFSPX7A6WEC4R2VEHNZTA
title: "Invite search accepts #alias or !room ids as a user and replaces real results"
status: backlog
ready: false
creator: Kinan
goal: "Only @user ids create a fake profile entry, and real results stay."
context: |-
  [low] lib/pages/invitation_selection/invitation_selection.dart:136-141: text.isValidMatrixIdStrict() without a sigil == '@' check (new_private_chat.dart:66 has one). Typing '#alias:server' or '!room:server' replaces all results with a fake profile; inviting calls room.invite(UserId('#...')) which the server rejects. The same branch also replaces the real search results instead of appending.
  Fix: add the sigil check and append the profile.
definition-of-done: Sigil checked
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:15Z
updated-at: 2026-12-19T10:45:15Z
---

# Invite search accepts #alias or !room ids as a user and replaces real results

## Definition of Done

- [ ] Sigil checked
- [ ] Results appended

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

