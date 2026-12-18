---
id: 01MA5952F9FTNC3TR05PHGM8XB
title: Merge upstream FluffyChat 928081118 and release as 2.12.0
status: in-progress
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
commits: []
created-at: 2026-12-18T19:13:09Z
updated-at: 2026-12-18T19:26:13Z
updated-by: Kinan
claimed-by: DZQ75T-83620
claimed-at: 2026-12-18T19:13:40Z
---

# Merge upstream FluffyChat 928081118 and release as 2.12.0

## Definition of Done

- [x] Branch contains upstream commits up to 928081118 (git merge-base --is-ancestor 928081118 HEAD succeeds); merge commit message starts with 'chore: merge upstream FluffyChat'
  proof: git merge-base --is-ancestor 928081118 HEAD ok; merge commit fcdbc01ec 'chore: merge upstream FluffyChat 928081118'
- [ ] Every odango feature on main still works: conflicts resolved in favour of odango changes where both touch the same behaviour, no odango file deleted by the merge unless upstream removed the same thing
- [ ] pubspec.yaml version is 2.12.0+<odango build number>; pubspec.lock regenerated and up to date (decision user 2026-12-18)
- [ ] CI lint gate from CLAUDE.md passes: dart format, flutter analyze, dart_code_linter analyze/check-unused-code/check-unused-files/check-unused-l10n, license_checker
- [ ] flutter test with TZ=Europe/Berlin shows no failures beyond the 17 known baseline ones; goldens refreshed on the Flutter version pinned in .fvmrc
- [ ] Branch pushed, CI run on it is green including flutter_tests; PR not opened or merged by the agent

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-18 19:13 · Kinan** — dispatcher: no open decisions. Assumption: build number stays +1 (2.12.0+1), per 'odango keeps its own build number' and current 1.0.0+1. Branch name by precedent PR #21: upstream-sync/2026-12-18. Transport: subagents (no Herdr).
- **2026-12-18 19:19 · Kinan** — merge in progress in worktree (uncommitted, git merge --no-commit). Done: .github, fastlane, CHANGELOG, integration_test, pubspec.yaml (2.12.0+1, deps merged, lock not yet), test files, goldens png taken ours (to refresh). DU files navigation_rail/space_view/settings_style_view kept deleted (odango replaced them). Facts: package name is odango, so after merge sed package:fluffychat/ -> package:odango/ in upstream-added code; matrix SDK goes 18->20 (typed UserId etc) so expect compile fixes in odango code. Upstream-only integration flows (chat_details, chat_list_actions, direct_chat, message_actions, spaces) are not registered in odango mobile_test. Next: 39 lib conflicts.
- **2026-12-18 19:22 · Kinan** — decisions so far: push_helper keeps odango silent-room Android channel but drops the per-room channel + channel group creation (upstream removed it; l10n directChats/unknownDevice/createGroupAndInviteUsers/groupCanBeFoundViaSearch/join keys went with it - if analyze says an odango widget uses one, re-add that key). homeserver.yaml keeps odango rc_login incl. failed_attempts + upstream rc_message/joins/invites. release.yaml/Fastfiles/dependabot/changelog text: odango side wins. Redesigned odango views (emoji picker, reactions, permissions, invite selection, new_private_chat, public_room_dialog) took odango side wholesale; upstream spoiler/reaction-count UI changes in them were not ported (only in image_bubble/video_player where upstream merged cleanly).
