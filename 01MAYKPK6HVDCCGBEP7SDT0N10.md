---
id: 01MAYKPK6HVDCCGBEP7SDT0N10
title: Fix the failing privacy page test on dependabot PR 49 (matrix SDK 21)
status: done
ready: true
creator: Kinan
assignee: Kinan
goal: PR 49 (matrix 20.0.0 to 21.0.0) passes CI and can be merged
context: |-
  PR 49 bumps the matrix package from 20.0.0 to 21.0.0 and is red: 6055 tests pass, 1 fails.
  Failing test: test/privacy_page_test.dart:152, 'the default timer row and the server an unreadable server is unknown, not unsupported'.
  It makes /versions throw and expects the row 'default_retention_row' to say "We couldn't check whether your server supports disappearing messages." With SDK 21 that text is not there after 10 settle rounds.
  CI run: https://github.com/kinan9011/odango/actions/runs/51330079600 (2026-12-23). All builds and the integration test in it are green.
  Not known yet: whether SDK 21 changed how a failed /versions request is reported (then the app shows users the wrong text, fix lib/), or whether only the test timing changed (then fix the test). Compare the two SDK versions in the pub cache before changing anything.
  The PR branch is dependabot/pub/matrix-21.0.0. The fix goes on that branch, on top of the dependabot commit. The branch is older than main: merge origin/main into it, do not rebase or force-push.
  Found on 2026-12-28 while checking all open PRs. PRs 46, 50, 51 and 52 had only iOS/macOS jobs that GitHub never gave a runner; those were rerun and need no code.
definition-of-done: "The cause is named in a note: SDK 21 behaviour change or test timing, with the SDK file and line that shows it"
tags:
  - ci
blocked-by: []
related: []
commits:
  - 4b6ea9bc8945028f26d4fef8122b563c914fa2ec
created-at: 2026-12-28T15:18:29Z
updated-at: 2026-12-28T18:07:48Z
updated-by: Kinan
claimed-by: DZQ75T-3262744
claimed-at: 2026-12-28T16:54:35Z
outcome-what: "SdkServerCapabilitySource asks for /versions with throwOnUpdateFailure: true. New test: a failed /versions (offline, 403, garbage body) is null although the SDK has a cached answer. origin/main merged into the PR branch."
outcome-why: "matrix 21.0.0 returns the cached /versions answer when the request fails, even with cacheLifetime zero. The privacy page then said the server does not support disappearing messages although it was never reached."
outcome-resolves: "The failing privacy page test passes, CI run 52333126947 is green on all 11 checks and PR 49 can be merged. Checked: error paths (tested), unusual input (garbage body, tested), concurrency and permissions (nothing changed by this argument)."
review-summary: "The branch moves the matrix SDK from 20.0.0 to 21.0.0 and repairs the one place in the app that relied on the old behaviour. In SDK 20, asking for /versions with a zero cache time never used the cache, so a failed request was an error. In SDK 21 the same call returns the last saved answer when the request fails. The capability check then took an old answer for a fresh one, and the privacy page said 'Your server doesn't support disappearing messages' while the server could not be reached. The fix passes throwOnUpdateFailure: true in SdkServerCapabilitySource.fetch, so a failed request is an error again and the page says 'We couldn't check'. A new test covers three failures (offline, refused, malformed answer), each with a saved answer present."
review-gaps: |-
  note: limit: the row shows the last known answer when a refresh fails: if /versions said "unsupported" earlier in the same app run, a later failure keeps "doesn't support". This is the service's rule (fillUnknownFrom, server_capabilities_service.dart:182), it has its own test and was the same with SDK 20.
  note: elsewhere: Y2RG7R - server_capabilities_service.dart:51 and :65 still take well-known and auth metadata answers from the SDK cache (up to 3 days, any age when offline) for fresh ones; the same with SDK 20.
  note: elsewhere: new ticket - lib/pages/chat/chat.dart:1722 offers Delete for own messages in a read-only room, because the own-sender check bypasses event.canRedact; SDK 21 now answers false there, the app does not use it. The server refused the delete before this change too. Read, not run.
  note: elsewhere: new ticket - lib/utils/notifications/push_helper.dart:199 does not pass the new pushed: true to pushruleEvaluator.match, so a push that arrives after unmuting can still be dropped by a saved mute-all rule; the same with SDK 20. Read, not run.
review-verdict: "accept: all four criteria hold; without the fix line exactly the two guarding tests fail, with it they pass; PR 49 is green (11 of 11) and mergeable on 4b6ea9bc8; no defect found in the change"
review-round: 1
review-verdict-gaps: |-
  note: limit: the row shows the last known answer when a refresh fails: if /versions said "unsupported" earlier in the same app run, a later failure keeps "doesn't support". This is the service's rule (fillUnknownFrom, server_capabilities_service.dart:182), it has its own test and was the same with SDK 20.
  note: elsewhere: Y2RG7R - server_capabilities_service.dart:51 and :65 still take well-known and auth metadata answers from the SDK cache (up to 3 days, any age when offline) for fresh ones; the same with SDK 20.
  note: elsewhere: new ticket - lib/pages/chat/chat.dart:1722 offers Delete for own messages in a read-only room, because the own-sender check bypasses event.canRedact; SDK 21 now answers false there, the app does not use it. The server refused the delete before this change too. Read, not run.
  note: elsewhere: new ticket - lib/utils/notifications/push_helper.dart:199 does not pass the new pushed: true to pushruleEvaluator.match, so a push that arrives after unmuting can still be dropped by a saved mute-all rule; the same with SDK 20. Read, not run.
review-check: "1. Open https://github.com/kinan9011/odango/pull/49 and scroll to the checks. You should see 11 green checks and no merge conflict.\n2. In a terminal run: cd ~/projects/.worktrees/odango-DT0N10\n3. Run: TZ=Europe/Berlin ~/fvm/versions/3.50.3/bin/flutter test test/privacy_page_test.dart test/server_capabilities_service_test.dart\n   The last line should be \"All tests passed!\".\n4. Optional, in the app: run ~/fvm/versions/3.50.3/bin/flutter run -d linux and log in while online. Close the app.\n5. Turn the network off, start the app again, open Settings, then Privacy & security.\n   The default disappearing timer row should say \"We couldn't check whether your server supports disappearing messages.\" It must not say \"Your server doesn't support disappearing messages.\""
given-back: 0 before round 1
---

# Fix the failing privacy page test on dependabot PR 49 (matrix SDK 21)

## Definition of Done

- [x] The cause is named in a note: SDK 21 behaviour change or test timing, with the SDK file and line that shows it
  proof: cause note on the ticket: matrix-21.0.0/lib/src/utils/request_and_cache.dart:16-28,41-43 against 20.0.0 line 16
- [x] When /versions fails, the default timer row shows the 'We couldn't check' text and never the 'doesn't support' text, with matrix 21.0.0
  proof: test/privacy_page_test.dart 'an unreadable server is unknown, not unsupported'; test/server_capabilities_service_test.dart 'a failed /versions is null, never the SDK's cached answer'
- [x] No other caller of the changed SDK behaviour in lib/ is left broken (callers listed in a note)
  proof: callers note on the ticket; only server_capabilities_service.dart:46 uses Duration.zero
- [x] The commit is pushed to dependabot/pub/matrix-21.0.0 and every check of PR 49 is green
  proof: CI run 52333126947 on 4b6ea9bc8: 11 of 11 checks success, PR 49 merge state CLEAN

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-28 15:26 · Kinan** — cause: SDK 21 behaviour change, not test timing. matrix-21.0.0/lib/src/utils/request_and_cache.dart:16-28 and 41-43. In 20.0.0 (same file, line 16) cacheLifetime Duration.zero skipped the cache completely, so a failed /versions threw. In 21.0.0 Duration.zero still reads the cached answer and returns it when the request fails, unless throwOnUpdateFailure is true. The app then took an up to any-age old answer for a fresh one and told the user 'Your server doesn't support ...'. Fix: SdkServerCapabilitySource passes throwOnUpdateFailure: true.
- **2026-12-28 15:26 · Kinan** — callers checked in lib/: getVersions(cacheLifetime: Duration.zero) exists once, server_capabilities_service.dart:46 (fixed). All others use the default 3 day lifetime, where 21 differs from 20 only by tolerating a broken cache database, so nothing breaks: getVersions matrix_live_kit_call.dart:371; getWellknown check_homeserver.dart:45, matrix_live_kit_call.dart:34, server_capabilities_service.dart (well-known), device_settings.dart:116, login.dart:146, homeserver_details.dart:30; getAuthMetadata server_capabilities_service.dart, device_settings.dart:79, settings_view.dart:268; getConfig settings_homeserver.dart:69, send_file_dialog.dart:182, chat.dart:2069, round_video_capture.dart:41, recording_view_model.dart:121. getCapabilities is not cached by the SDK.
- **2026-12-28 15:26 · Kinan** — local setup: scripts/prepare_vodozemac.sh needs yq, which is not installed here; without it the script requests a url without version (404) and leaves an empty test/vodozemac, so every client test fails in setUpAll. Fetched the asset by hand with the version from pubspec.lock. Tests ran with Flutter 3.50.3 from ~/fvm/versions (PATH flutter is 3.50.2, .fvmrc and CI are 3.50.3).
- **2026-12-28 15:26 · Kinan** — waiting: local CI gates and full flutter test, background job of this worker, since 16:26. Fix and test are in the worktree, not committed yet.
- **2026-12-28 16:07 · Kinan** — pushed; local gates ok: format, analyze, 4 linter checks, licenses, full flutter test 6057 passed. Not run locally: sweeper, dependency_validator, reuse, integration test, platform builds (CI runs them).
- **2026-12-28 16:07 · Kinan** — waiting: bug hunt (subagent, opus) and CI run 52333126947 since 17:07
- **2026-12-28 16:13 · Kinan** — bughunt: pre-existing: lib/utils/server_capabilities/server_capabilities_service.dart:51 - class: a forced refresh (load(force: true)) still takes SDK-cached answers up to 3 days old, also :65 (getAuthMetadata, same default lifetime, read not run); example: an admin adds rtc_foci to .well-known, the user taps refresh in the homeserver settings (settings_homeserver_view.dart:61), group calls stay 'unsupported' until the 3 day cache expires; blame: b59bdf87b (before the ticket), matrix 20.0.0 has the same 3 day default; ran: scratch test on RecordingApi: forced load after the change sent 0 well-known requests and stayed unsupported, after renewing the cache by hand it was supported
- **2026-12-28 16:13 · Kinan** — bughunt: pre-existing: lib/utils/server_capabilities/server_capabilities_service.dart:75 - class: a cached well-known or auth metadata answer counts as 'the server answered', so an offline fetch does not throw ServerCapabilitiesUnavailable, and :191 holds the result for 10 minutes instead of the 1 minute retry; example: app starts offline with a cached well-known, goes online 2 minutes later, retention stays unknown until 10 minutes have passed, and a group created in that time gets no default disappearing timer (default_retention.dart:34,44); blame: b59bdf87b (before the ticket); ran: scratch test: with cached well-known unknown at +2 and +9 min, supported at +11; without the cache supported at +2 min; the missing timer itself is read, not run
- **2026-12-28 16:13 · Kinan** — hunt report: 2 findings, 0 change, both pre-existing, as notes on DT0N10 | read whole: server_capabilities_service.dart, server_capabilities.dart, call_support.dart, default_retention.dart, test/server_capabilities_service_test.dart, SDK request_and_cache.dart; callers read in part | not blind: the hunter printed the whole ticket with its notes before reading the role's rule against it; not checked: the rest of the matrix 20 to 21 bump (pubspec.yaml, pubspec.lock are in a commit that does not name the ticket), no run on a device or a real server
- **2026-12-28 16:13 · Kinan** — bughunt: done at 4b6ea9bc8 - 2 findings (0 change, 2 pre-existing) in 2 modules, first hunt; concurrency, error paths, input, permissions checked; files: lib/utils/server_capabilities/server_capabilities_service.dart test/server_capabilities_service_test.dart
- **2026-12-28 16:13 · Kinan** — waiting: CI run 52333126947 since 17:07; bug hunt is in (0 change findings, 2 pre-existing filed as a follow-up ticket). Review starts once CI is green, because the last criterion depends on it.
- **2026-12-28 16:54 · Kinan** — waiting: fresh review (subagent, opus) since 17:54
- **2026-12-28 17:03 · Kinan** — review: read the whole SDK 20 to 21 lib diff against the app. Reactions, polls, room sorting, crypto setup errors and redaction: no app code breaks. Mutation check: with throwOnUpdateFailure removed, 'a failed /versions is null...' and 'an unreadable server is unknown...' fail and nothing else in those two files does; the line is restored. Not run: the app on a device or against a real server.
- **2026-12-28 17:03 · Kinan** — review: done at 4b6ea9bc8
- **2026-12-28 17:04 · Kinan** — report: SDK /versions call now throws on failure instead of using the cached answer, one test added, origin/main merged in | signoff, context unknown | open: a person accepts or sends back; PR 49 is green and not merged; follow-up Y2RG7R has no assignee; the commits are unsigned although CONTRIBUTING.md asks for signed ones
