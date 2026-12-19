---
id: 01MA6YBPW696CH7X61E5KMCCMQ
title: "UserId.localpart fallbacks give empty names after SDK 20 (@:server)"
status: backlog
ready: false
creator: Kinan
goal: Display fallbacks use UserId.localpartOrId so ids with an empty localpart still show a name.
context: |-
  [low] SDK 20 made UserId.localpart a non-null String, so 'localpart ?? x' never falls back; for ids like @:server the name renders as ''. The '?.' chain makes the expression nullable so the analyzer does not flag the dead '??'.
  Sites: lib/pages/chat/events/message.dart:671 and lib/pages/chat/events/message_content.dart:363 (redactor name). Helper UserId.localpartOrId exists in lib/utils/matrix_sdk_extensions/user_id_extension.dart.
  Same class (calcDisplayname without localpartOrId fallback): lib/utils/export/export_events.dart:58 and lib/pages/image_viewer/image_viewer_view.dart:313 show empty sender name.
  Checked and fine: typed String sites poll.dart:87, input_bar.dart:187, settings_view.dart:216/318, search_filter_sheet.dart:117, settings_ignore_list_view.dart:110; own-id-only sites (settings_emotes.dart:436, client_chooser_button.dart:130/197, own_avatar.dart:67, settings.dart:55, chat_input_row.dart:431/446).
  Reachability low: needs a user id with empty localpart.
definition-of-done: All four sites use localpartOrId
tags:
  - bughunt
  - chat
  - upstream-sync
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:01Z
updated-at: 2026-12-19T10:43:01Z
---

# UserId.localpart fallbacks give empty names after SDK 20 (@:server)

## Definition of Done

- [ ] All four sites use localpartOrId
- [ ] Test with @:server id

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

