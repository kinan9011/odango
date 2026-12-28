---
id: 01MAYPVJ69JSEWT411M3Y2RG7R
title: Server capabilities treat SDK-cached well-known and auth answers as fresh
status: backlog
ready: false
creator: Kinan
goal: "A forced refresh asks the server again, and an offline start recovers within the 1 minute retry window"
context: |-
  Tapping refresh in the homeserver settings can show old answers for up to 3 days.
  Where: lib/utils/server_capabilities/server_capabilities_service.dart, SdkServerCapabilitySource.fetch().
  Cause: getWellknown() and getAuthMetadata() are called with the SDK default cache lifetime of 3 days. Only getVersions() skips the cache.
  Problem 1: an admin adds rtc_foci to .well-known, the user taps refresh, group calls stay 'unsupported' until the cache expires. Reproduced: the forced load sent 0 well-known requests. The same for getAuthMetadata is read from the code, not run.
  Problem 2: the app starts offline with a cached well-known. fetch() counts the cached answer as 'the server answered', does not throw ServerCapabilitiesUnavailable, and the result is held 10 minutes instead of 1. Reproduced: retention still unknown 9 minutes after start, supported at 11.
  Read from the code, not run: a group created in that time gets no default disappearing timer (lib/utils/retention/default_retention.dart).
  Known: matrix SDK 21 returns the cached answer on a failed request even with cacheLifetime Duration.zero, unless throwOnUpdateFailure is true. Both arguments are needed.
  Found by the bug hunt on DT0N10 (PR 49) on 2026-12-28. Older than that change: commit b59bdf87b.
definition-of-done: "load(force: true) sends a well-known and an auth_metadata request even when the SDK has a cached answer, shown by a test"
tags:
  - bughunt
  - settings
blocked-by: []
related: []
follows: 01MAYKPK6HVDCCGBEP7SDT0N10
commits: []
created-at: 2026-12-28T16:13:38Z
updated-at: 2026-12-28T16:13:38.001Z
updated-by: Kinan
---

# Server capabilities treat SDK-cached well-known and auth answers as fresh

## Definition of Done

- [ ] load(force: true) sends a well-known and an auth_metadata request even when the SDK has a cached answer, shown by a test
- [ ] With a cached well-known and no network, fetch() throws ServerCapabilitiesUnavailable and the next load after 1 minute asks again, shown by a test

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

