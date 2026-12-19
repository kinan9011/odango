---
id: 01MA595GGDM2C5JMMPPRE4MSJD
title: In-app PDF viewer for PDF file messages
status: pre-process
ready: true
creator: Kinan
assignee: Kinan
goal: "When someone sends a PDF in chat, tapping it opens it inside the app, so the user does not have to save it and open it in another app."
context: |-
  Today a file message can only be saved or shared: lib/utils/matrix_sdk_extensions/event_extension.dart:31 (saveFile) and :38 (shareFile); bubble is lib/pages/chat/events/file_bubble_view.dart.
  There is no PDF package in pubspec.yaml.
  Requested by the user 2026-12-18.
  Decision (user 2026-12-18): full-screen viewer with zoom and page scrolling, plus save and share buttons in the app bar. Not a read-only viewer.
  Candidate package: pdfrx (all six platforms, PDFium). Not verified: pre-process must check license (license_checker -c licenses.yaml), dependency_validator, web needs WASM assets (see scripts/prepare-web.sh), and the Android/iOS build.
  Blocked by the upstream merge ticket HGM8XB, which rewrites pubspec.yaml, pubspec.lock and chat event widgets. If HGM8XB is accepted but not merged, stack this on its branch.
  Follow CLAUDE.md: controller/view split in lib/pages/<feature>/, UI imports package:material_ui/material_ui.dart, new strings only in lib/l10n/intl_en.arb, SPDX header on every file, no platform-dir code.
definition-of-done: Tapping a file message with mimetype application/pdf opens an in-app full-screen viewer; no external app is needed (decision user 2026-12-18)
tags:
  - chat
  - media
blocked-by:
  - 01MA5952F9FTNC3TR05PHGM8XB
related: []
commits: []
created-at: 2026-12-18T19:13:23Z
updated-at: 2026-12-19T10:32:55Z
updated-by: Kinan
claimed-by: DZQ75T-1434633
claimed-at: 2026-12-19T10:32:26Z
---

# In-app PDF viewer for PDF file messages

## Definition of Done

- [ ] Tapping a file message with mimetype application/pdf opens an in-app full-screen viewer; no external app is needed (decision user 2026-12-18)
- [ ] Viewer supports page scrolling and pinch/zoom, and shows a loading state and an error state for a PDF that fails to open
- [ ] App bar has save and share actions that reuse Event.saveFile and Event.shareFile
- [ ] Works for encrypted rooms (PDF decrypted before display) and does not leave a decrypted temp file behind after the viewer closes
- [ ] Non-PDF files keep the current behaviour
- [ ] Widget test covers: PDF tap opens the viewer, non-PDF does not
- [ ] CI lint gate from CLAUDE.md passes (format, analyze, dart_code_linter x3, license_checker, dependency_validator); works on Android, iOS, web, Linux, macOS, Windows builds as far as CI builds them

## Options

- [ ] brainstorm
- [x] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-19 10:32 · Kinan** — dispatcher: no open decisions (user decided viewer shape 2026-12-18). Transport: subagents (no herdr), die with dispatcher. Worktree /home/rukawa/projects/.worktrees/odango-E4MSJD on branch feat/E4MSJD from origin/main 32a33f18a. Never open PR/merge; push branch and stop.
