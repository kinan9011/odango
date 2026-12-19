---
id: 01MA6YASXACDV1B417MHFE384Q
title: Active call indicator shows camera for voice calls and mic for video calls
status: backlog
ready: false
creator: Kinan
goal: Icon matches the call intent.
context: |-
  [low] lib/pages/chat_list/active_call_indicator.dart:37-40: switch (room.activeMatrixRtcCallIntent) { .voice => Icons.video_call_outlined, _ => Icons.mic_outlined } is inverted.
  Repro: active voice call in a room; chat list shows a video-call icon.
  Fix: swap the branches.
definition-of-done: "Voice shows mic, video shows camera"
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:31Z
updated-at: 2026-12-19T10:42:31Z
---

# Active call indicator shows camera for voice calls and mic for video calls

## Definition of Done

- [ ] Voice shows mic, video shows camera
- [ ] Widget test for both intents

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

