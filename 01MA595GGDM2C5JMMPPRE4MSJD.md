---
id: 01MA595GGDM2C5JMMPPRE4MSJD
title: In-app PDF viewer for PDF file messages
status: done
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
commits:
  - ba2c3e6944cddaa652190223dbe141b1d4eb80a6
  - 04e5bdfd691731f4758963f29f933a5c95cec4af
  - 60ecb4c37308685ec2d59317adf8eb9de19c827a
  - 4244fd365cd5e29d0eface25ee0eaec4543222d8
  - 65cf5b7fff0da43ae12ab2a91ed54ae5bd061fb3
  - fedabfec5515fde65262ecbb82fc3799df709188
  - 6eb7b329bbdd83127754a494ffce0a1aaa439df0
  - 9ddce50fd0e5e0b87c9eb33ba85e43e61089a723
  - a65cd3fb6facceead2fa813215409ad11ad23e06
  - 966cb82523cc1ab34d27aa3e30105483484832f9
  - d767128f298cad4dd35d9abfdcea4f031f4109d8
created-at: 2026-12-18T19:13:23Z
updated-at: 2026-12-28T15:36:15Z
updated-by: Kinan
claimed-by: DZQ75T-1644773
claimed-at: 2026-12-19T12:08:41Z
outcome-what: "PDF file messages open in an in-app full-screen viewer (pdfrx): new Event.isPdf, PdfViewerPage/PdfViewerPageController + PdfViewerPageView with close, file name, save, share, loading and error-with-try-again states; MessageDownloadContent opens it for PDFs that are not still sending, else saveFile as before; new l10n key pdfCouldNotBeOpened; pdfrx added with lock bumps"
outcome-why: so a user can read a received PDF without saving it and opening another app; decision 2026-12-18
outcome-resolves: "DoD 1-15 met with proof; 16-20 are 'seen by a person'. Four categories checked: concurrency (retry just swaps the future, FutureBuilder drops stale ones, close while loading tested); error paths (download failure, empty, corrupt, password-protected via banner, each with try again); unusual input (isPdf 9 classes incl. params/case/octet-stream/wrong mimetype); permissions/data (bytes in memory only, test asserts no new file in systemTemp or Pdfrx cache; SDK already caches files in its DB). Known: try again re-reads an SDK-cached bad file; full suite has 2 README guard failures that exist on origin/main"
review-summary: "Full review round 2 at 8f9dfee4f (6 commits on origin/main). Adds pdfrx ^3.7.1 (PDFium) with forced lock bumps (hooks/code_assets 2.2.0, webcrypto 0.6.4, objective_c 9.6.4, native_toolchain_c 0.19.7, record_use 1.1.1, dart floor 3.14; sqlite3/sqlcipher untouched). New Event.isPdf: a real mimetype (lowercased, params stripped) decides; only missing/empty/octet-stream falls back to filename-or-body ending .pdf. MessageDownloadContent.onTap (shared by m.file, Filament gallery items, audio fallback) opens a full-screen PdfViewerPage dialog for a PDF that is not still sending; everything else still calls saveFile. PdfViewerPage controller holds a Future from downloadAndDecryptAttachment (E2EE decrypted in memory), retry bumps an attempt counter and refetches, close/save/share call Navigator.pop / Event.saveFile / Event.shareFile. View: spinner while the future is not done, error widget with Try again, else PdfViewer.data(bytes, sourceName: eventId|attachmentMxcUrl|attempt) with the same error widget as errorBannerBuilder. Round-1 blockers verified in code: generated macos/Flutter/GeneratedPluginRegistrant.swift committed (flutter pub get then git diff --exit-code clean); document key unique per gallery attachment and per attempt, so Try again after a parse failure re-parses; spinner shown during retry; disk test waits for a loaded document before diffing systemTemp and the pdfrx cache. One string pdfCouldNotBeOpened in intl_en.arb, SPDX on new files, material_ui import, controller/view split. Reviewer ran: event_is_pdf + pdf_viewer + bidi_surfaces 41/41 (one earlier run flaked, see gaps), pdf_viewer_test alone 13/13 twice, flutter analyze clean, dart format clean."
review-gaps: |-
  note: edge: test/pdf_viewer_test.dart 'opening a PDF writes no file to disk' diffs the whole top level of Directory.systemTemp, so any other process or parallel test file that creates a temp entry in that window fails it; seen once in this review (new /tmp/pdf_viewer_test* dir, a concurrent run), passed on 3 reruns. Fix: compare only entries whose content holds the PDF bytes, or only Pdfrx.cacheDirectoryPath plus a per-test temp dir
  note: limit: Try again after a corrupt or empty file that the SDK already cached in its database re-reads the same cached bytes in the real app, so retry only helps for download failures (implementer note 11:29)
  note: limit: password-protected PDF shows the error state, no password prompt and no test fixture (DoD 12 says so)
  note: limit: save/share in the app bar fetch the file again via Event.saveFile/shareFile (DoD 3 asks for that reuse)
  note: limit: android/ios/macos/windows/linux builds not run locally; CI and DoD 16-19 cover them. pdfium_dart and boring build hooks download prebuilt binaries at build time, so builds need network
  note: elsewhere: full suite: 2 odango_rename_guard_test failures on README.md exist on origin/main (branch fix/sxrkzb-readme-guard)
review-verdict: "accept: round-1 blockers fixed and verified in code (registrant committed, pub get diff clean, unique document key per attachment and attempt, retry spinner, disk test on a loaded PDF); DoD 1-15 met; 16-20 left for the person"
review-round: 2
review-verdict-gaps: |-
  note: edge: test/pdf_viewer_test.dart 'opening a PDF writes no file to disk' diffs the whole top level of Directory.systemTemp, so any other process or parallel test file that creates a temp entry in that window fails it; seen once in this review (new /tmp/pdf_viewer_test* dir, a concurrent run), passed on 3 reruns. Fix: compare only entries whose content holds the PDF bytes, or only Pdfrx.cacheDirectoryPath plus a per-test temp dir
  note: limit: Try again after a corrupt or empty file that the SDK already cached in its database re-reads the same cached bytes in the real app, so retry only helps for download failures (implementer note 11:29)
  note: limit: password-protected PDF shows the error state, no password prompt and no test fixture (DoD 12 says so)
  note: limit: save/share in the app bar fetch the file again via Event.saveFile/shareFile (DoD 3 asks for that reuse)
  note: limit: android/ios/macos/windows/linux builds not run locally; CI and DoD 16-19 cover them. pdfium_dart and boring build hooks download prebuilt binaries at build time, so builds need network
  note: elsewhere: full suite: 2 odango_rename_guard_test failures on README.md exist on origin/main (branch fix/sxrkzb-readme-guard)
review-check: |-
  1. cd /home/rukawa/projects/.worktrees/odango-E4MSJD && flutter pub get && git diff --exit-code  -> prints nothing
  2. TZ=Europe/Berlin flutter test test/event_is_pdf_test.dart test/pdf_viewer_test.dart  -> All tests passed (22)
  3. flutter run -d linux (or android), open a chat, tap a PDF file bubble  -> full-screen page with close, file name, save and share icons; a spinner, then the pages
  4. DoD 16/17/19: on Android, iOS, and Linux/macOS/Windows scroll a multi-page PDF and pinch-zoom (ctrl+wheel or trackpad on desktop)  -> pages scroll and zoom
  5. Tap a .txt file  -> it is saved as before, no viewer opens
  6. DoD 18: ./scripts/prepare-web.sh && flutter run -d chrome, open a PDF  -> devtools Network shows packages/pdfrx/assets/pdfium.wasm loaded, console has no CSP or wasm errors
  7. DoD 20: in an E2EE room send a PDF from Element, open it here  -> it renders; press save and share in the app bar  -> the save dialog and the share sheet appear
  8. Send a Filament gallery with two PDFs, open the first, close it, open the second  -> the second file is shown under its own title
  9. Send a non-PDF renamed x.pdf with no mimetype  -> the viewer shows 'This PDF could not be opened' with Try again, and save and share are still in the app bar
round: 2
back-from: review
back-by: lane
back-count: 1
---

# In-app PDF viewer for PDF file messages

## Definition of Done

- [x] Tapping a file message with mimetype application/pdf opens an in-app full-screen viewer; no external app is needed (decision user 2026-12-18)
  proof: lib/pages/chat/events/message_download_content.dart onTap -> showDialog(PdfViewerPage); test/pdf_viewer_test.dart 'a PDF opens in the viewer...'
- [x] Viewer supports page scrolling and pinch/zoom, and shows a loading state and an error state for a PDF that fails to open
  proof: pdf_viewer_page_view.dart FutureBuilder spinner / _PdfError / PdfViewer.data (pdfrx scroll+zoom); tests 'loading state and survives being closed', error-state tests
- [x] App bar has save and share actions that reuse Event.saveFile and Event.shareFile
  proof: pdf_viewer_page.dart save()/share() call event.saveFile/shareFile; test/pdf_viewer_test.dart 'the save/share app bar action fetches the file'
- [x] Works for encrypted rooms (PDF decrypted before display) and does not leave a decrypted temp file behind after the viewer closes
  proof: PdfViewer.data(file.bytes) in memory, downloadAndDecryptAttachment decrypts; test 'opening a PDF writes no file to disk' (systemTemp + Pdfrx.cacheDirectoryPath); encrypted gallery tap path = same MessageDownloadContent
- [x] Non-PDF files keep the current behaviour
  proof: message_download_content.dart: else branch unchanged saveFile; test 'tapping a PDF opens the viewer and a non-PDF does not' (download requested, no PdfViewerPage)
- [x] Widget test covers: PDF tap opens the viewer, non-PDF does not
  proof: test/pdf_viewer_test.dart: PDF tap opens PdfViewerPage; text/plain and still-sending PDF do not
- [x] CI lint gate from CLAUDE.md passes (format, analyze, dart_code_linter x3, license_checker, dependency_validator); works on Android, iOS, web, Linux, macOS, Windows builds as far as CI builds them
  proof: format/analyze/dart_code_linter x4/license_checker/dependency_validator clean (round 2); flutter pub get then git diff --exit-code clean in worktree; android/ios/macos/windows/linux builds not run locally (CI)
- [x] fault class: every path that renders a file bubble (m.file, each Filament gallery attachment, the audio fallback) routes through MessageDownloadContent, so the PDF branch sits there once and all three are covered; FileBubbleView itself unchanged
  proof: only message_download_content.dart touched in chat/events; file_bubble_view.dart unchanged (git diff origin/main --stat)
- [x] isPdf input classes covered by one parametrised unit test: 'application/pdf', 'Application/PDF', 'application/pdf; charset=binary', missing mimetype + 'a.pdf', octet-stream + 'A.PDF', missing mimetype + 'a.txt', 'image/png' + 'x.pdf' (not PDF: a real mimetype wins), empty filename and body
  proof: test/event_is_pdf_test.dart: 9 parametrised cases, 9/9 pass
- [x] acceptance rule: sending a non-PDF to the viewer (it then shows the error state with save/share) is the lesser mistake than sending a real PDF to save
  proof: event_extension.dart isPdf: real mimetype wins, extension only as fallback; viewer error state keeps save/share (test 'corrupt bytes shows the error state')
- [x] an outgoing PDF still being sent (fileSendingStatus != null) keeps the save behaviour
  proof: message_download_content.dart fileSendingStatus == null guard; test 'a PDF that is still being sent keeps the save behaviour'
- [x] error state with a 'try again' action for: download/decrypt failure, empty (0 byte) file, corrupt bytes, password-protected PDF (no password prompt in this ticket); closing the viewer while it loads throws nothing (no setState after dispose)
  proof: pdf_viewer_test.dart: failed/empty/corrupt -> error + Try again; 'try again downloads the file once more' (spinner during retry, doc loads); 'try again re-opens a PDF that failed to parse'; close while loading no exception. Password-protected: no passwordProvider so error banner (no prompt, out of scope), untested (no fixture)
- [x] no decrypted file on disk: bytes go to PdfViewer.data in memory; a test opens a PDF and asserts no new file under Directory.systemTemp or Pdfrx.cacheDirectoryPath
  proof: test/pdf_viewer_test.dart 'opening a PDF writes no file to disk': waits for documentRef listenable document != null, closes viewer, then diffs systemTemp + Pdfrx.cacheDirectoryPath
- [x] pubspec.lock bump forced by pdfrx (hooks 2.2.0, code_assets 2.2.0, webcrypto 0.6.4, objective_c 9.6.4, native_toolchain_c 0.19.7) leaves the full 'flutter test' suite green, including database (sqlcipher) and E2EE tests
  proof: full flutter test: 6051 pass, 3 fail; 2 odango_rename_guard failures are README.md on origin/main (unrelated), bidi_surfaces failure was this change and is fixed (19/19). database/E2EE tests pass
- [x] new string only in lib/l10n/intl_en.arb (pdfCouldNotBeOpened); save/share/close/tryAgain reused; new files carry SPDX headers; no hand-written change in android/, ios/, macos/, linux/, windows/, web/ or scripts/prepare-web.sh (the tool-generated macos/Flutter/GeneratedPluginRegistrant.swift that flutter pub get rewrites for pdfium_flutter is committed so CI git diff --exit-code stays clean)
  proof: intl_en.arb +pdfCouldNotBeOpened only; SPDX in new files; only platform-dir diff is generated macos/Flutter/GeneratedPluginRegistrant.swift (+pdfium_flutter, commit 'commit pdfium_flutter in the generated macos plugin registrant'); flutter pub get then git diff --exit-code clean
- [x] seen by a person: a real multi-page PDF opens, scrolls and pinch-zooms on an Android phone
  proof: confirmed by Kinan in the web board on 2026-12-28
- [x] seen by a person: same on an iPhone/iPad (iOS)
  proof: confirmed by Kinan in the web board on 2026-12-28
- [x] seen by a person: same in a browser on the web build (pdfium.wasm loads; check devtools network for packages/pdfrx/assets/pdfium.wasm, no console CSP/wasm errors)
  proof: confirmed by Kinan in the web board on 2026-12-28
- [x] seen by a person: a PDF opens, scrolls and zooms (ctrl+wheel or trackpad pinch) on Linux, macOS and Windows desktop builds
  proof: confirmed by Kinan in the web board on 2026-12-28
- [x] seen by a person: a PDF sent in an encrypted room from another client opens in the viewer, and save and share from its app bar work
  proof: confirmed by Kinan in the web board on 2026-12-28

## Options

- [ ] brainstorm
- [x] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

- [x] confirm HGM8XB is merged into origin/main (32a33f18a merged PR #34) and the branch starts from it; else stack on its branch
- [x] flutter pub add pdfrx (expect ^3.7.1 and the lock bumps listed in the package note); commit pubspec.yaml + pubspec.lock together
- [x] run full flutter test once right after the bump, before any feature code, so a failure from the hooks/webcrypto bump is not mixed up with the feature
- [x] failing parametrised unit test for the isPdf getter over the DoD 9 input list
- [x] add isPdf getter to lib/utils/matrix_sdk_extensions/event_extension.dart; unit test green
- [x] add pdfCouldNotBeOpened to lib/l10n/intl_en.arb; flutter gen-l10n
- [x] write lib/pages/pdf_viewer/pdf_viewer_page.dart (PdfViewerPage + PdfViewerPageController: download future, retry, save, share; mounted checks)
- [x] write lib/pages/pdf_viewer/pdf_viewer_page_view.dart (Scaffold, AppBar close/title/save/share, FutureBuilder loading/error/PdfViewer.data with errorBannerBuilder); material_ui import, SPDX header
- [x] branch MessageDownloadContent.onTap: isPdf && fileSendingStatus == null -> showDialog(PdfViewerPage), else saveFile
- [x] widget tests (new test/pdf_viewer_test.dart, ChatPageHarness): encrypted gallery PDF tap opens PdfViewerPage; text/plain m.file tap does not; sending PDF does not; download failure shows error + try again; close while loading
- [x] render test: storeFile a tiny PDF in client.database, open viewer under tester.runAsync, document loads; assert no new file in systemTemp / Pdfrx.cacheDirectoryPath
- [x] run the CI lint gate from CLAUDE.md on the changed files (format, analyze, dart_code_linter metrics/unused-code/unused-files/unused-l10n, license_checker, dependency_validator, empty-arb grep, commented-code grep)
- [x] flutter build web locally as a smoke check (prepare-web.sh first) and note result; graphify update .
- [x] jaira note what the person must look at (DoD 16-20) and how to get a test PDF into an encrypted room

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
- **2026-12-19 10:39 · Kinan** — pre-process: DESIGN (why it looks like this).
- One tap point: MessageDownloadContent (lib/pages/chat/events/message_download_content.dart) passes onTap: () => event.saveFile(context) to FileBubbleView. It renders m.file, every Filament gallery attachment (message_content.dart ~line 92) and the audio fallback branch (~line 171). Branch there once and all three get it: isPdf and not sending -> open viewer, else saveFile as today. FileBubbleView stays untouched.
- PDF detection is a getter in lib/utils/matrix_sdk_extensions/event_extension.dart next to sizeString: mimetype (info.mimetype, lowercased, ';' params stripped) == application/pdf; when mimetype is missing or application/octet-stream, fall back to filename/body ending in .pdf (case-insensitive). A wrong guess only lands in the viewer's error state, which still has save/share, so guessing PDF is the lesser mistake.
- While the file is still being sent (event.fileSendingStatus != null) keep saveFile: the upload placeholder path is not worth a new case.
- Opening: showDialog like ImageViewer (message_content.dart ~line 147), full-screen Scaffold inside. No go_router route: the viewer belongs to a timeline event and a deep link to it has no meaning; this matches every other media viewer in the app.
- Files: lib/pages/pdf_viewer/pdf_viewer_page.dart (PdfViewerPage + PdfViewerPageController State) and pdf_viewer_page_view.dart (PdfViewerPageView). Names carry 'Page' because pdfrx already exports PdfViewer and PdfViewerController.
- Bytes: controller holds late Future<MatrixFile> = event.downloadAndDecryptAttachment() (decrypts for encrypted rooms; same call saveFile uses). View: FutureBuilder -> spinner / error (new string + tryAgain) / PdfViewer.data(file.bytes, sourceName: event.eventId) with PdfViewerParams.errorBannerBuilder showing the same error widget for a corrupt or password-protected PDF. Pinch zoom and scroll are pdfrx defaults. Nothing is written to disk (see package note).
- App bar: close, filename (safeDisplayText), save -> event.saveFile(context), share -> event.shareFile(context). These re-call downloadAndDecryptAttachment; small files come from the SDK DB cache, big ones download again. Accepted: the user decided to reuse them (DoD 3), and it keeps the viewer free of file handling.
- l10n: one new key pdfCouldNotBeOpened in intl_en.arb; reuse save, share, close, tryAgain.
- Tests: pattern of test/message_content_media_test.dart (ChatPageHarness, filamentGalleryContent() already has two encrypted application/pdf attachments). FakeMatrixApi has no media, so download fails -> error state; that proves tap->viewer and the error path without pdfium. Rendering test: real PDFium works under flutter test on Linux (proved), so one test stores a tiny unencrypted PDF via client.database.storeFile(mxc, bytes) (downloadAndDecryptAttachment reads that cache first) and uses tester.runAsync to see PdfViewer get a document, and asserts no new file in Directory.systemTemp / Pdfrx.cacheDirectoryPath. If runAsync + FFI proves flaky, drop that one to a plain test() on PdfDocument.openData and say so in a note; do not fake pdfrx.
- Out of scope, existing behaviour: shareFile/MatrixFile.share may write a temp file for the share sheet; that is the user's explicit share, not the viewer.
- **2026-12-19 10:40 · Kinan** — pre-process: blocker-rule left at default (wrong result incl. unmet DoD, data loss, crash, security hole) - fits: a decrypted file left on disk counts as a security hole. stop-after-fix stays off (real code). Scratch copies /tmp/e4msjd-scratch, /tmp/e4msjd-full, /tmp/e4msjd-base can be deleted.
- **2026-12-19 11:20 · Kinan** — in-progress: full 'flutter test' after the pdfrx bump (plan 3) hung: flutter_tester sat at 0% CPU for 34 min with output piped to tail, so the hanging test file is unknown. Killed it. Per dispatcher, not rerunning the full suite before feature code; run single files (database_builder_test passed in pre-process). Full suite to run once at the end with -r expanded to a log file (/tmp/e4_fulltest.log) so a hang can be located. Also: flutter pub add/get modifies tracked macos/Flutter/GeneratedPluginRegistrant.swift (adds pdfium_flutter); reverted via git checkout to honour DoD 15 (no macos/ change); CI regenerates it.
- **2026-12-19 11:21 · Kinan** — test/vodozemac/ (gitignored) did not exist in this worktree; test/utils/set_up_vodozemac.dart then runs scripts/prepare_vodozemac.sh (needs yq + curl) and every client test fails with 'cannot open libvodozemac_bindings_dart.so'. Copied the .so from /home/rukawa/projects/odango/test/vodozemac. Likely cause of the earlier full-suite hang too (not proven).
- **2026-12-19 11:29 · Kinan** — in-progress: single-file results: test/event_is_pdf_test.dart 9/9, test/pdf_viewer_test.dart 11/11 (real PDFium renders a hand-built 1-page PDF under flutter test on Linux; empty and corrupt bytes reach the error banner). Lint gate green: format, analyze, dart_code_linter analyze/unused-code/unused-files/unused-l10n, license_checker, dependency_validator (global activate, like CI), sweeper, empty-arb grep. Findings: (1) 'Try again' after a corrupt/empty file that was already cached in database re-reads the cached bad bytes (SDK stores files <= maxFileSize); so retry only helps for download failures; accepted. (2) password-protected PDF: no passwordProvider so pdfrx throws and the error banner shows; not covered by a test (no encrypted PDF fixture). (3) Full suite running now to /tmp/e4_fulltest.log. Next: web build.
- **2026-12-19 12:03 · Kinan** — in-progress: FULL SUITE (TZ=Europe/Berlin flutter test -r expanded, 6051 pass, 3 fail): all 3 fail on README.md, not on this change. test/odango_rename_guard_test.dart x2 (README.md:303 'supporting FluffyChat directly', :305 'Coming from FluffyChat?', and README lacks 'fork of') are on origin/main too (README untouched by this branch; ticket on branch fix/sxrkzb-readme-guard looks related). The third, test/bidi_surfaces_test.dart 'a new place that reads the body' WAS caused by this change (new view reads .body through safeDisplayText); fixed by registering lib/pages/pdf_viewer/pdf_viewer_page_view.dart in the audit list (commit 9ddce50fd), file passes 19/19. Web: prepare-web.sh not run (needs yq, absent); 'flutter build web' passed (102s), build/web/assets/packages/pdfrx/assets has pdfium.wasm, pdfium_client.js, pdfium_worker.js. 'graphify update .' regenerates tracked graphify-out/ with ~4800 changed lines (manifest mtimes); reverted it to keep the diff clean. Not run: android/ios/macos/windows builds (CI).
- **2026-12-19 12:03 · Kinan** — FOR THE PERSON (DoD 16-20): open any chat and tap a PDF file bubble (m.file, or an attachment in a Filament gallery); expect a full-screen page with close, file name, save, share. Check: multi-page PDF scrolls, pinch-zoom (ctrl+wheel/trackpad on desktop), loading spinner then pages, a broken file shows 'This PDF could not be opened' with Try again. Encrypted room: send a PDF from another client (Element: attach file in an E2EE room) and open it; then press save and share in the app bar. Web: devtools network should show packages/pdfrx/assets/pdfium.wasm loaded with no CSP/wasm console errors. Not done by me: android/ios/windows/macos/linux builds.
- **2026-12-19 12:07 · Kinan** — bughunt: change: blocker: lib/pages/pdf_viewer/pdf_viewer_page_view.dart:60 - class: PdfViewer.data sourceName is event.eventId, which is not unique per file, and pdfrx caches documents statically by that key (PdfDocumentRef._listenables, pdfrx-3.7.1 pdf_document_ref.dart:86) while any viewer still listens; Filament gallery attachments all carry the parent eventId (lib/utils/matrix_sdk_extensions/filament_gallery.dart:35); example: gallery with a.pdf and b.pdf, close the a.pdf viewer and tap b.pdf during the ~150ms pop transition (barrier ignores pointers on reverse, old PdfViewer still mounted) -> b.pdf viewer is handed the cached a.pdf document under b.pdf's title; window is narrow (needs the b download to finish before the old route disposes) but the result is the wrong document; fix: key on the mxc url (content url or file.url), not the event id; confirmed: read (pdf_viewer.dart:510 reuses the listenable when the key is equal)
- **2026-12-19 12:07 · Kinan** — bughunt: change: lib/pages/pdf_viewer/pdf_viewer_page_view.dart:63 - class: Try again after a PDF parse failure (corrupt bytes, wrong bytes under application/pdf, password-protected PDF) re-downloads the file and changes nothing: the new PdfViewer.data has the same PdfDocumentRefKey(eventId), so PdfViewer keeps the cached listenable with its stored error (pdfrx pdf_viewer.dart:510, error cleared only on release when the last listener goes); example: open a password-protected PDF -> 'This PDF could not be opened' -> Try again -> network refetch, same error; also no passwordProvider is passed, so encrypted PDFs can never open in-app (save/share still work); confirmed: read
- **2026-12-19 12:07 · Kinan** — hunt report: 2 findings, both change (1 blocker), notes on E4MSJD; 0 pre-existing | read whole: lib/pages/pdf_viewer/pdf_viewer_page.dart, pdf_viewer_page_view.dart, message_download_content.dart, event_extension.dart isPdf, tests, pubspec/lock diff plus pdfrx 3.7.1 / pdfrx_engine 0.10.7 / pdfium_dart / boring hooks | not run: the gallery race (needs a real pdfium in widget tests); checked and clean: dispose during download (FutureBuilder, no setState), save/share/close tooltips, no temp file for openData (native in-memory, ownership not transferred so save after view keeps bytes), web assets bundled by pdfrx, mimetype params/casing/octet-stream fallback, sqlite3 3.5.0 unchanged and accepts hooks <3, Dart 3.14 matches local SDK 3.14.2; note: pdfium_dart and boring hooks download prebuilt binaries at build time (hash-verified) so builds need network
- **2026-12-19 12:07 · Kinan** — bughunt: done at 9ddce50fd - 2 findings (2 change, 0 pre-existing) in 5 modules, first hunt; concurrency, error paths, input, permissions checked; files: lib/l10n/intl_en.arb lib/pages/chat/events/message_download_content.dart lib/pages/pdf_viewer/pdf_viewer_page.dart lib/pages/pdf_viewer/pdf_viewer_page_view.dart lib/utils/matrix_sdk_extensions/event_extension.dart pubspec.lock pubspec.yaml test/bidi_surfaces_test.dart test/event_is_pdf_test.dart test/pdf_viewer_test.dart
- **2026-12-19 12:07 · Kinan** — review: done at 9ddce50fd
- **2026-12-19 12:07 · Kinan** — review: fix-now: (1) pdf_viewer_page_view.dart: show the spinner while snapshot.connectionState != done, before the hasError check, so Try again after a failed download gives feedback. (2) test/pdf_viewer_test.dart 'opening a PDF writes no file to disk': wait until the PdfViewer documentRef listenable has a document and assert 'This PDF could not be opened' is absent before checking the disk (reviewer probe saw document=null at the assert).
- **2026-12-19 12:07 · Kinan** — review: blocker DoD 7: CI build_debug_web (.github/workflows/integrate.yaml:151-153) runs flutter pub get then git diff --exit-code. pub get on Linux regenerates macos/Flutter/GeneratedPluginRegistrant.swift (+import pdfium_flutter, +PDFiumFlutterPlugin.register), which in-progress reverted to keep DoD 15. Reproduced in the worktree. Fix: commit the regenerated file and reword DoD 15 to exempt generated plugin registrants (no hand-written platform code). Reviewer restored the file after the probe; worktree clean except untracked graphify-out/cache/.
- **2026-12-19 12:13 · Kinan** — round 2: documentKey = eventId|attachmentMxcUrl|attempt (PdfViewer.data has no PdfDocumentRefKey param, only sourceName; pdfrx caches by it, pdf_document_ref.dart:87). Spinner now shown while connectionState != done, which also unmounts the old PdfViewer on retry so its cached error is released. Ablation: dropping attempt from the key fails 'corrupt bytes' under --plain-name (stale cached error shared across tests), so it is kept. Password-protected PDFs: still error banner, no prompt (out of scope). Registrant file committed; flutter pub get then git diff --exit-code clean. Full flutter test running.
- **2026-12-19 12:46 · Kinan** — bughunt: change: lib/pages/pdf_viewer/pdf_viewer_page_view.dart:100 - class: PDFs with a user (open) password can never be viewed in-app, because PdfViewer.data gets no passwordProvider and pdfrx only tries the empty password; carried over from round 1 (second half of the Try again finding), not addressed by 8f9dfee4f; example: open a password-protected PDF -> 'This PDF could not be opened' -> Try again now re-downloads under key ...|1, parses again and fails the same way, every tap; save/share still work, so not a blocker; confirmed: read (no passwordProvider in PdfViewerParams or PdfViewer.data call)
- **2026-12-19 12:46 · Kinan** — hunt report: 1 finding, 1 change (non-blocker, carried over from round 1), as a note on E4MSJD; the key collision and the dead Try again are fixed: key eventId|mxc|attempt is unique per attachment and per attempt, pdfrx drops a listenable when its last listener goes, FutureBuilder shows the spinner on a new future and only reads data/error once done | read as a diff since 9ddce50fd: pdf_viewer_page.dart, pdf_viewer_page_view.dart (both re-read whole, small), test/pdf_viewer_test.dart; new file read: macos/Flutter/GeneratedPluginRegistrant.swift; ran: TZ=Europe/Berlin flutter test test/pdf_viewer_test.dart (13/13 pass) | not checked: web and macOS runtime (no device), a real password-protected PDF (read only)
- **2026-12-19 12:46 · Kinan** — bughunt: done at 8f9dfee4f - 1 finding (1 change, 0 pre-existing) in 4 modules, follow-up hunt; concurrency, error paths, input, permissions checked; files: lib/l10n/intl_en.arb lib/pages/chat/events/message_download_content.dart lib/pages/pdf_viewer/pdf_viewer_page.dart lib/pages/pdf_viewer/pdf_viewer_page_view.dart lib/utils/matrix_sdk_extensions/event_extension.dart macos/Flutter/GeneratedPluginRegistrant.swift pubspec.lock pubspec.yaml test/bidi_surfaces_test.dart test/event_is_pdf_test.dart test/pdf_viewer_test.dart
- **2026-12-19 12:48 · Kinan** — review: done at 8f9dfee4f
- **2026-12-19 12:48 · Kinan** — report: in-app PDF viewer (pdfrx 3.7.1, full-screen, zoom+scroll, save/share app bar, in-memory decrypt) built in 6 commits d767128f2..8f9dfee4f, pushed to origin/feat/E4MSJD, no PR opened; review round 1 + hunt found key collision, dead Try again, uncommitted macOS registrant, all fixed; round 2 review accept, hunt found only minor no-password-prompt | signoff, context unknown (subagent, cockpit not read), cache n/a | open: DoD 16-20 seen-by-a-person (Android, iOS, web, desktop, encrypted room); password-protected PDFs show error banner (save/share work); 2 odango_rename_guard_test README failures exist on origin/main 32a33f18a; platform builds beyond Linux/web not run locally; /tmp-wide disk test may flake under parallel processes; pdfrx forces hooks 2.x/webcrypto/boring bumps and downloads PDFium at build time
- **2026-12-19 16:41 · Kinan** — PR #41 https://github.com/kinan9011/odango/pull/41 opened after rebase on main. CI all green (reuse, lint gate, flutter_tests, code_tests, integration_test, debug builds apk/ios/linux/macos/web/windows). DoD 16-20 device checks still need a person.
