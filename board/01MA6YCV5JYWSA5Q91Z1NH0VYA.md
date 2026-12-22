---
id: 01MA6YCV5JYWSA5Q91Z1NH0VYA
title: Chat export downloads attachments of any size into memory; size cap only enforced after the read
status: backlog
ready: false
creator: Kinan
goal: "Export never reads more than the per-file limit into memory, whatever the sender claims."
context: |-
  [medium, OOM from untrusted input] lib/pages/export/export_page.dart:101-102, used by lib/utils/export/export_runner.dart:193-213. budget.couldFit(claimed) trusts the sender's info.size. Download is event.downloadAndDecryptAttachment() with no callback; in the SDK maxBytes is null for non-preview downloads (matrix event.dart:852-950), so no limit. A file claiming size 1000 but being several GB is read fully into memory, then refused by budget.take. Up to 5 such rejections per export. The runner's comment 'enforced on the bytes actually read' is wrong.
  Repro: a room member sends m.file with info.size 1000 pointing at a 3 GB upload; export the chat with Files enabled.
  Fix direction: pass a downloadCallback using sendBounded(..., maxBytes: ExportLimits.maxMediaPerFile); handle the encrypted/content-scanner path where SDK ignores the callback.
definition-of-done: Download is bounded by maxMediaPerFile on bytes actually read
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:38Z
updated-at: 2026-12-19T10:43:38Z
---

# Chat export downloads attachments of any size into memory; size cap only enforced after the read

## Definition of Done

- [ ] Download is bounded by maxMediaPerFile on bytes actually read
- [ ] Test with a body larger than the claimed size

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

