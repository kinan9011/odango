---
id: 01MA595JG8ZNNJAEBRPJNK5MXX
title: "Bug hunt over the whole app: find bugs and file one fix ticket each"
status: in-progress
ready: true
creator: Kinan
assignee: Kinan
goal: "Find real bugs in the odango app code, verify each one, and file one fix ticket per verified bug so they can be worked from the board."
context: |-
  Requested by the user 2026-12-18: a bug hunter goes through the app and creates tickets for the bugs it finds.
  Run after the upstream merge ticket HGM8XB so it reads the code that ships.
  Use /jaira-role-bughunt, module by module over lib/. Suggested modules: pages/chat and timeline, utils/media (send pipeline, playback temp files), push and background isolate (utils/background_push.dart), calls (utils/matrix_live_kit_calls, pages/call), settings and AppSettings, storage (utils/matrix_sdk_extensions/flutter_matrix_dart_sdk_database), sharing intent (third_party/receive_sharing_intent), saved messages, live location, export.
  Look for: concurrency and race conditions, error paths that swallow failures, unusual input, permission handling, data loss, privacy leaks, memory use on large files.
  Already known and not new: 17 baseline test failures on main; file sends hold 2-3 copies in memory because matrix SDK 18.0.0 has no streaming upload; QR-code login (MSC4108) deferred; link-preview golden churn.
  This ticket changes no code. Each finding becomes its own ticket created with jaira create and a context a stranger can act on: repro, file:line, severity.
definition-of-done: "Hunt covered the modules listed in the context; ticket note lists which modules were covered and which were skipped, with a reason"
tags:
  - bughunt
blocked-by:
  - 01MA5952F9FTNC3TR05PHGM8XB
related: []
commits: []
created-at: 2026-12-18T19:13:25Z
updated-at: 2026-12-19T10:32:48Z
updated-by: Kinan
claimed-by: DZQ75T-1434850
claimed-at: 2026-12-19T10:32:28Z
---

# Bug hunt over the whole app: find bugs and file one fix ticket each

## Definition of Done

- [ ] Hunt covered the modules listed in the context; ticket note lists which modules were covered and which were skipped, with a reason
- [ ] Every finding was verified by reading the code or running a repro; unverified suspicions are not filed
- [ ] Each verified bug is its own jaira ticket with goal, definition of done and a context with repro and file:line, tagged with an existing tag from 'jaira tags'
- [ ] Rejected suspicions are listed in a ticket note with the reason
- [ ] No source file changed by this ticket

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

