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
updated-at: 2026-12-19T10:38:49Z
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
- **2026-12-19 10:38 · Kinan** — pre-process: PACKAGE CHOSEN = pdfrx ^3.7.1 (verified 2026-12-19 in scratch copies /tmp/e4msjd-*, worktree untouched).
Evidence:
- Licence: 'flutter pub add pdfrx' then 'dart run license_checker check-licenses -c licenses.yaml --problematic' -> 'No package licenses need approval!'. New packages pdfrx, pdfrx_engine, pdfium_dart, pdfium_flutter = MIT; boring, hooks, code_assets, native_toolchain_c, record_use = BSD-3 (Dart authors). No licenses.yaml change needed.
- Lock changes pub add makes (all forced by pdfrx needing hooks ^2.2.0 / Dart ^3.14.0): hooks 1.0.3->2.2.0, code_assets 1.0.0->2.2.0, native_toolchain_c 0.17.6->0.19.7, native_toolchain_cmake 0.2.7->0.3.3, objective_c 9.3.0->9.6.4, record_use 0.6.0->1.1.1, web 1.1.1->1.1.2, webcrypto 0.6.1->0.6.4 (now builds BoringSSL via new pkg 'boring' 0.6.0), lock sdk floor dart >=3.13 -> >=3.14. .fvmrc Flutter 3.50.3 ships Dart 3.14 so fine.
- sqlcipher interaction: sqlite3 3.5.0 accepts hooks '>=1.0.0 <3.0.0', version unchanged. 'flutter test test/database_builder_test.dart' passed with pdfrx added, build/native_assets/linux has libsqlcipher.so next to libpdfium.so. hooks.user_defines.sqlite3 untouched.
- Native: pdfium_dart build hook downloads PDFium from github.com/bblanchon/pdfium-binaries at BUILD time (sha-checked) for android/linux/windows/macos and compiles a tiny C lib (needs C toolchain: NDK/clang/MSVC, CI has them). iOS/macOS: PDFium xcframework from github.com/espresso3389/pdfium-xcframework via SwiftPM Package.swift / podspec. README floor iOS 15 / macOS 12: app has IPHONEOS 15.0, MACOSX 12.2 -> OK. Android minSdk = flutter.minSdkVersion, nothing extra. No platform-dir code needed.
- Real PDFium runs under 'flutter test' on Linux host: scratch test PdfDocument.openData(minimal 1-page pdf) -> 1 page; garbage bytes -> throws. So CI flutter test job will download pdfium at test time (network to github.com).
- Web: 'flutter build web' passed (scratch, 109s); build/web/assets/packages/pdfrx/assets/{pdfium.wasm 5.2MB, pdfium_worker.js, pdfium_client.js} bundled automatically as a web-only package asset, loaded same-origin by a worker on first use. web/index.html has no CSP. scripts/prepare-web.sh needs NO change.
- Local 'flutter build linux' failed only on missing webkit2gtk-4.0 pkg-config for desktop_webview_window (pre-existing env gap, unrelated); CI installs its deps.
- dependency_validator: output byte-identical with and without pdfrx once lib imports it. dart_dependency_validator.yaml needs no change.
- No temp file: openData on native reads through a callback over the Dart Uint8List (pdfrx_pdfium.dart _openData/openCustom; <=1MB malloc copy, bigger read on demand). PdfFileCache/cacheDirectoryPath is only used by openUri. Web posts bytes to the worker. So PdfViewer.data(bytes) leaves nothing on disk.
Not checked locally: android/ios/macos/windows builds (CI jobs cover them), app size growth (~pdfium .so per ABI, 5.2MB wasm fetched on demand).
