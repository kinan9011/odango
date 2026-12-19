---
id: 01MA6YEJ2NTK318HEB33XJG7CW
title: "Flatpak: 'Start at login' silently does nothing but is saved as on"
status: backlog
ready: false
creator: Kinan
goal: "The autostart toggle works in Flatpak or is hidden, and failures are shown."
context: |-
  [medium, Flatpak] lib/utils/desktop_tray.dart:87-110, wired at lib/pages/settings_notifications/settings_notifications_view.dart:77-82. In Flatpak XDG_CONFIG_HOME is inside the sandbox and flatpak/de.swovo.odango.yml has no xdg-config/autostart permission; Exec=/app/odango/odango does not exist on the host. onChanged is a ValueChanged<bool>, the Future is not awaited; setItem(true) is saved even if the write fails (settings_toggle_row.dart:225-227). An unquoted Exec path with spaces also breaks.
  Fix: use the Background portal (RequestBackground autostart) or hide the toggle in Flatpak; await and report write failure; quote Exec.
definition-of-done: Autostart works or is hidden in Flatpak
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:34Z
updated-at: 2026-12-19T10:44:34Z
---

# Flatpak: 'Start at login' silently does nothing but is saved as on

## Definition of Done

- [ ] Autostart works or is hidden in Flatpak
- [ ] Write failure surfaces and setting is not saved

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

