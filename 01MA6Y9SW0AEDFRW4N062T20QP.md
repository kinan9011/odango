---
id: 01MA6Y9SW0AEDFRW4N062T20QP
title: Hanging up while a call is still connecting leaves a membership that is never removed
status: backlog
ready: false
creator: Kinan
goal: Hang-up during connect must leave no call membership and ring nobody.
context: |-
  [high] Hang up within ~1s of starting a call: the user shows as 'in call' until the app dies (4h without MSC4140) and the DM partner was rung for a call nobody is in.
  Where: lib/pages/call/call_view_model.dart:353 (also :360, :361; dispose/close guard :472, :502).
  Cause: connect() awaits scheduleDelayedMatrixRtcLeave() then joinMatrixRtcCall. close()/dispose() run in between; close skips the leave because room.ownMatrixRtcMembership is still null; _delayedLeave is null so nothing is cancelled. connect() resumes, assigns a new Timer.periodic (restarts delayed leave every 4s, never cancelled), publishes membership, rings, subscribes _onCallMembersChanged on a disposed notifier.
  Repro: in a DM tap start call, tap hang up (call_page.dart:534, always enabled) within ~1s, slow network makes it easy.
  Class: async method keeps running after its owner was disposed.
  Fix direction: _disposed flag checked after every await in connect(); if set cancel timer, send/cancel the delayed leave (or write {}), return. In close/dispose leave whenever a join was attempted.
definition-of-done: "connect() checks a disposed flag after every await and leaves no timer, subscription or membership behind"
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:41:58Z
updated-at: 2026-12-19T10:41:58Z
---

# Hanging up while a call is still connecting leaves a membership that is never removed

## Definition of Done

- [ ] connect() checks a disposed flag after every await and leaves no timer, subscription or membership behind
- [ ] close() leaves the call if a join was attempted even when ownMatrixRtcMembership is still null
- [ ] A test or documented manual repro (hang up within 1s) shows no membership remains and no ring sent

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

