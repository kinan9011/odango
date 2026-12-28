---
id: 01MAYKPP11DDASP4R0AHYWNN0E
title: "Merge upstream FluffyChat 749ad2af9 (issue #47)"
status: in-progress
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
commits: []
created-at: 2026-12-28T15:18:32Z
updated-at: 2026-12-28T16:28:42Z
updated-by: Kinan
claimed-by: DZQ75T-3034139
claimed-at: 2026-12-28T16:08:42Z
---

# Merge upstream FluffyChat 749ad2af9 (issue #47)

## Definition of Done

- [ ] 749ad2af9 is an ancestor of the branch through a merge commit
- [ ] A note lists each non-translation, non-dependency upstream commit as taken, adapted or not taken, with the reason for every one not taken
- [ ] Odango name, app ids, URL schemes, logos, store texts and redesigned pages are unchanged; test/odango_rename_guard_test.dart passes unmodified
- [ ] No translation of a key used in lib/ that main has is lost in any .arb file (checked by a script comparing main and the branch, result in a note)
- [ ] The CI lint gate from CLAUDE.md passes locally and flutter test passes; every changed golden was looked at and is explained in a note
- [ ] The branch is pushed

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-28 16:09 · Kinan** — worker: no open decisions. Merge base 38b86d00a, start commit 4b6ea9bc8 (PR 49 fix), target exactly 749ad2af9 (208 non-merge commits). Conflicts follow docs/UPSTREAM.md section 7.
- **2026-12-28 16:28 · Kinan** — waiting: full flutter test on 1d86a68e3 since 17:28
