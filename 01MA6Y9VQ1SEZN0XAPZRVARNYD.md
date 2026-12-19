---
id: 01MA6Y9VQ1SEZN0XAPZRVARNYD
title: "Call connect retry or failed join leaves old delayed leave armed, membership published and subscriptions leaked"
status: backlog
ready: false
creator: Kinan
goal: A failed or retried call connect starts from a clean state and never leaves membership or ring behind.
context: |-
  [medium] Two related faults in the call connect path.
  1. call_view_model.dart:352 retry only cancels the restart timer of the old delayed leave D1, not D1 on the server; ~18s later D1 fires {} and removes the membership the retry just set, other members rotate keys without us. :350 timeline and :361 _onCallMembersChanged are overwritten without cancel, old subscription keeps sharing keys after dispose. (Assumes Synapse does not cancel a same-sender delayed state on re-set; not verified.)
  2. lib/utils/matrix_live_kit_calls/matrix_live_kit_call.dart:298,:314,:359: joinMatrixRtcCall publishes membership and sends ring/notify BEFORE authenticating to the SFU; an auth failure throws, catch (call_view_model.dart:447) only sets value.error, restart timer keeps membership alive, partner joins a ghost. sendRtcNotification rethrowing M_FORBIDDEN (:314) does the same.
  Repro: deny mic or point SFU at unreachable host, press Connect, fix, press Connect again, wait 20s, watch membership state. Or make SFU auth fail and watch partner see an active call.
  Class: retry/failure without cleanup of previous attempt; partial state after failed step.
  Fix direction: cancel old delayed event and subscriptions before reassigning; authenticate to SFU before publishing membership/ringing, or leave in the catch.
definition-of-done: Retry cancels the previous delayed leave on the server and cancels old subscriptions
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:00Z
updated-at: 2026-12-19T10:42:00Z
---

# Call connect retry or failed join leaves old delayed leave armed, membership published and subscriptions leaked

## Definition of Done

- [ ] Retry cancels the previous delayed leave on the server and cancels old subscriptions
- [ ] Failed SFU auth does not leave a published membership or a ring
- [ ] Test or documented manual repro of both cases

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

