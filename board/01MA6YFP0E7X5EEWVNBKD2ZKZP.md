---
id: 01MA6YFP0E7X5EEWVNBKD2ZKZP
title: AppSettings.reset leaves platform defaults unseeded and wipes runtime state
status: backlog
ready: false
creator: Kinan
goal: Reset restores defaults and keeps runtime state.
context: |-
  [low] lib/config/setting_keys.dart:225-233 (AppSettings.reset, called from lib/widgets/config_viewer.dart:72). init() returns early because _store != null, so platform seeding (sendOnEnter = !isMobile, doubleTapToReact = isMobile, lines 267-275) does not run again: after reset desktop Enter no longer sends. The loop also removes runtime state: databaseQuarantinedClients, databaseUnencryptedClients, unifiedPushEndpoint/Registered, knownErrorHashes - losing the quarantine notice and UnifiedPush registration state.
  Fix: skip runtimeStateSettings; run the seeding without the early return.
definition-of-done: Reset re-seeds platform defaults
tags:
  - bughunt
  - settings
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:45:11Z
updated-at: 2026-12-19T10:45:11Z
---

# AppSettings.reset leaves platform defaults unseeded and wipes runtime state

## Definition of Done

- [ ] Reset re-seeds platform defaults
- [ ] Runtime state survives reset

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

