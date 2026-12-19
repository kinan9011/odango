---
id: 01MA6YD0SW86M1TENXFAC8R52R
title: Image viewer video page divides by width/height from untrusted event info
status: backlog
ready: false
creator: Kinan
goal: Viewer lays out videos whose info has zero or negative w/h.
context: |-
  [low] lib/pages/image_viewer/video_player.dart:154-157: videoWidth * (height / videoHeight) with h:0 gives Infinity/NaN, negative h gives negative width. The chat bubble guards this (lib/pages/chat/events/video_player.dart:55 checks w > 0 && h > 0); the viewer does not.
  Repro: receive m.video with info {w:0,h:0}, open fullscreen: layout assert or wrong render.
  Fix: same hasSize guard.
definition-of-done: Zero/negative size handled
tags:
  - bughunt
  - media
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:44Z
updated-at: 2026-12-19T10:43:44Z
---

# Image viewer video page divides by width/height from untrusted event info

## Definition of Done

- [ ] Zero/negative size handled
- [ ] Test w:0,h:0 and negative

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

