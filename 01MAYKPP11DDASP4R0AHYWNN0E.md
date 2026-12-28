---
id: 01MAYKPP11DDASP4R0AHYWNN0E
title: "Merge upstream FluffyChat 749ad2af9 (issue #47)"
status: done
ready: true
creator: Kinan
assignee: Kinan
goal: "main can take upstream krille-chan/fluffychat up to 749ad2af9 through one pull request, with upstream's fixes and features working in Odango and Odango's name, ids and UI unchanged"
context: |-
  Odango is missing 207 upstream commits (38b86d00a..749ad2af9). The upstream-monitor bot reports them in issue https://github.com/kinan9011/odango/issues/47.
  Most are translations. About 35 are real changes: http3/cronet client and system proxy, Android bluetooth headset in calls, call audio player, wrong RTC transport uri, reply isolate locks, Android back gesture closes dialogs, MAS route on device delete, profile update after settings change, spoiler key false, foldable safe areas, ctrl/cmd+enter sends, reaction shortcodes, log viewer copy button, user signed certificates, snap secure storage plug, Flutter 3.50.4, new store screenshots.
  How: docs/UPSTREAM.md section 5 and the table in section 7. Rule there: keep Odango's identity and UI, take upstream's logic and security fixes. One merge commit on branch upstream-sync/2026-12-28.
  A trial merge conflicts in about 50 text files (integrate.yaml, gradle files, routes.dart, themes.dart, call_page.dart, chat and chat_list views, custom_http_client.dart, notification_background_handler.dart, about 20 .arb files, pubspec) plus the test/metadata screenshots.
  Known trap 1: upstream deletes about 29000 lines, nearly all from non-English .arb files. In PR 43 taking them dropped translations Odango still uses and broke 2 goldens. Every key that Odango uses must keep its translation.
  Known trap 2: a blanket package:fluffychat to package:odango replace also rewrote the literal inside test/odango_rename_guard_test.dart. Leave that file's literals alone.
  Known trap 3: earlier syncs kept these Odango designs and did not port upstream's: chat timeline, spaces list, new group page, send dialog spoiler, chat list context menu, reaction chips (cancel while pending). Keep them.
  Start from the branch dependabot/pub/matrix-21.0.0 once PR 49 is fixed: upstream already uses matrix 21, so both changes touch the same code. Upstream also contains the bumps of PR 46 (path_provider) and PR 52 (emoji_picker_flutter).
  The PR must be merged with 'Create a merge commit'. A squash makes the bot report all commits again. Do not close issue 47 by hand; the bot does it.
definition-of-done: 749ad2af9 is an ancestor of the branch through a merge commit
tags:
  - upstream-sync
blocked-by: []
related: []
commits:
  - 1d86a68e308145b316913533dcea5c6abbd2d5c6
  - b0b99601b0fdf2fd0dcd5bec5f3dceea5bb96819
  - 115545ce0972830a2605f1cd1df5a7390463af47
  - 0211a6211f0d39a12233d84519f846cd522ed86b
  - 7f604db1f370fdf190628abb753f34b8fab3195e
created-at: 2026-12-28T15:18:32Z
updated-at: 2026-12-28T18:25:28Z
updated-by: Kinan
claimed-by: DZQ75T-3034139
claimed-at: 2026-12-28T17:36:57Z
outcome-what: "Merged upstream FluffyChat 749ad2af9 as merge commit 1d86a68e3 on top of the PR 49 branch. Four fix commits follow, up to 7f604db1f: http homeservers on macOS (b0b99601b), background notification actions, Apple's request timeout and http client cleanup (115545ce0), no unencrypted retry of a background reply (0211a6211), the limit follows the send timeout setting (7f604db1f). Commit by commit list, ARB check and security facts are in the notes."
outcome-why: "Issue 47: main lacked upstream's fixes and features since the last sync. Upstream's logic and security fixes are taken, Odango's name, ids, store pictures and redesigned pages stay. Where upstream's version did not fit, it was adapted: an ephemeral session on Apple, so responses are not cached unencrypted, and a queue for background actions."
outcome-resolves: "749ad2af9 is an ancestor of the branch, no used translation is lost and every lint gate is green. Checked: concurrency (overlapping notification actions, app start during an action), error paths (hanging requests, failed client creation, closed clients), unusual input (reaction shortcodes, account page address with a query), permissions (user certificates and User-Agent, both decided by Kinan). The full test suite on 7f604db1f is running, criterion 5 stays open until it is green. Not tried on any device."
review-summary: "Full review of 67ab04777..7f604db1f. Merges upstream FluffyChat 749ad2af9 as a real merge commit. Network traffic now uses Cronet on Android and NSURLSession on iOS/macOS (HTTP/2, HTTP/3, system proxy); Android also trusts user-installed certificates. Notification actions run one after the other in the background, the app start waits for them, and a reply is never retried once encryption is gone. Also: headset wins over speaker in calls, Android back closes a dialog first, Ctrl/Cmd+Enter sends, reactions carry their shortcode, sign-out of one device opens the right page of the account server, columns keep only the safe area of the screen edge they touch. Flutter 3.50.4, matrix 21, sqlite3 3.9.4. Checked by the reviewer: ancestry, pushed head, all non-dependency upstream commits are in the note, own script finds 0 lost translations of used keys, no image/store/rename-guard file changed, format + flutter analyze + three code-linter checks green on 7f604db1f."
review-gaps: |-
  note: limit: DoD 5 is still open: the full flutter test on 7f604db1f was running at review time (749 passed, 0 failed after 5 min). The last complete run is on 1d86a68e3, before four fix commits. Do not accept before it is green; a failure there is a blocker
  note: edge: lib/utils/custom_http_client_native.dart:27 - the 30 s connect limit that 0894a696e added on Android now only covers the dart:io fallback; cronet_http offers no such setting, so a server that never answers can keep a request waiting longer than before. Media downloads keep their own 30 s limit. Needs a design choice, because a total limit would cut the sync long-poll
  note: limit: app start on Android waits up to 30 s (before: 300 ms) while a notification action still runs, for example a reply on a hanging network; written down in the notes
  note: limit: nothing ran on a device: Cronet, NSURLSession with its 30 min request limit, the iOS notification extension loading sqlcipher4.framework, the Gradle swap to embedded Cronet, headset routing. CI only proves that it builds
  note: limit: the copy button in the log viewer opens the share sheet on phones and copies on desktop, same as upstream
  note: elsewhere: lib/utils/notifications/notification_background_handler.dart:256 - a notification reply that cannot be sent in time is lost without a message; there before this merge (9c260313c), already filed as its own ticket
  note: elsewhere: C0PBHH - this merge covers at least part of it; check that ticket against the merged code
review-verdict: "accept: no blocker found in the code; this holds only if the full flutter test running on 7f604db1f ends green (DoD 5 is still open)"
review-round: 1
review-verdict-gaps: |-
  note: limit: DoD 5 is still open: the full flutter test on 7f604db1f was running at review time (749 passed, 0 failed after 5 min). The last complete run is on 1d86a68e3, before four fix commits. Do not accept before it is green; a failure there is a blocker
  note: edge: lib/utils/custom_http_client_native.dart:27 - the 30 s connect limit that 0894a696e added on Android now only covers the dart:io fallback; cronet_http offers no such setting, so a server that never answers can keep a request waiting longer than before. Media downloads keep their own 30 s limit. Needs a design choice, because a total limit would cut the sync long-poll
  note: limit: app start on Android waits up to 30 s (before: 300 ms) while a notification action still runs, for example a reply on a hanging network; written down in the notes
  note: limit: nothing ran on a device: Cronet, NSURLSession with its 30 min request limit, the iOS notification extension loading sqlcipher4.framework, the Gradle swap to embedded Cronet, headset routing. CI only proves that it builds
  note: limit: the copy button in the log viewer opens the share sheet on phones and copies on desktop, same as upstream
  note: elsewhere: lib/utils/notifications/notification_background_handler.dart:256 - a notification reply that cannot be sent in time is lost without a message; there before this merge (9c260313c), already filed as its own ticket
  note: elsewhere: C0PBHH - this merge covers at least part of it; check that ticket against the merged code
review-check: |-
  1. In the repository run: git fetch && git log -1 --oneline origin/upstream-sync/2026-12-28. You see 7f604db1f.
  2. Ask for the end of the full test run on that commit, or check out the branch and run: TZ=Europe/Berlin flutter test (Flutter 3.50.4, about 35 min). The last line says "All tests passed!".
  3. Open the pull request checks on GitHub once it exists. The Android, iOS and macOS build jobs are green.
  4. Install the build on an Android phone and sign in. The chat list loads and pictures appear.
  5. Close the app fully. From another account send a message in two encrypted rooms. On one notification press Reply, type a text and send; right after, press Mark as read on the other. The other account receives the reply, readable and without a "not encrypted" warning.
  6. Open the app right after step 5. It starts and shows the chats; a wait of up to 30 s is possible only while the reply is still being sent.
  7. Connect a Bluetooth headset and start a video call. The sound is in the headset, not the speaker.
  8. Open a chat, long-press a message, press Android back. The menu closes and the chat stays open.
  9. On an iPhone, close the app and receive a message in an encrypted room. The notification shows the message text, not only a generic "new message". This proves the extension finds the new database library.
  10. On an iPhone or Mac, join a large public room. It must not fail after 60 s.
  11. On a desktop, type a text in a chat and press Ctrl+Enter (Mac: Cmd+Enter). It is sent.
given-back: 0 before round 1
---

# Merge upstream FluffyChat 749ad2af9 (issue #47)

## Definition of Done

- [x] 749ad2af9 is an ancestor of the branch through a merge commit
  proof: merge commit 1d86a68e3, second parent 749ad2af9; git merge-base --is-ancestor passes
- [x] A note lists each non-translation, non-dependency upstream commit as taken, adapted or not taken, with the reason for every one not taken
  proof: note 'Upstream commits, merge 1d86a68e3'
- [x] Odango name, app ids, URL schemes, logos, store texts and redesigned pages are unchanged; test/odango_rename_guard_test.dart passes unmodified
  proof: no image, icon, fastlane, snap or flatpak file differs from 4b6ea9bc8; no new FluffyChat text; test/odango_rename_guard_test.dart unmodified and green
- [x] No translation of a key used in lib/ that main has is lost in any .arb file (checked by a script comparing main and the branch, result in a note)
  proof: ARB check note: 26900 translations, 0 lost
- [x] The CI lint gate from CLAUDE.md passes locally and flutter test passes; every changed golden was looked at and is explained in a note
  proof: 7f604db1f (same files as head 073a1f62c): full flutter test 6079 passed, 0 failed; every lint gate exit 0; no golden changed; confirmed by Kinan in the web board on 2026-12-28
- [x] The branch is pushed
  proof: origin/upstream-sync/2026-12-28 at b0b99601b
- [x] Android trusts user-installed certificates as in upstream d1c192dab (decision Kinan 2026-12-28)
  proof: android/app/src/main/res/xml/network_security_config.xml identical to 749ad2af9 (certificates src=user), referenced in AndroidManifest.xml
- [x] Cronet's default User-Agent is kept, no Odango override (decision Kinan 2026-12-28)
  proof: lib/utils/custom_http_client_native.dart: CronetEngine.build() without userAgent; no user agent set anywhere in lib/

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-28 16:09 · Kinan** — worker: no open decisions. Merge base 38b86d00a, start commit 4b6ea9bc8 (PR 49 fix), target exactly 749ad2af9 (208 non-merge commits). Conflicts follow docs/UPSTREAM.md section 7.
- **2026-12-28 16:28 · Kinan** — waiting: full flutter test on 1d86a68e3 since 17:28
- **2026-12-28 16:29 · Kinan** — Upstream commits, merge 1d86a68e3 (208 without merges; the other ~162 are Weblate commits, see the ARB note).

TAKEN as upstream wrote it:
- d071bdeb0 Bluetooth headset wins in a LiveKit call; ce66cff85 call ring player; abd9df33f right rtc transport uri
- dedc5307b Flutter 3.50.4; 2ba81ddf8 and 27195509d iOS notification strings; d6c147682 formatting; 77d9f5a6f spoiler key false is no spoiler
- 093a38ffc and 818635865 Android back closes a dialog first, predictive back kept (test runs in a phone-size window, because Odango is in column mode at 800 px)
- 00b623b40 Snap starts without the secure storage plug; 3702c9c47 sqlite3 3.9.4 with the matching iOS framework path
- 46f9bc345 no choco workaround; d1c192dab user certificates (see the security note)

ADAPTED:
- 3b43f655c native http stacks: see the security note
- 011035a3e client cleanup: upstream closes the clients in MatrixState.dispose. That broke 13 tests that share one client, and only a restart in the same process needs it. The integration tester now closes them instead
- 749ad2af9 reply isolate: the wait for the push isolate is up to 30 s and the database is closed. A hung background reply can therefore delay app start by up to 30 s
- 56f0d9583 and 04c05bbbb safe areas: done once in TwoColumnLayout (rail, list, chat; also right to left). Upstream's equal column widths are not taken, they are Odango's layout
- 2664659f0 reaction shortcode, 33a61147a ctrl/cmd+Enter, 88df4483f device deletion through MAS, 76d9d8918 copy button in the log viewer, 9e4d4966e and db7c426d8 profile refresh: ported into Odango's own widgets
- 40ac0bd45 and 74336694b integration test waits: merged into Odango's flows
- 1859a3f80 newest macOS runners: taken for the runners; Odango's internal-only store lane kept

NOT TAKEN:
- 111180830, 68201815e, 563f08cb1, 60736783b store screenshots: they show FluffyChat's pages and replace Odango's store pictures. Only the CI steps that upload golden failures are taken
- b8d5dc5c5 macOS store release: it would publish to production from CI; Odango releases internal only
- d9aba4a82 dependabot grouping: Odango has its own dependabot.yml

DEPENDENCIES: all bumps are in. Where Odango was already newer, Odango's version stays (desugar 2.1.5, Kotlin 2.4.21). c09dc0908 (version 2.12.1): changelog section taken, version number stays 2.12.0+1.
Also: upstream corrected the licence of the sounds to Pixabay, so LICENSES/CC-BY-4.0.txt had no user left and is removed (reuse lint demands it).
- **2026-12-28 16:29 · Kinan** — SECURITY, for the person to weigh.

d1c192dab (user certificates, Android only)
- Android now trusts certificates the user or a device admin installed, for the Matrix traffic, web views and media players. Before, only system certificates plus Let's Encrypt counted.
- Good for self-hosted servers with an own CA. Price: whoever can install a certificate on the phone (company MDM, malware with the user's help) can read the TLS traffic: access token, password at login, unencrypted rooms, metadata. End-to-end encrypted messages stay encrypted.
- Plain http is allowed for these stacks too. The app could already reach http servers before.
- Update check, error reporter and push gateway probe still use dart:io and do not follow this.
- To undo: drop <certificates src="user" /> in android/app/src/main/res/xml/network_security_config.xml.

3b43f655c (Cronet on Android, NSURLSession on iOS and macOS)
- Matrix traffic uses HTTP/2 and HTTP/3 and follows the system proxy. A configured proxy now sees the connections; before, Android went direct. Linux, Windows and web are unchanged.
- Odango differs from upstream: iOS/macOS use an ephemeral session, because the default one writes responses unencrypted to a disk cache.
- Not verified on a device: (1) Cronet's default User-Agent probably tells the server the app id, Android version and phone model; before it was a generic Dart string. (2) macOS has no transport security exception in macos/Runner/Info.plist, so a plain http homeserver may stop working there; iOS has the exception.
- If no Cronet provider exists, the app falls back to dart:io: no proxy, no bundled Let's Encrypt roots, 30 s connect timeout kept.
- **2026-12-28 16:29 · Kinan** — ARB check, script compares every key used in lib/ and every locale between origin/main and the merge: 59 files, 1418 used keys, 26900 translations, 0 lost, 1 changed (hr isTyping, 'tipka ...' to 'tipka', upstream's correction). Unused keys lost: 0. New: hr 146, nl 5, fr 1, zh 1. Four new hr texts name FluffyChat (signUpGreeting, supportFluffyChat, possibleByYou, newPassphraseDescription) and are left out, so the English Odango text shows.
- **2026-12-28 16:29 · Kinan** — waiting: full flutter test on 1d86a68e3 (background shell) since 17:28
- **2026-12-28 16:42 · Kinan** — decision (Kinan 2026-12-28, asked by the teamlead): take d1c192dab like upstream. Android trusts user-installed certificates; the person knows that whoever controls an installed certificate can read the server traffic. Closed, do not ask again.
- **2026-12-28 16:42 · Kinan** — decision (Kinan 2026-12-28, asked by the teamlead): keep Cronet's default User-Agent like upstream, although servers probably see phone model and Android version. Closed, do not ask again.
- **2026-12-28 16:43 · Kinan** — Plain http homeserver on macOS, settled from the code: it was a regression of this merge. main uses http.Client() (dart:io) on macOS, which ignores App Transport Security, and HomeserverInput.parse accepts http:// for localhost, .local and private addresses. After the merge macOS uses NSURLSession, which enforces it, and macos/Runner/Info.plist had no exception (upstream has none either). Fixed in b0b99601b: the same NSAllowsArbitraryLoads as iOS. Side effect: the system no longer blocks http anywhere in the macOS app; HomeserverInput still refuses http for public servers at login. Not tried on a Mac. Point (2) of the security note is thereby closed.
- **2026-12-28 17:04 · Kinan** — Full flutter test (Flutter 3.50.4, TZ=Europe/Berlin) on 1d86a68e3: 6075 passed, 0 failed, 35 min. No golden differs and no golden file is changed, so there is none to explain. b0b99601b came after the run and only changes macos/Runner/Info.plist. Not run here: integration tests, Android/iOS/macOS builds, the gitleaks scan, the commit message check, analyze with Firebase added; CI does these on the pull request.
- **2026-12-28 17:04 · Kinan** — waiting: bug hunt on b0b99601b (opus agent) since 18:04
- **2026-12-28 17:10 · Kinan** — bughunt: change: blocker: lib/utils/notifications/notification_background_handler.dart:127 - class: overlapping background notification actions of one account share one database handle, and the first to finish now closes it for the others (closeDatabase false -> true); example: app not running, mark-as-read on one notification and a reply on another right after: the reply fails with 'This database has already been closed' and is lost. The plugin keeps one static background engine and does not await the callback, and sqflite ffi returns the same id for the same path. Also :130: the first to finish frees the port name, so the main isolate stops waiting while the second still runs. ran: throwaway test with two overlapping runBackgroundClientTask on one file: fails with true, passes with false
- **2026-12-28 17:10 · Kinan** — bughunt: change: blocker: lib/utils/custom_http_client_native.dart:40 - class: on iOS and macOS every request whose server sends no byte for 60 s now fails, because NSURLSession's default timeoutIntervalForRequest is 60 s and is not set; before, dart:io had no such limit; example: joining a large federated room or a slow first sync: the app shows an error while the server may still finish the join. read: cupertino_http 3.3.0 exposes timeoutIntervalForRequest, nothing sets it; the 60 s default is Apple's documented value, not run on a device
- **2026-12-28 17:10 · Kinan** — bughunt: change: integration_test/utils/fluffy_chat_tester.dart:251 - class: native http clients are never closed; client.httpClient is the SDK's FixedTimeoutHttpClient, which inherits BaseClient.close() {} and does not pass it on, so this line does nothing. Also notification_background_handler.dart:127, which closes no http client: each background action leaves a Cronet engine behind in a process that lives on. ran: throwaway test, close() on client.httpClient, inner client not closed (Expected true, Actual false); the engine leak itself is read, not measured
- **2026-12-28 17:10 · Kinan** — hunt report: 3 findings, all change, 2 of them blockers, 0 pre-existing, as notes on YWNN0E | the Dart and platform diff was read in full, but only the files named in the closing line were read whole or nearly whole | not checked: any device or native build (Cronet, NSURLSession, audio routes, gradle substitution, R8), CI workflows by running them, .arb texts beyond a search for FluffyChat names and links, pubspec.lock line by line
- **2026-12-28 17:10 · Kinan** — bughunt: done at b0b99601b - 3 findings (3 change, 0 pre-existing) in 9 modules, first hunt; concurrency, error paths, input, permissions checked; files: lib/utils/notifications/notification_background_handler.dart lib/utils/custom_http_client.dart lib/utils/custom_http_client_native.dart lib/utils/custom_http_client_stub.dart lib/widgets/back_gesture_page.dart lib/widgets/layouts/two_column_layout.dart lib/pages/settings/settings.dart lib/utils/spoiler_extension.dart android/build.gradle.kts android/app/build.gradle.kts android/app/src/main/res/xml/network_security_config.xml
- **2026-12-28 17:14 · Kinan** — Criterion 5 is open again: the full run on 1d86a68e3 is older than the bug hunt fixes in lib/. It runs again on the head that ships, after the hunter's second look, and the proof then names that commit.
- **2026-12-28 17:15 · Kinan** — For review-gaps: only a device can confirm the iOS/macOS request timeout (lib/utils/custom_http_client_native.dart, timeoutIntervalForRequest = 30 min instead of Apple's 60 s). No test covers it. Check: join a large federated room on an iPhone or Mac; it must not show an error after 60 s while the server still works.
- **2026-12-28 17:18 · Kinan** — waiting: bug hunt second look on 115545ce0 since 18:18
- **2026-12-28 17:26 · Kinan** — bughunt: change: blocker: lib/utils/notifications/notification_background_handler.dart:151 - class: the 1 minute limit does not stop the action, and dispose() then sets the SDK's encryption to null under it, so a send that is retried afterwards goes out unencrypted (matrix 21 room.dart:1282: mustEncrypt = encrypted && client.encryptionEnabled); example: reply from a notification in an encrypted room, sendTimelineEventTimeout 120 (allowed 5 to 120, default 15), sends fail for 63 s and the first sync still hangs, so the http client cannot close: the reply text is sent as plain m.room.message. With the default of 15 s, or without a hanging request, it did not happen. ran: throwaway test on 115545ce0, plaintext request recorded at 63 s
- **2026-12-28 17:26 · Kinan** — hunt report: 1 new finding, change, blocker, as a note on YWNN0E; earlier findings: 1 closed (three overlapping actions on one file pass), 2 closed by reading, 3 closed (close reaches the inner client) | read as a diff since b0b99601b: all 6 changed files | not checked: any device, real Cronet or NSURLSession close, the integration tests
- **2026-12-28 17:26 · Kinan** — bughunt: done at 115545ce0 - 1 finding (1 change, 0 pre-existing) in 6 files, follow-up hunt; concurrency, error paths, input, permissions checked; files: lib/utils/notifications/notification_background_handler.dart lib/utils/custom_http_client.dart lib/utils/custom_http_client_native.dart lib/utils/custom_http_client_stub.dart lib/widgets/back_gesture_page.dart lib/widgets/layouts/two_column_layout.dart lib/pages/settings/settings.dart lib/utils/spoiler_extension.dart android/build.gradle.kts android/app/build.gradle.kts android/app/src/main/res/xml/network_security_config.xml integration_test/utils/fluffy_chat_tester.dart test/background_client_init_test.dart test/custom_http_client_test.dart
- **2026-12-28 17:27 · Kinan** — Hunter's second look at 115545ce0: the three findings are closed, one new blocker from the fix itself (a retried reply could go out unencrypted after the 1 minute limit). Fixed in 0211a6211: CustomHttpClient.close swaps in a client that refuses every request, before dispose() drops the encryption. Tests: custom_http_client_test, background_client_init_test. waiting: hunter's third look at 0211a6211 since 18:27
- **2026-12-28 17:35 · Kinan** — bughunt: change: lib/utils/notifications/notification_background_handler.dart:153 - class: the 1 minute limit ignores a longer sendTimelineEventTimeout (allowed 5 to 120, default 15), so a notification reply that main would still have delivered is dropped without a message to the user; example: setting 120, server back after 63 s: the reply is not sent. Not marked a blocker: only with a setting raised to about 60 s or more. ran: throwaway test on 0211a6211, no send request after the 60 s limit
- **2026-12-28 17:35 · Kinan** — bughunt: pre-existing: lib/utils/notifications/notification_background_handler.dart:256 - class: a notification reply that cannot be sent within sendTimelineEventTimeout is lost without any notice; sendTextEvent returns null instead of throwing, displayPendingEvent is false, and the result is ignored; example: app not running, phone offline for more than 15 s. blame: 9c260313c (2025-10-09, before the ticket). ran: throwaway test on 115545ce0 with the default 15 s, the action ends without an error and nothing is sent
- **2026-12-28 17:36 · Kinan** — hunt report: the plain text finding is closed; 2 new findings, 1 change (not a blocker), 1 pre-existing, as notes on YWNN0E. The earlier plain text test had a flaw (its room was not registered with the client); the corrected test leaks on 115545ce0 and not on 0211a6211, a normal reply goes out encrypted on both | read as a diff since 115545ce0: 5 changed files | not checked: any device, real Cronet or NSURLSession, the integration tests
- **2026-12-28 17:36 · Kinan** — bughunt: done at 0211a6211 - 2 findings (1 change, 1 pre-existing) in 5 files, follow-up hunt; concurrency, error paths, input, permissions checked; files: lib/utils/notifications/notification_background_handler.dart lib/utils/custom_http_client.dart lib/utils/custom_http_client_native.dart lib/utils/custom_http_client_stub.dart lib/widgets/back_gesture_page.dart lib/widgets/layouts/two_column_layout.dart lib/pages/settings/settings.dart lib/utils/spoiler_extension.dart android/build.gradle.kts android/app/build.gradle.kts android/app/src/main/res/xml/network_security_config.xml integration_test/utils/fluffy_chat_tester.dart test/background_client_init_test.dart test/custom_http_client_test.dart
- **2026-12-28 17:37 · Kinan** — Hunter's third look: plain text finding closed, limit now follows sendTimelineEventTimeout (7f604db1f), older reply loss filed as its own ticket. waiting: full flutter test on 7f604db1f and the fresh review (opus agent) since 18:37
- **2026-12-28 17:37 · Kinan** — C0PBHH (backlog, startup does not wait for the background isolate) looks at least partly covered by this merge: main waits up to 30 s and background actions are queued. A person should check it against the merged code.
- **2026-12-28 17:45 · Kinan** — review: done at 7f604db1f
- **2026-12-28 17:50 · Kinan** — bughunt: change: lib/utils/notifications/notification_background_handler.dart:154 - class: a stored sendTimelineEventTimeout of -60 or less makes the action limit zero or negative, so every background notification action is cut off at once; the 5 to 120 range check in setting_keys.dart:372 applies only to the web config.json, not to MDM or the config viewer, which accept any integer; example: -60 ends in TimeoutException. Not a blocker: nobody sets a negative timeout by accident, and 0, -1, a text value and the largest integer all work. ran: throwaway test on 7f604db1f
- **2026-12-28 17:50 · Kinan** — hunt report: 1 finding, change, not a blocker, as a note on YWNN0E; the earlier finding on the 1 minute limit is closed by reading: the limit is now one minute longer than the send timeout. AppSettings is initialised before the line runs, because create() awaits AppSettings.init(); without init the getter returns the default 15 (ran). Correction to earlier notes: the range 5 to 120 holds only for the web config.json | read as a diff since 0211a6211: 1 changed file, and setting_keys.dart for the getter | not checked: any device, the 63 s reproduction was not repeated on this commit
- **2026-12-28 17:50 · Kinan** — bughunt: done at 7f604db1f - 1 finding (1 change, 0 pre-existing) in 1 file, follow-up hunt; concurrency, error paths, input, permissions checked; files: lib/utils/notifications/notification_background_handler.dart lib/utils/custom_http_client.dart lib/utils/custom_http_client_native.dart lib/utils/custom_http_client_stub.dart lib/widgets/back_gesture_page.dart lib/widgets/layouts/two_column_layout.dart lib/pages/settings/settings.dart lib/utils/spoiler_extension.dart android/build.gradle.kts android/app/build.gradle.kts android/app/src/main/res/xml/network_security_config.xml integration_test/utils/fluffy_chat_tester.dart test/background_client_init_test.dart test/custom_http_client_test.dart
- **2026-12-28 18:24 · Kinan** — report: upstream 749ad2af9 merged, plus five commits on top; head 073a1f62c also contains main of 19:07 (PRs 46, 49, 50, 51, 52) and its files are identical to 7f604db1f, where the full flutter test passed (6079, 0 failed) and every lint gate is green | lane done, moved there at 19:07 by someone other than this worker; review by a fresh opus agent, four hunts by one opus agent | open: pull request with 'Create a merge commit', CI builds, device checks from review-check (step 1 now shows 073a1f62c), Android connect limit, 9HKS4F, C0PBHH
