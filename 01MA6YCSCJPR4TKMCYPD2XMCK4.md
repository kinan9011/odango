---
id: 01MA6YCSCJPR4TKMCYPD2XMCK4
title: Video/voice with a long non-ASCII file name cannot be played (temp file name too long)
status: backlog
ready: false
creator: Kinan
goal: "Playback temp file names are bounded regardless of the sender's file name."
context: |-
  [medium] lib/utils/media/playback_temp_file.dart:33-36 builds the name as <micros>_<n>_ + Uri.encodeComponent(mxcId + '_' + filename-or-body). Percent-encoding makes each UTF-8 byte 3 chars (CJK char = 9, emoji = 12). ~24 CJK characters, or a long caption in body with no filename, exceed 255 bytes: write fails with FileSystemException (ENAMETOOLONG), user only sees an error snackbar.
  Callers: lib/pages/image_viewer/video_player.dart:76-83, lib/pages/chat/events/audio_player.dart:180-183.
  Repro: from another client send a video named '２０２４年１２月家族旅行の動画ファイル最終版です.mp4', tap it on Android or Linux.
  Class: untrusted name used unbounded in a file path.
  Fix direction: fixed-length safe name (counter + extension cut to a few ASCII chars).
definition-of-done: Temp name length bounded; long CJK/emoji names play
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:36Z
updated-at: 2026-12-19T10:43:36Z
---

# Video/voice with a long non-ASCII file name cannot be played (temp file name too long)

## Definition of Done

- [ ] Temp name length bounded; long CJK/emoji names play
- [ ] Parametrised test over ASCII, CJK, emoji and 1000-char names

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

