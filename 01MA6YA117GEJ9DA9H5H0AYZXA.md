---
id: 01MA6YA117GEJ9DA9H5H0AYZXA
title: "CallPage resolves the room on the active account, not the account in the call"
status: backlog
ready: false
creator: Kinan
goal: "The call UI always uses the account that owns the call, even after switching or logging out accounts."
context: |-
  [medium] lib/pages/call/call_page.dart:36 Matrix.of(context).client.getRoomById(RoomId(roomId))! uses the ACTIVE client; activeCallRoomId stores only the room id.
  Repro: in a call on account A, switch to account B, then trigger a CallPage rebuild (fullscreen/position toggle via CallOverlay callPosition builder): null-check error in overlay; if B is in the same room the UI shows B's room while the VM drives A's.
  Sibling: logging out the call's account - _removeClient (lib/widgets/matrix.dart:262) does not clear activeCallRoomId, call keeps running on a disposed client.
  Class: multi-account state keyed by id without owning account.
  Fix direction: store client name + room id, or resolve the room once inside the VM; clear call on client removal.
definition-of-done: "CallPage uses the call's own client"
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:05Z
updated-at: 2026-12-19T10:42:05Z
---

# CallPage resolves the room on the active account, not the account in the call

## Definition of Done

- [ ] CallPage uses the call's own client
- [ ] Logging out the call's account ends the call and clears activeCallRoomId

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

