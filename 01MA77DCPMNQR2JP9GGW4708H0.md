---
id: 01MA77DCPMNQR2JP9GGW4708H0
title: Fix failing dependabot PRs 35-38
status: done
ready: true
creator: Kinan
goal: "PRs 35, 36, 37 and 38 pass CI and can be merged"
context: |-
  Four dependabot PRs (35 android-build, 36 tray_manager, 37 emoji_picker_flutter, 38 crypto) failed CI on 2026-12-19.
  They branched before README fix PR 39, so 35, 37, 38 fail 2 tests in test/odango_rename_guard_test.dart (README wording). Rebase fixes that.
  35: Kotlin 2.5.0 breaks :unifiedpush_android:compileDebugKotlin (language version 2.0 unsupported). Pin Kotlin 2.4.20, ignore >=2.5 in .github/dependabot.yml.
  36: tray_manager 0.9.2 pulls cnativeapi, its build hook needs libgtk-3-dev libx11-dev libxi-dev in CI; pubspec.lock stale (dart >=3.14).
  37: emoji_picker_flutter 5.0.0 deprecates getDefaultEmojiLocale (lib/pages/chat/chat_input_row.dart:282); 3 double_tap_sheet goldens differ 5%.
  38: only the README failure.
definition-of-done: PR 35 CI green with Kotlin pinned to 2.4.20
tags:
  - ci
blocked-by: []
related: []
commits:
  - ebff0d93a148449f30c5012e8193e9df2af4636b
  - cc7bc4e314cc3542e6022e0da8349bb32279b238
  - 033d86812ba8d48f128dad108156ad9dd5192e39
  - 35389fd74dd1bb6456f9f8daf1b8509a14d69986
  - 9ce425c530b2c84b7247beeb6df47b30e47618f6
created-at: 2026-12-19T13:21:13Z
updated-at: 2026-12-28T18:08:53Z
assignee: Kinan
updated-by: Kinan
outcome-what: "Dependabot PRs 35, 36, 37 and 38 pass CI and are merged: Kotlin pinned to 2.4.20 with 2.5 and newer ignored in .github/dependabot.yml (35), lockfile updated and native build packages installed in CI for tray_manager 0.9.2 (36), deprecated emoji locale call replaced and 3 goldens regenerated (37), rebased on main (38)."
outcome-why: "The four PRs failed CI on 2026-12-19, so the dependency updates could not be merged. Causes: a README test already fixed on main, Kotlin 2.5 breaking unifiedpush_android, missing Linux build packages, and an API deprecated in emoji_picker_flutter 5."
outcome-resolves: "All four PRs are merged: 35 as 01e507b0b, 36 as d9587aeb7, 37 as 7b98bc0ea, 38 as a4a86a111."
---

# Fix failing dependabot PRs 35-38

## Definition of Done

- [x] PR 35 CI green with Kotlin pinned to 2.4.20
  proof: PR 35 merged as 01e507b0b, CI green
- [x] PR 36 CI green: lockfile current and native build deps installed in CI
  proof: PR 36 merged as d9587aeb7, CI green
- [x] PR 37 CI green: deprecated emoji API migrated, 3 goldens regenerated
  proof: PR 37 merged as 7b98bc0ea, 11/11 checks green (run 50500194422)
- [x] PR 38 CI green after rebase on main
  proof: PR 38 merged as a4a86a111

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

