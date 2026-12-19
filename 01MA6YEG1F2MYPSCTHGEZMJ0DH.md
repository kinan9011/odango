---
id: 01MA6YEG1F2MYPSCTHGEZMJ0DH
title: "Desktop tray: null native handle aborts startup; no check for tray support hides the window for good"
status: backlog
ready: false
creator: Kinan
goal: Tray failures never prevent app start or trap a hidden window.
context: |-
  [low-medium] lib/utils/desktop_tray.dart:24-28. setPreventClose(true) and the close-to-tray listener are installed first; then TrayIcon.create()! runs. nativeapi returns null when the native handle is 0, throwing in main before runApp (no GUI). TrayManager.isSupported() is never checked: where the icon is created but no StatusNotifier host exists (plain GNOME), closing hides the window with no way back.
  Not verified: exact native conditions for a 0 handle.
  Fix: check support first, install close-to-tray only once a tray exists, handle null.
definition-of-done: Null tray handle and unsupported tray handled
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:32Z
updated-at: 2026-12-19T10:44:32Z
---

# Desktop tray: null native handle aborts startup; no check for tray support hides the window for good

## Definition of Done

- [ ] Null tray handle and unsupported tray handled

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

