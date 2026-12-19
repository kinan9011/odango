---
id: 01MA6YBWR4XY59Z0G86P3E5TZZ
title: Live location start is not single-flight; GPS subscription can leak
status: backlog
ready: false
creator: Kinan
goal: "Overlapping start() calls leave exactly one subscription and timer, and a failed persist does not leave a live share without expiry."
context: |-
  [low] lib/utils/location/live_share_controller.dart:119-150. Two start() calls overlapping across the sendInfo await both pass 'if (active)'; the second overwrites _subscription and _expiryTimer without cancelling; stop() cancels only the last, leaked position stream keeps GPS on (_onFix drops fixes but tracking continues). Reachable because the sheet guards _starting but can be dismissed mid-start and reopened.
  Also: if _persist throws after sendInfo the share is live on the server with no expiry timer.
  Fix: in-flight guard; cancel previous subscription/timer before assigning; handle _persist failure.
definition-of-done: start() is single-flight and cancels previous resources
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:07Z
updated-at: 2026-12-19T10:43:07Z
---

# Live location start is not single-flight; GPS subscription can leak

## Definition of Done

- [ ] start() is single-flight and cancels previous resources
- [ ] Failure after sendInfo ends or expires the share

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

