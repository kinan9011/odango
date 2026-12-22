---
id: 01MA6YAM3EYQQT100TSNGF0GM3
title: Call key sharing can run twice at once and pick two different keys for one index
status: backlog
ready: false
creator: Kinan
goal: At most one key create/share run is in flight; peers always get the key we actually use.
context: |-
  [low-medium] lib/pages/call/call_view_model.dart:95-175 _createKeyAndShare, called un-awaited from :370 and awaited at :372. _lastKey and _lastSharedParticipants are updated only after awaits setRawKey/setKeyIndex. Two overlapping runs (sync burst of member events, initial run + sync) can generate different keys for the same index; local last setRawKey wins, receivers' last to-device wins; if different, peers cannot decrypt our media until next rotation.
  Confidence bounded: LiveKit internal await timing not checked.
  Class: read-modify-write across awaits without single-flight.
  Fix direction: chain runs onto one Future (queue) or recompute once after the in-flight run ends.
definition-of-done: _createKeyAndShare is single-flight
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:25Z
updated-at: 2026-12-19T10:42:25Z
---

# Call key sharing can run twice at once and pick two different keys for one index

## Definition of Done

- [ ] _createKeyAndShare is single-flight
- [ ] Test with two overlapping triggers yields one key per index

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

