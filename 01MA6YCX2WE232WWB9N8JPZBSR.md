---
id: 01MA6YCX2WE232WWB9N8JPZBSR
title: Retrying a rate-limited file send leaves a failed duplicate event and orphan upload
status: backlog
ready: false
creator: Kinan
goal: Retry reuses the same txid so one send produces one event.
context: |-
  [low-medium] lib/utils/media/media_send_pipeline.dart:218-227. Room.sendFileEvent only throws M_LIMIT_EXCEEDED from getConfig/uploadContent. The first attempt never reaches the server as a message, but the SDK already showed a pending event under txid1 marked error, kept the file in DB under cache://file/txid1, and maybe finished the main upload (thumbnail upload rate-limited). Retry builds txid2 and uploads again: real message plus a failed copy with a resend option (resend posts a real second message) plus orphaned upload. retryAfterMs is not capped: a server saying one hour makes the send loop and foreground service sleep an hour.
  Repro: hit the media upload rate limit while sending an album.
  Fix direction: pass the same txid on retry (add txid to the SendFileEvent typedef); cap the sleep.
definition-of-done: Retry uses the original txid
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:40Z
updated-at: 2026-12-19T10:43:40Z
---

# Retrying a rate-limited file send leaves a failed duplicate event and orphan upload

## Definition of Done

- [ ] Retry uses the original txid
- [ ] Sleep capped

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

