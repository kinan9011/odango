---
id: 01MA6YFE8VD45KQ76P9W67JJB5
title: Room-version-12 space ids are rejected by chat list link handling and space join has no via server
status: backlog
ready: false
creator: Kinan
goal: "Every room-id check accepts room-version-12 ids (no :server part) through the shared helper."
context: |-
  [medium] lib/pages/chat_list/chat_list.dart:53: local _roomId = RegExp(r'^![^:\s]{1,255}:[^\s]{1,255}$') accepts only !x:server. Used by openSpaceFromLink (:135). A room-version-12 space id is '!' + 43 base64url chars with NO server part, so /rooms?spaceId=<rv12> returns silently and the space never opens. Both public_room_dialog.dart:91 and chat.dart:463 navigate to that route after join/invite.
  The shared helper lib/utils/matrix_room_id.dart (isMatrixRoomId) and SpaceTrail.isSpaceId already accept RV12.
  Sibling: lib/pages/space_overview/space_overview.dart:454-475: _serverOf returns null for RV12 ids; for an unjoined subspace preview fromState is empty so 'via' is empty and joinRoom has no server to join through.
  Repro: join an RV12 space, follow the app route: space tab/overview never opens.
  Fix: use isMatrixRoomId, delete the local regex; for via fall back to the space's m.space.child via or own homeserver.
definition-of-done: chat_list.dart uses the shared room-id helper
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:03Z
updated-at: 2026-12-19T10:45:03Z
---

# Room-version-12 space ids are rejected by chat list link handling and space join has no via server

## Definition of Done

- [ ] chat_list.dart uses the shared room-id helper
- [ ] space_overview via has a fallback for RV12 ids
- [ ] Test with an RV12 id

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

