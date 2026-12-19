---
id: 01MA6YBYNY8FTMJHQPWMY7T3SZ
title: "Album send is partial when a later file is too big, and the user is not told which"
status: backlog
ready: false
creator: Kinan
goal: Oversized files are detected before any file of the batch is sent.
context: |-
  [low] lib/pages/chat/send_file_dialog.dart:224-237: the maxUploadSize check is inside the per-file loop, after earlier files were sent with AlbumMark(count: N). File k throws FileTooBigMatrixException, k+1..N are never sent; album says N items but holds fewer; one generic 'too big' snackbar. A MediaCleanException by contrast only skips that file. pipeline.send returning null (SDK 20) is also ignored.
  Repro: send 3 photos + one 2GB file selection to a server with smaller limit, file 3 too big.
  Fix: check all lengths before the loop (the 'largest' loop at :151-155 already reads them), or collect too-big files into 'skipped' like clean failures, and size the album mark from what is sent.
definition-of-done: Too-big files skipped before sending and named to the user
tags:
  - bughunt
  - chat
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:09Z
updated-at: 2026-12-19T10:43:09Z
---

# Album send is partial when a later file is too big, and the user is not told which

## Definition of Done

- [ ] Too-big files skipped before sending and named to the user
- [ ] Album count matches sent items

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

