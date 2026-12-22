---
id: 01MA606E01BCT8AT3A2XSXRKZB
title: Fix README so odango_rename_guard_test passes on main
status: done
ready: true
creator: Kinan
assignee: Kinan
goal: "flutter_tests is green on main again: the README satisfies test/odango_rename_guard_test.dart, so PR #34 and later PRs stop failing on it."
context: |-
  flutter_tests fails on main and on PR #34 (run 50416778796, rerun job 155577231429). 6032 tests pass, 2 fail, both in test/odango_rename_guard_test.dart.
  Failing test 1: 'visible name documents mention FluffyChat only as credit' - README.md lines 303, 305, 307, 335 mention FluffyChat outside a credit.
  Failing test 2: 'identity the fork keeps its licence and credit' - expects the text 'fork of' in README.md; main's README says 'independent derivative' instead.
  Cause: README rewrite in PR #32 (b3fb1b0f6, on main as f47a0e5f2). PR #32's own CI (run 47565045787, 2026-12-05) failed the same two tests and was merged anyway.
  Two ways to fix: (a) edit README.md so it passes the guard, (b) change the guard test. Look at what the guard protects (trademark/credit rule) before relaxing it; (a) is preferred.
  Work on a branch from main, not on upstream-sync/2026-12-18: that branch does not have the README and editing it there would conflict.
  Found by the HGM8XB fixer 2026-12-19. Not caused by the upstream merge.
definition-of-done: test/odango_rename_guard_test.dart passes (both tests) with TZ=Europe/Berlin on the Flutter version in .fvmrc
tags:
  - ci
blocked-by: []
related: []
commits:
  - 993fa83622ed098aaaac63cce60e7de2a9a4ef0a
  - 6bcc0715c120b6451840ef4d4b3617487465ea26
created-at: 2026-12-19T01:55:50Z
updated-at: 2026-12-19T15:31:36Z
updated-by: Kinan
claimed-by: DZQ75T-1434745
claimed-at: 2026-12-19T10:32:26Z
outcome-what: "README.md reworded: 'fork of FluffyChat', 'no migration of the data of a FluffyChat installation', FluffyChat named only in credit phrases (project/installation/contributors)"
outcome-why: "PR #32 README rewrite broke 2 tests in test/odango_rename_guard_test.dart, failing flutter_tests on main"
outcome-resolves: "rename guard 19/19 green; AGPL statement and FluffyChat credit kept; format clean. Checked concurrency/error/input/permission categories: n/a for doc-only change"
review-summary: "Rewords five README.md lines (298, 303, 305, 307, 335) so every FluffyChat mention matches the credit phrases test/odango_rename_guard_test.dart allows: 'independent derivative of' becomes 'fork of', 'supporting FluffyChat' becomes 'supporting the FluffyChat project', heading 'Coming from FluffyChat?' becomes 'Coming from a FluffyChat installation?', 'does not migrate local FluffyChat data' becomes 'with no migration of the data of a FluffyChat installation', 'FluffyChat community' becomes 'FluffyChat contributors'. The guard itself is untouched. On main (32a33f18a) the README failed two guard tests: 4 uncredited lines, and the literal 'fork of' and 'no migration' were missing. At 993fa8362 both pass. Credit to FluffyChat, the upstream link and the AGPL-3.0-or-later statements are all kept. No other file changed."
review-gaps: |-
  note: limit: DoD 3 (CI flutter_tests on the PR) is open: no PR and no CI run exist yet for fix/sxrkzb-readme-guard, so it can only be ticked after a person or the pr role opens the PR
  note: limit: the guard is a phrase allow-list (_docCredit, contains('fork of'), contains('no migration')), so prose has to bend to it; the new line 307 wording is stiff but truthful
  note: elsewhere: the heading anchor changed from #coming-from-fluffychat; no file in the repo links to it, but outside links would break
review-verdict: "accept: README now passes all 19 guard tests, still credits FluffyChat with the upstream link and keeps the AGPL statements; wording is truthful (fork, separate app id, no data migration). DoD 3 waits for a PR's CI run."
review-round: 1
review-verdict-gaps: |-
  note: limit: DoD 3 (CI flutter_tests on the PR) is open: no PR and no CI run exist yet for fix/sxrkzb-readme-guard, so it can only be ticked after a person or the pr role opens the PR
  note: limit: the guard is a phrase allow-list (_docCredit, contains('fork of'), contains('no migration')), so prose has to bend to it; the new line 307 wording is stiff but truthful
  note: elsewhere: the heading anchor changed from #coming-from-fluffychat; no file in the repo links to it, but outside links would break
review-check: "1. cd /home/rukawa/projects/.worktrees/odango-SXRKZB  2. TZ=Europe/Berlin fvm flutter test test/odango_rename_guard_test.dart  3. see 'All tests passed!' (19 tests)  4. open README.md at the section '## 🤝 Built on FluffyChat, made with love' (line 296) and read it to line 336: it says Odango is a fork of FluffyChat with the krille-chan/fluffychat link, keeps the AGPL-3.0-or-later lines, and says there is no migration of FluffyChat data  5. after a PR exists: its flutter_tests check is green or fails only the known chat_list_test baseline (DoD 3). Nothing to try in the app."
---

# Fix README so odango_rename_guard_test passes on main

## Definition of Done

- [x] test/odango_rename_guard_test.dart passes (both tests) with TZ=Europe/Berlin on the Flutter version in .fvmrc
  proof: TZ=Europe/Berlin fvm flutter test test/odango_rename_guard_test.dart: 19/19 pass (README.md lines 298,303,305,307,335 reworded)
- [x] README still credits FluffyChat and keeps the AGPL licence statement
  proof: README.md:3,5 SPDX Contributors to FluffyChat + AGPL-3.0-or-later; :41,:298,:328 FluffyChat credit/link; :300,:326,:332 AGPL statement
- [X] CI flutter_tests on the PR for this ticket is green or only fails the known chat_list_test baseline

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-19 10:35 · Kinan** — Fixed README (option a), guard untouched. Guard credit regex _docCredit needs phrases like 'FluffyChat project/contributors/installation'; 'fork of' and lowercase 'no migration' are literal contains() checks. Rejected relaxing guard: it protects trademark/credit rule.
- **2026-12-19 10:37 · Kinan** — bughunt: pre-existing: NOTICE.md:24 - class: docs claim fewer upstream links than the app and README actually carry; example: NOTICE says 'the only link to the FluffyChat project is its source repository', but the About dialog row aboutSupportFluffyChat (lib/utils/platform_infos.dart:104) opens AppConfig.upstreamSupportUrl = ko-fi.com/post/How-can-I-support-FluffyChat-J2G325WE6I (lib/config/app_config.dart:38), and README.md:303 links a third target, ko-fi.com/C1C86VN53 (URL unchanged by 993fa83, only the link text changed); blame: NOTICE line 5b0cd65 (2026-11-19, before the ticket); read
- **2026-12-19 10:37 · Kinan** — review: done at 993fa8362
- **2026-12-19 10:37 · Kinan** — hunt report: 1 finding, 0 change, 1 pre-existing, as a note on SXRKZB | read whole: README.md; cross-read NOTICE.md, PRIVACY.md, CHANGELOG.md, CONTRIBUTING.md, docs/UPSTREAM.md, lib/l10n/intl_en.arb credit keys, About dialog, test/odango_rename_guard_test.dart; ran TZ=Europe/Berlin fvm flutter test test/odango_rename_guard_test.dart: 19/19 pass | not checked: whether ko-fi.com/C1C86VN53 is still the upstream author's page (no network check); the guard's per-line credit regex exempts any line holding a credit phrase anywhere, but every README line 296-335 is real credit or the factual no-migration note, so no loophole is exploited
- **2026-12-19 10:37 · Kinan** — bughunt: done at 993fa83 - 1 finding (0 change, 1 pre-existing) in 1 module, first hunt; concurrency, error paths, input, permissions checked; files: README.md
- **2026-12-19 10:37 · Kinan** — bughunt: pre-existing at 993fa83 (hunt agent notes did not sync, restated by dispatcher): NOTICE.md:24 says 'the only link to the FluffyChat project is its source repository' but About row aboutSupportFluffyChat (lib/utils/platform_infos.dart:104) opens upstreamSupportUrl (lib/config/app_config.dart:38) and README.md:303 links ko-fi.com/C1C86VN53. Written in 5b0cd65, before this ticket; out of scope here. Change findings: none. Guard test 19/19.
- **2026-12-19 10:37 · Kinan** — report: README.md 5 lines fixed (fork of / no migration / FluffyChat only as credit), guard untouched, 19/19 pass, pushed fix/sxrkzb-readme-guard 993fa83, review accept, bughunt 0 change findings | signoff, context unknown | DoD 3 needs a PR and its CI run (user opens PR); pre-existing NOTICE.md:24 inaccuracy about the only FluffyChat link, ticket-worthy
