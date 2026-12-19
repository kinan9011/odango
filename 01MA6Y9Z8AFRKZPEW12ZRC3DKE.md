---
id: 01MA6Y9Z8AFRKZPEW12ZRC3DKE
title: "Call join prefers members' LiveKit URLs and skips homeserver URLs when any member exists"
status: backlog
ready: false
creator: Kinan
goal: "Join falls back to the homeserver's livekit service URLs when member URLs are empty, invalid or dead."
context: |-
  [medium-low] lib/utils/matrix_live_kit_calls/matrix_live_kit_call.dart:279-288: if any active member exists, urls come only from members' fociPreferred, including '' (livekit_service_url missing, matrix_live_kit_call_member.dart:105), non-livekit types, unsafe http, dead and duplicate URLs. List non-empty so getLiveKitServiceUrls() is skipped; join fails 'Unable to authenticate' and the bad URLs are republished in our membership (:298).
  Repro: SFU URL migrated while an old membership (maybe our own ghost) is active, or a member sends membership without livekit_service_url.
  Class: unvalidated list from remote state suppresses fallback.
  Fix direction: keep only type=='livekit' URLs passing safeLiveKitServiceUri, dedupe, always append server URLs as fallback.
definition-of-done: Invalid/empty member URLs are filtered and server URLs always appended as fallback
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:04Z
updated-at: 2026-12-19T10:42:04Z
---

# Call join prefers members' LiveKit URLs and skips homeserver URLs when any member exists

## Definition of Done

- [ ] Invalid/empty member URLs are filtered and server URLs always appended as fallback
- [ ] Test covers empty, non-livekit, http and duplicate member URLs

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

