---
id: 01MA6YD6BKSD90BZQVCY35Q20W
title: readBoundedResponse leaves the response stream open on early return and has no idle timeout
status: backlog
ready: false
creator: Kinan
goal: Early returns release the socket and a stalled server cannot hang callers.
context: |-
  [low] lib/utils/bounded_body.dart:76-91: on non-2xx or declared length over cap it returns null without cancelling/draining the stream, socket stays held (sendBounded cancels in the same case). No timeout for a server that stops sending: settings_homeserver.dart:88/111 and boundedMatrixJson callers (search, hierarchy, public rooms) have none.
  Fix: unawaited(response.stream.listen(null).cancel()) on early return; add idle timeout like sendBounded.
definition-of-done: Stream cancelled on early return
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:49Z
updated-at: 2026-12-19T10:43:49Z
---

# readBoundedResponse leaves the response stream open on early return and has no idle timeout

## Definition of Done

- [ ] Stream cancelled on early return
- [ ] Idle timeout added

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

