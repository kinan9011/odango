---
id: 01MA6YD4H70FQ5AVVCAKY5CSRX
title: "TIFF and TIFF-based RAW files are refused or converted even with 'send as file'; HEIC silently becomes JPEG"
status: backlog
ready: false
creator: Kinan
goal: "'Send as file' sends the file as chosen or tells the user why it cannot."
context: |-
  [low] lib/utils/media/media_metadata_stripper.dart:356-357 and media_send_pipeline.dart:134-146. TIFF magic counts as a recognised image but _dispatch cannot parse it, so cannotClean is true; then reencodeAsJpeg: where the platform cannot decode TIFF (Android) declaredPixelsWithinCap fails -> MediaCleanException, file not sent; where it can, the TIFF is replaced by a JPEG although the user chose 'as file'. HEIC sent as file is also silently turned into a JPEG.
  Class: unusual input; user choice overridden.
  Fix direction: when asFile is set, either strip TIFF IFD properly or ask the user.
definition-of-done: Behaviour for asFile TIFF/HEIC is defined and communicated
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:47Z
updated-at: 2026-12-19T10:43:47Z
---

# TIFF and TIFF-based RAW files are refused or converted even with 'send as file'; HEIC silently becomes JPEG

## Definition of Done

- [ ] Behaviour for asFile TIFF/HEIC is defined and communicated

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

