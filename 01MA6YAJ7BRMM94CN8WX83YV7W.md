---
id: 01MA6YAJ7BRMM94CN8WX83YV7W
title: "Other participants' raised hands are never shown on call tiles"
status: backlog
ready: false
creator: Kinan
goal: "A participant's raised hand shows as a badge on their tile."
context: |-
  [low-medium] lib/utils/matrix_live_kit_calls/matrix_live_kit_call.dart:172-193 only looks at reactions on OUR membership event filtered to sender == matrixId. Participants raise hands on their own membership event (raiseHandInMatrixRtcCall; call_view_model.dart:312 requires reactor == membership sender). For anyone but us it is always false. The raise-hand sound plays but no badge.
  Repro: two users in a call, other raises hand: sound only.
  Fix direction: look up the state event for that participant's state key and check reactions there.
definition-of-done: Raised hand of a remote participant renders on their tile
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:23Z
updated-at: 2026-12-19T10:42:23Z
---

# Other participants' raised hands are never shown on call tiles

## Definition of Done

- [ ] Raised hand of a remote participant renders on their tile
- [ ] Test or manual repro with two participants

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

