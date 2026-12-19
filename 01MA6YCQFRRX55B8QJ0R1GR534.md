---
id: 01MA6YCQFRRX55B8QJ0R1GR534
title: Decrypted video and voice media is written to disk after the player is disposed and never deleted
status: backlog
ready: false
creator: Kinan
goal: "Decrypted playback temp files are always deleted, also when the player is disposed mid-load."
context: |-
  [medium, privacy] lib/pages/image_viewer/video_player.dart:53-100 and lib/pages/chat/events/audio_player.dart:166-206. _downloadAction awaits downloadAndDecryptAttachment, then PlaybackTempFile.write writes the decrypted file and stores it in _temp, then creates a VideoPlayerController and awaits initialize(). If the widget was disposed meanwhile, _disposeControllers already ran with _temp null; the later setState throws, catch hits 'if (!mounted) return'; the decrypted file stays in odango_tmp until next app start/logout and the native player is never disposed. Applies to view-once media too.
  Repro: open the image viewer on a video already in the local DB cache (cached = no progress callbacks, nothing aborts), swipe to the next page or close before playback starts; a <micros>_<n>_... file stays in odango_tmp.
  Sibling (low): lib/utils/resize_video.dart:42-45 and :63-65 do not delete the compressed video/thumbnail if readAsBytes throws.
  Class: temp file created after an await without mounted check, cleanup already ran.
  Fix direction: check mounted after each await; if unmounted delete the temp file and dispose the controller. Fix in PlaybackTempFile + both callers together.
definition-of-done: No decrypted temp file remains after dispose mid-load in video and audio players
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:34Z
updated-at: 2026-12-19T10:43:34Z
---

# Decrypted video and voice media is written to disk after the player is disposed and never deleted

## Definition of Done

- [ ] No decrypted temp file remains after dispose mid-load in video and audio players
- [ ] resize_video error paths delete their temp files

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

