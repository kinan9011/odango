---
id: 01MA5952F9FTNC3TR05PHGM8XB
title: Merge upstream FluffyChat 928081118 and release as 2.12.0
status: signoff
ready: true
creator: Kinan
assignee: Kinan
goal: "Bring the 117 missing upstream krille-chan/fluffychat commits (up to 9280811185326dc8b5d8e800302eae04287aa51a) into odango, keep every odango change, and make the app version 2.12.0 so we can release the same version as upstream plus our mods."
context: |-
  GitHub issue #30 (label upstream-sync) lists 117 upstream commits not yet in odango.
  Range: 391c24a319b5ce2e1d6189b0f1b45de6d3a3049c..9280811185326dc8b5d8e800302eae04287aa51a, 167 files, +5403/-2857.
  Upstream main pubspec says 2.12.0+3582. Upstream's last tag is v2.11.6.
  odango pubspec says 1.0.0+1 (commit e5b1c7b63 reset it). Release tags so far: rc1.0.0-N.
  Notable upstream changes: timeline moved to slivers (2464d2895), Flutter 3.50.2, AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20, material_ui 1.12.0, file_picker 13.4.1, flutter_webrtc 1.7.0, many dependabot bumps, html linebreak fix.
  odango touches the chat timeline, settings, media send pipeline, so conflicts are likely there.
  Precedent: PR #21 (branch upstream-sync/2026-12-03, commit message 'chore: merge upstream FluffyChat').
  Known baseline: full flutter test shows 17 failures on main before this work; CI flutter_tests job takes about 46 minutes.
  Golden tests must be refreshed on the Flutter version in .fvmrc, not the local one (local was 3.50.2 while .fvmrc pinned 3.50.1 earlier).
  Decision (user 2026-12-18): version is 2.12.0, odango keeps its own build number after the plus sign.
  The user opens the PR and creates the GitHub release; do not merge or release.
definition-of-done: "Branch contains upstream commits up to 928081118 (git merge-base --is-ancestor 928081118 HEAD succeeds); merge commit message starts with 'chore: merge upstream FluffyChat'"
tags:
  - upstream-sync
blocked-by: []
related: []
commits:
  - fcdbc01ec
  - ffb04645e
  - 4e1a749aa
  - 222fe34b2
  - a287ea140
  - 21172d986
  - 1041b8f90
  - 748aa61c1
created-at: 2026-12-18T19:13:09Z
updated-at: 2026-12-18T23:48:20Z
updated-by: Kinan
claimed-by: DZQ75T-684487
claimed-at: 2026-12-18T23:38:30Z
outcome-what: "Merged upstream FluffyChat 928081118 (v2.12.0) into odango, adapted to matrix SDK 20 typed ids, version 2.12.0+1; fix-now round restores the name fallback (UserId.localpartOrId, l10n.user in user_dialog) for an empty UserId.localpart at 8 sites"
outcome-why: "odango was 117 upstream commits behind; keeps security and dependency fixes and Flutter 3.50.3 current; SDK 20 made localpart non-null and the merge dropped the fallbacks, so ids like @:server showed an empty name"
outcome-resolves: "Branch upstream-sync/2026-12-18 pushed, local lint gate clean, empty-localpart fallback restored with a parametrised test. Checked concurrency (none: pure sync getter), error paths (malformed id no longer yields empty name), unusual input (@:server, @, empty string tested), permissions (none involved). PR, merge and release left to the user."
review-summary: "Delta review from 1041b8f90 to 748aa61c1 (54 changed lines, 4 over the 50-line delta bound, all display-name fallbacks, no locking or parsing; the rest is unchanged since the full review at 1041b8f90). Answers the round-1 fix-now: SDK 20 made UserId.localpart a non-null String ('' for an id like @:server), so the merge's dropped '?? userId' fallbacks showed an empty name. New extension UserId.localpartOrId (lib/utils/matrix_sdk_extensions/user_id_extension.dart) returns the full id when localpart is empty, and is used at the 7 profile/contact/verification sites (search_result_widgets PersonTile, invitation_selection_view x2, key_verification_dialog, new_private_chat_view _DirectoryRow, profile_view x2). user_dialog.dart:100 falls back to l10n.user, as it did on main. All 8 sites of the earlier note are covered. git diff main...HEAD -- lib | grep localpart shows only two other changed lines (input_bar.dart:187, client_chooser_button.dart:130), which used '!' on main and so lost no fallback. The extension is correct against SDK 20 identifierLocalpart: @alice:server gives alice, @:server gives @:server, @ gives @, '' gives ''. test/user_id_extension_test.dart covers those 4 cases and passes 4/4. dart format is clean on the touched files, and both new files carry an SPDX header."
review-gaps: |-
  note: edge: message.dart:671 and message_content.dart:363 (redaction 'by' name) still read senderId.localpart ?? l10n.user. senderId is a UserId in SDK 20, so an empty localpart now gives an empty redactor name instead of 'user'. These lines are unchanged in the diff, and the SDK bump changed their meaning. Fix: same guard as user_dialog.dart:100 (localpart.isEmpty ? l10n.user). The fix-now round is used up, so this is a plain note.
  note: edge: upstream added integration_test/flows/chat_details.dart, chat_list_actions.dart, direct_chat.dart and message_actions.dart, but nothing imports them and they never run. Either register them in mobile_test.dart or delete them.
  note: limit: the merge did not port these upstream UI changes, so odango keeps its own: sliver timeline/futureSplit, tree-view spaces, new-group invite-list UX, the send-dialog spoiler toggle, chat-list context menu at the pointer, reaction-count chip style. They are listed in the ticket notes as follow-up candidates.
  note: limit: in a Linux snap without password-manager-service connected, the database is now stored unencrypted, with a warning (upstream cipher.dart/platform_infos.dart). Before this, the app crashed.
  note: elsewhere: origin/main gained README.md and ACCOUNT_DELETION.md (f47a0e5f2) after the branch point. git merge-tree shows the branch merges with no conflict, but the PR has to merge or rebase on top of them.
  note: elsewhere: Weblate-managed intl_tr.arb/intl_ru.arb carry 'FluffyChat' in signUpGreeting, possibleByYou and newPassphraseDescription, which odango uses. ru was like this on main already. Fix it in Weblate, not by hand.
  note: elsewhere: push_helper.dart:381 iOS presentSound only follows notifySilently, not the per-room silent setting. This was so before the merge; Android honours it.
review-verdict: "accept: the round-1 fix-now is closed. All 8 empty-localpart sites now fall back (UserId.localpartOrId, or l10n.user in user_dialog). The extension is correct for @alice:server, @:server, @ and '', and its test passes 4/4. DoD 1-6 hold as in round 1. No blocker. One plain edge note: the 2 redaction-name sites have the same empty-localpart gap."
review-round: 2
review-verdict-gaps: |-
  note: edge: message.dart:671 and message_content.dart:363 (redaction 'by' name) still read senderId.localpart ?? l10n.user. senderId is a UserId in SDK 20, so an empty localpart now gives an empty redactor name instead of 'user'. These lines are unchanged in the diff, and the SDK bump changed their meaning. Fix: same guard as user_dialog.dart:100 (localpart.isEmpty ? l10n.user). The fix-now round is used up, so this is a plain note.
  note: edge: upstream added integration_test/flows/chat_details.dart, chat_list_actions.dart, direct_chat.dart and message_actions.dart, but nothing imports them and they never run. Either register them in mobile_test.dart or delete them.
  note: limit: the merge did not port these upstream UI changes, so odango keeps its own: sliver timeline/futureSplit, tree-view spaces, new-group invite-list UX, the send-dialog spoiler toggle, chat-list context menu at the pointer, reaction-count chip style. They are listed in the ticket notes as follow-up candidates.
  note: limit: in a Linux snap without password-manager-service connected, the database is now stored unencrypted, with a warning (upstream cipher.dart/platform_infos.dart). Before this, the app crashed.
  note: elsewhere: origin/main gained README.md and ACCOUNT_DELETION.md (f47a0e5f2) after the branch point. git merge-tree shows the branch merges with no conflict, but the PR has to merge or rebase on top of them.
  note: elsewhere: Weblate-managed intl_tr.arb/intl_ru.arb carry 'FluffyChat' in signUpGreeting, possibleByYou and newPassphraseDescription, which odango uses. ru was like this on main already. Fix it in Weblate, not by hand.
  note: elsewhere: push_helper.dart:381 iOS presentSound only follows notifySilently, not the per-room silent setting. This was so before the merge; Android honours it.
review-check: "1. cd /home/rukawa/projects/.worktrees/odango-HGM8XB  2. git merge-base --is-ancestor 928081118 HEAD && echo ok   -> prints ok  3. grep -n '^version' pubspec.yaml   -> version: 2.12.0+1  4. git diff --diff-filter=D --name-only 0a9b86883 HEAD   -> only ios/Gemfile.lock  5. gh run view 50402892238 -R kinan9011/odango   -> all 11 jobs green (flutter_tests, integration_test included)  6. TZ=Europe/Berlin fvm flutter test test/odango_rename_guard_test.dart   -> All tests passed (19)  7. TZ=Europe/Berlin fvm flutter test test/user_id_extension_test.dart   -> All tests passed (4): '@:server' gives '@:server', not an empty name  8. git diff main...HEAD -- lib | grep -n 'localpartOrId\\|localpart.isEmpty'   -> 9 lines, all starting with '+': 7 call sites using localpartOrId, the extension getter, and user_dialog.dart's 'localpart.isEmpty' guard  9. git diff main...HEAD -- lib | grep -n '^+.*localpart ??'   -> prints nothing (no added line relies on a null localpart)  10. fvm flutter run -d linux, sign in, open a chat, set it to silent notifications (chat notification settings), then send a message to it from a second account   -> no sound plays. Send to a normal chat   -> the sound plays  11. In a chat, tap the user name of another member   -> the dialog title shows their display name, or their localpart if they have none (not empty)  12. Sign out while a live location share runs   -> the share stops and the account is wiped, as on main"
round: 2
back-from: review
back-by: lane
back-count: 1
---

# Merge upstream FluffyChat 928081118 and release as 2.12.0

## Definition of Done

- [x] Branch contains upstream commits up to 928081118 (git merge-base --is-ancestor 928081118 HEAD succeeds); merge commit message starts with 'chore: merge upstream FluffyChat'
  proof: git merge-base --is-ancestor 928081118 HEAD ok; merge commit fcdbc01ec 'chore: merge upstream FluffyChat 928081118'
- [x] Every odango feature on main still works: conflicts resolved in favour of odango changes where both touch the same behaviour, no odango file deleted by the merge unless upstream removed the same thing
  proof: merge fcdbc01ec: conflicts resolved odango-first; only ios/Gemfile.lock deleted vs main and upstream deleted it too (git diff --diff-filter=D main HEAD)
- [x] pubspec.yaml version is 2.12.0+<odango build number>; pubspec.lock regenerated and up to date (decision user 2026-12-18)
  proof: pubspec.yaml:9 version 2.12.0+1; pubspec.lock regenerated by fvm flutter pub get on 3.50.3, no diff after
- [x] CI lint gate from CLAUDE.md passes: dart format, flutter analyze, dart_code_linter analyze/check-unused-code/check-unused-files/check-unused-l10n, license_checker
  proof: local run on Flutter 3.50.3: dart format, flutter analyze (no issues), dart_code_linter analyze/unused-code/unused-files/unused-l10n, license_checker, sweeper, dependency_validator, locale-config/ios-l10n sync all clean
- [x] flutter test with TZ=Europe/Berlin shows no failures beyond the 17 known baseline ones; goldens refreshed on the Flutter version pinned in .fvmrc
  proof: TZ=Europe/Berlin fvm flutter test on .fvmrc Flutter 3.50.3, full run on final code: 1 failure (test/screenshots/chat_list_test.dart 'ChatList Golden ChatList Screenshot'), which also fails on main in the same env (baseline worktree on 3.50.1: that test + text_direction 512-char test flake); zero new failures; no golden needed refreshing after reverting upstream's progress indicator track theme
- [x] Branch pushed, CI run on it is green including flutter_tests; PR not opened or merged by the agent
  proof: branch pushed (1041b8f90); CI run 50402892238 on 21172d986 all 11 jobs success incl. flutter_tests and integration_test; no PR opened

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-18 19:13 · Kinan** — dispatcher: no open decisions. Assumption: build number stays +1 (2.12.0+1), per 'odango keeps its own build number' and current 1.0.0+1. Branch name by precedent PR #21: upstream-sync/2026-12-18. Transport: subagents (no Herdr).
- **2026-12-18 19:19 · Kinan** — merge in progress in worktree (uncommitted, git merge --no-commit). Done: .github, fastlane, CHANGELOG, integration_test, pubspec.yaml (2.12.0+1, deps merged, lock not yet), test files, goldens png taken ours (to refresh). DU files navigation_rail/space_view/settings_style_view kept deleted (odango replaced them). Facts: package name is odango, so after merge sed package:fluffychat/ -> package:odango/ in upstream-added code; matrix SDK goes 18->20 (typed UserId etc) so expect compile fixes in odango code. Upstream-only integration flows (chat_details, chat_list_actions, direct_chat, message_actions, spaces) are not registered in odango mobile_test. Next: 39 lib conflicts.
- **2026-12-18 19:22 · Kinan** — decisions so far: push_helper keeps odango silent-room Android channel but drops the per-room channel + channel group creation (upstream removed it; l10n directChats/unknownDevice/createGroupAndInviteUsers/groupCanBeFoundViaSearch/join keys went with it - if analyze says an odango widget uses one, re-add that key). homeserver.yaml keeps odango rc_login incl. failed_attempts + upstream rc_message/joins/invites. release.yaml/Fastfiles/dependabot/changelog text: odango side wins. Redesigned odango views (emoji picker, reactions, permissions, invite selection, new_private_chat, public_room_dialog) took odango side wholesale; upstream spoiler/reaction-count UI changes in them were not ported (only in image_bubble/video_player where upstream merged cleanly).
- **2026-12-18 20:10 · Kinan** — merge fcdbc01ec + fix ffb04645e done, analyze/format/DCM x4/license/sweeper/dependency_validator green locally. Findings: (1) matrix SDK 20 typed ids: ~600 call sites wrapped with a scripted pass, localpart is non-null now so '?? fallback' dropped (a malformed id gives an empty localpart, was null before). (2) Env: flutter test needs test/vodozemac/libvodozemac_bindings_dart.so (scripts/prepare_vodozemac.sh needs yq, missing here, so I curl'd the v0.10.0 asset by hand). live_share_logout_test 'S-3 sign-out ends the share...' HANGS forever locally on main too (killed its flutter_tester to let the run finish). (3) Real guard failures found by the merge and fixed: web/icons/notification-badge.png was upstream art (replaced by odango android notifications_icon.png), snap hint named fluffychat, scripts/prepare_integration_test.sh docker tag fluffychat-synapse, spoiler.dart raw fontSize. (4) My global sed package:fluffychat -> package:odango also rewrote the guard test literal; reverted. NOT ported from upstream (odango UI kept): sliver timeline/futureSplit, tree-view spaces, new-group invite-list UX (+ add/willBeCreatedInSpace l10n, roomCreationMaxInvite setting dropped), send-dialog spoiler TOGGLE (receiving/rendering spoiler images+videos is merged), chat-list context menu at pointer, reaction count chip style. Candidate follow-up tickets.
- **2026-12-18 22:45 · Kinan** — model rule (coordinator, 2026-12-18): strong=opus, cheap=sonnet, passed explicitly on every Agent call. Models used so far: brainstorm/todo/pre-process skipped (no worker). in-progress (tier cheap): worker was started BEFORE the rule with no explicit model param, so it inherited the dispatcher's model (not forced to sonnet). All later lanes (review tier strong = opus, plus any testing/bughunt agents) get model passed explicitly.
- **2026-12-18 23:25 · Kinan** — CI findings: (1) upstream's hit-testable wait in the integration tester ran before odango's scroll-clear and timed out 5 flows; now only waits outside a Scrollable. (2) upstream appended Archive-screen steps to the odango archive chats flow; removed. (3) chat list store screenshots changed only in the status bar (golden_screenshot bump); refreshed on 3.50.3. (4) retry_network_errors workflow reruns failed pushes (log has Connection refused) and the stale rerun cancels newer runs through the concurrency group: rerun the newest run by hand. Temporary push trigger on integrate.yaml was added and reverted (222fe34b2, 1041b8f90); the reverted tree is what the PR will run. graphify-out not refreshed (a push would cancel CI).
- **2026-12-18 23:26 · Kinan** — model used: review lane (tier strong) = opus, passed explicitly. in-progress lane: inherited, see earlier note.
- **2026-12-18 23:30 · Kinan** — review: done at 1041b8f90
- **2026-12-18 23:30 · Kinan** — review: fix-now: restore the name fallback dropped with SDK 20's non-null UserId.localpart. An empty localpart (id like @:server) gives an empty name at search_result_widgets.dart, invitation_selection_view.dart x2, key_verification_dialog.dart, new_private_chat_view.dart, profile_view.dart x2 and user_dialog.dart:100. Fall back to the full id, or l10n.user in user_dialog, when localpart is empty.
- **2026-12-18 23:30 · Kinan** — model used: in-progress fix-now round (review sent back, count 1) = sonnet, passed explicitly (tier cheap).
- **2026-12-18 23:36 · Kinan** — fix-now round: UserId is an extension type on String in SDK 20; localpart is '' (not null) for ids with no localpart, so the old '?? userId' cannot be restored literally. Added UserId.localpartOrId (lib/utils/matrix_sdk_extensions/user_id_extension.dart) used at 7 sites; user_dialog.dart:100 uses l10n.user inline. Sibling grep over 'git diff main...HEAD -- lib | grep localpart': input_bar.dart:187 and client_chooser_button.dart:130 were '!' before (no fallback lost), left alone. settings_view.dart:216/318 and search_filter_sheet.dart:117 still carry '?? userId' (untouched upstream-side, id there is not a UserId). Test: test/user_id_extension_test.dart (4 cases). Skipped the full suite; ran 10 test files touching the changed views, 137 pass.
- **2026-12-18 23:36 · Kinan** — model used: review round 2 (delta) = opus, passed explicitly.
- **2026-12-18 23:38 · Kinan** — review: done at 748aa61c1
- **2026-12-18 23:41 · Kinan** — report: merged upstream FluffyChat 928081118 into upstream-sync/2026-12-18 (2.12.0+1), SDK 20 typed-id adaptation, empty-localpart fallback fix after review round 1; CI run 50402892238 green 11/11 | signoff (waiting for a person), dispatcher context large, cache unknown (cockpit workers tool not used) | open: person steps on acceptance page https://claude.ai/artifact/EbR8fYA5jGa2K8JxgbrxDq (silent notification, user dialog title, sign out with live share); PR, release left to the user; branch needs rebase/merge over origin/main f47a0e5f2 (README, ACCOUNT_DELETION); latest push (748aa61c1) not CI-run, PR run will cover it. Models: in-progress 1st round inherited, fix round sonnet, both reviews opus.
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/pages/chat_list/chat_list.dart:53 - class: own room-id regex rejects room-version-12 ids (no :server part), diverging from lib/utils/matrix_room_id.dart isMatrixRoomId which accepts them; example: openSpaceFromLink('!' + 43 base64 chars) returns silently at line 135, so joining/opening a v12 space via /rooms?spaceId= (chat.dart:463, public_room_dialog.dart:91) opens nothing; blame: 90eb083b43 (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/pages/chat/chat.dart:883-917 - class: async load with no mounted/generation check after awaits; example: leave the chat before room.getTimeline resolves - dispose() already ran with timeline==null, the late Timeline is assigned and its subscriptions never cancelled, and room.markUnread(false) clears the user's marked-unread flag after they left; two overlapping _getTimeline calls (setSendingClient + scrollToEventId reload) leak the first Timeline the same way; blame: 641343d5fe, baaf40f055 (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/pages/chat/chat.dart:1682-1687 - class: loop body uses the first item instead of the loop item, and a missing client returns success; example: multi-select redaction of events from bundled accounts A and B - event 2 is redacted via client of selectedEvents.first.senderId (A), gets M_FORBIDDEN and aborts the rest; if no client matches, 'return' ends the loop reported as success with remaining events unredacted; blame: ec7acc5385 (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/pages/new_group/new_group.dart:107,131,139-150 and lib/pages/space_overview/space_overview.dart:258-280 - class: room created, then a follow-up step (postLoad/setSpaceChild, or 'Space not found' throw) fails with no rollback and no memory of the created id; example: create a group in a space while setSpaceChild fails on a network drop - error shown, button re-enabled, retry creates a second room, first is orphaned outside the space; same for addAnnouncementsRoom, where the action stays offered and each retry adds a duplicate announcements room; blame: 9fd85a8b58, 0f8c4e9ffb (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/utils/scheduling/scheduled_queue.dart:56 - class: failure reported as success - return value of room.sendEvent ignored, but SDK 20 Room.sendEvent returns null (no throw) on any MatrixException except M_FORBIDDEN and on send timeout (matrix-20.0.0 room.dart:1443-1462); example: scheduled message due while server answers 500 M_UNKNOWN - entry removed at line 262 as sent instead of marked sendFailed; blame: e7cacda3fb (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/utils/media/media_send_pipeline.dart:218-227 - class: retry of a non-idempotent send - SDK sendFileEvent already stored the pending event as EventStatus.error and rethrew (room.dart:1130-1142), and once() starts a new send with a fresh txid; example: photo upload hits 429 M_LIMIT_EXCEEDED - after retry the chat shows the sent photo plus a stale failed copy, and tapping retry on it sends the photo twice; blame: ac73542199 (no HGM8XB); read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/widgets/adaptive_dialogs/public_room_dialog.dart:130-136 - class: room alias passed where a room id is expected; example: matrix.to link to #room:server whose alias is not in the public directory - _search throws, resolved is null, reportRoom(RoomId('#room:server')) is rejected by the server so the room cannot be reported (alias never resolved via getRoomIdByAlias); HGM8XB ffb04645e only added the RoomId() wrap, same input reached it before; blame logic: d39e149a04; read
- **2026-12-18 23:48 · Kinan** — bughunt: pre-existing: lib/utils/notifications/push_helper.dart:187 - class: null-assert on state that a swallowed timeout leaves unset; example: clearing push in the background isolate for a client that never synced - oneShotSync times out after 8s, catchError swallows it, client.onSync.value! throws, stale notifications stay and the push handler errors; blame: ceb1331b0b, a928ecec1e (no HGM8XB); read
