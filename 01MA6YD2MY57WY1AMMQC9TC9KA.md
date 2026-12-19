---
id: 01MA6YD2MY57WY1AMMQC9TC9KA
title: "Web: videos with 64-bit MP4 box sizes cannot be sent (ByteData.getUint64 unsupported)"
status: backlog
ready: false
creator: Kinan
goal: Metadata stripper works on web for MP4/MOV with largesize boxes.
context: |-
  [low, web only; fails closed] lib/utils/media/media_metadata_stripper.dart:327 (_hasPrimaryItem) and :400 (_walkBoxes) call ByteData.getUint64, which dart2js throws UnsupportedError for. The Ogg remuxer already works around this.
  Repro: send an MP4/MOV with a 64-bit box size (mdat over 4 GB, GoPro, OBS) from the web build: cannotClean -> isUncleanableImage -> _hasPrimaryItem throws outside any try; generic send error.
  Fix: read two getUint32 halves.
definition-of-done: No getUint64 on web path
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:45Z
updated-at: 2026-12-19T10:43:45Z
---

# Web: videos with 64-bit MP4 box sizes cannot be sent (ByteData.getUint64 unsupported)

## Definition of Done

- [ ] No getUint64 on web path
- [ ] Test with a largesize box

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

