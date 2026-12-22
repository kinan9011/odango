---
id: 01MA6Y9XG99QAEAY61TA9JME5J
title: "Own stale call membership counts as another party in the call (no ring, auto-connect, incoming dialog pops)"
status: backlog
ready: false
creator: Kinan
goal: Stale own-device membership and far-future created_at must not count as an active other party.
context: |-
  [medium] lib/utils/matrix_live_kit_calls/matrix_live_kit_call.dart:78 hasActiveMatrixRtcCall includes our own device.
  Used at: call_view_model.dart:257 (auto-connect without preview), :343 (no waiting tone), matrix_live_kit_call.dart:277 and :311 (no ring sent), lib/widgets/incoming_call_dialog.dart:39 (dialog pops if our other device has stale membership).
  Own membership expires after 4h, so after a crash or on a server without MSC4140, opening the call page in that DM auto-connects and never rings the partner.
  Sibling: a remote created_at in the future keeps a member active forever (:103), giving a permanent call indicator.
  Repro: join a call, kill the app, reopen the DM and start a call: no ring sent.
  Class: own leftover state treated as peer state; unclamped remote timestamp.
  Fix direction: exclude own state key (_userID_deviceID_m.call) from these checks; clamp createdAt to <= originServerTs.
definition-of-done: Own membership excluded from other-party checks at all five call sites
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:02Z
updated-at: 2026-12-19T10:42:02Z
---

# Own stale call membership counts as another party in the call (no ring, auto-connect, incoming dialog pops)

## Definition of Done

- [ ] Own membership excluded from other-party checks at all five call sites
- [ ] created_at clamped so a future timestamp cannot keep a member active forever

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

