---
id: 01MA7KEDD3BF7BSQDZYEP7TRX4
title: "Merge upstream FluffyChat 38b86d00a (issue #30)"
status: backlog
ready: false
creator: Kinan
goal: "origin/main contains upstream krille-chan/fluffychat commits up to 38b86d00a, so the upstream-monitor bot closes issue #30."
context: "Issue #30 (upstream-sync bot) reports 3 upstream commits missing from main: e5cd0ac22 (group creation UX: publicGroup bool becomes CreateRoomPreset, arbs drop groupIsPublic/spaceIsPublic, add groupNameHint), fb1bf9646 (reactions: ignore taps while sending, Sending tooltip, integration test waits for it), 38b86d00a (macos release only to internal on rc tags). None are cherry-picked. Dry-run merge-tree gives 8 conflicts: lib/pages/chat/events/message_reactions.dart, lib/pages/new_group/new_group.dart, new_group_view.dart (Odango redesigned, port logic by hand), intl_en.arb, intl_de.arb, ios+macos fastlane/Fastfile, .github/workflows/release.yaml (trivial/keep ours). Method per docs/UPSTREAM.md section 5: merge commit on branch upstream-sync/2026-12-19, PR must be merged with Create a merge commit, never squash, or the monitor reports the commits again. Do not close #30 by hand."
definition-of-done: upstream/main (38b86d00a) is an ancestor of the branch after a merge commit
tags:
  - upstream-sync
blocked-by: []
related: []
commits: []
created-at: 2026-12-19T16:51:29Z
updated-at: 2026-12-19T18:36:41Z
assignee: Kinan
updated-by: Kinan
claimed-by: DZQ75T-922491
claimed-at: 2026-12-19T16:51:43Z
---

# Merge upstream FluffyChat 38b86d00a (issue #30)

## Definition of Done

- [ ] upstream/main (38b86d00a) is an ancestor of the branch after a merge commit
- [ ] message_reactions.dart ignores taps on a reaction still sending and shows a Sending tooltip while sending
- [ ] new_group uses CreateRoomPreset with setCreateRoomPreset; groupIsPublic and spaceIsPublic no longer referenced in lib/
- [ ] intl_en.arb keeps pdfCouldNotBeOpened and groupNameHint, drops groupIsPublic and spaceIsPublic
- [ ] CI lint gate, flutter test and PR checks are green

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-19 16:58 · Kinan** — PR #43 https://github.com/kinan9011/odango/pull/43. Kept Odango new_group switch UI and reactions cancel-pending behaviour; upstream radio list/ignore-while-sending not ported. DoD 2,3 as written (ignore taps while sending, CreateRoomPreset) do NOT match what was done, so they are not ticked: person decides whether to rewrite them or accept.
- **2026-12-19 18:36 · Kinan** — PR #43 CI green after fix: first run failed 2 RTL goldens (new_group, new_space) because non-English arbs lost groupIsPublic/spaceIsPublic; restored all arbs to main state. Merge with 'Create a merge commit'.
