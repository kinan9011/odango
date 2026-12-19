---
id: 01MA6YCYXC3CN4QZW3CEQWTWVT
title: "customImageResizer returns original bytes with w=0,h=0 on decode failure; file uploaded twice"
status: backlog
ready: false
creator: Kinan
goal: A failed image decode does not produce a 0x0 event nor a duplicate thumbnail upload.
context: |-
  [low] lib/utils/custom_image_resizer.dart:74-108. When instantiateImageCodec fails (SVG, TIFF with stripping off) the catch returns a response with the original bytes, width=height=originalWidth=0, mimeType=null. SDK generateThumbnail accepts it (0 is not larger than the limit), setImageSizeIfNull(0,0) writes w:0,h:0 into event info, 'file.size < thumbnail.size' is false so a full second copy is uploaded as thumbnail (matrix matrix_file.dart:167-209, room.dart:948-980). Animated GIFs smaller than the thumbnail size are also uploaded twice.
  Repro: send an .svg from the send dialog with Compress on.
  Fix direction: return null on failure and for animated images.
definition-of-done: Decode failure and animated images return null
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:42Z
updated-at: 2026-12-19T10:43:42Z
---

# customImageResizer returns original bytes with w=0,h=0 on decode failure; file uploaded twice

## Definition of Done

- [ ] Decode failure and animated images return null
- [ ] No w:0/h:0 in sent info

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

