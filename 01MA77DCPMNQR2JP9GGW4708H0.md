---
id: 01MA77DCPMNQR2JP9GGW4708H0
title: Fix failing dependabot PRs 35-38
status: backlog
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
commits: []
created-at: 2026-12-19T13:21:13Z
updated-at: 2026-12-19T15:34:37Z
assignee: Kinan
updated-by: Kinan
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

