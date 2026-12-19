---
id: 01MA595JG8ZNNJAEBRPJNK5MXX
title: "Bug hunt over the whole app: find bugs and file one fix ticket each"
status: in-progress
ready: true
creator: Kinan
assignee: Kinan
goal: "Find real bugs in the odango app code, verify each one, and file one fix ticket per verified bug so they can be worked from the board."
context: |-
  Requested by the user 2026-12-18: a bug hunter goes through the app and creates tickets for the bugs it finds.
  Run after the upstream merge ticket HGM8XB so it reads the code that ships.
  Use /jaira-role-bughunt, module by module over lib/. Suggested modules: pages/chat and timeline, utils/media (send pipeline, playback temp files), push and background isolate (utils/background_push.dart), calls (utils/matrix_live_kit_calls, pages/call), settings and AppSettings, storage (utils/matrix_sdk_extensions/flutter_matrix_dart_sdk_database), sharing intent (third_party/receive_sharing_intent), saved messages, live location, export.
  Look for: concurrency and race conditions, error paths that swallow failures, unusual input, permission handling, data loss, privacy leaks, memory use on large files.
  Already known and not new: 17 baseline test failures on main; file sends hold 2-3 copies in memory because matrix SDK 18.0.0 has no streaming upload; QR-code login (MSC4108) deferred; link-preview golden churn.
  This ticket changes no code. Each finding becomes its own ticket created with jaira create and a context a stranger can act on: repro, file:line, severity.
definition-of-done: "Hunt covered the modules listed in the context; ticket note lists which modules were covered and which were skipped, with a reason"
tags:
  - bughunt
blocked-by:
  - 01MA5952F9FTNC3TR05PHGM8XB
related: []
commits: []
created-at: 2026-12-18T19:13:25Z
updated-at: 2026-12-19T10:45:44Z
updated-by: Kinan
claimed-by: DZQ75T-1434850
claimed-at: 2026-12-19T10:32:28Z
---

# Bug hunt over the whole app: find bugs and file one fix ticket each

## Definition of Done

- [ ] Hunt covered the modules listed in the context; ticket note lists which modules were covered and which were skipped, with a reason
- [ ] Every finding was verified by reading the code or running a repro; unverified suspicions are not filed
- [ ] Each verified bug is its own jaira ticket with goal, definition of done and a context with repro and file:line, tagged with an existing tag from 'jaira tags'
- [ ] Rejected suspicions are listed in a ticket note with the reason
- [ ] No source file changed by this ticket

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-19 10:45 · Kinan** — hunt coverage: covered (5 Opus hunters, files read whole): pages/chat (chat.dart, events/message, chat_event_list, message_action_runner/menu, send_file_dialog/sheet, scheduling/*), utils/scheduling/*, utils/location live share, utils/chat/message_actions; utils/media/*, utils/export/* + pages/export, pages/media_editor, pages/image_viewer, resize_video, ogg_opus_remuxer, custom_image_resizer, bounded_body, share-intent Android plugin; utils/notifications/*, main.dart, desktop_tray, app_lock/*, settings_notifications; utils/matrix_live_kit_calls/*, pages/call, pages/calls, incoming_call_dialog, key_verification_dialog; config/setting_keys, utils/client_manager/logout_cleanup/draft_store/secure_storage, matrix_sdk_extensions (user_id, notes_room, safe_init_client, db builder/cipher/purge/quarantine), chat_list, new_group, space_overview, public_room_dialog, spaces, settings (main, homeserver, password, 3pid, ignore list, folders), new_private_chat, invitation_selection, archive. Skipped/thin: events/* bubbles other than message (audio_player/image/video/album/view_once/link_preview_card), beacon_parser/geo_uri/live_locations (untrusted input, worth a second pass), round_video, edit_history/pinned/typing/recording widgets, scheduled_messages_view/schedule_sheet/send_options_menu/poll_composer_view/live_location views (budget), iOS share extension Swift (not compiled in CI) and plugin Dart lib, FCM script, widgets/app_lock.dart (grepped only), settings view files (appearance/emotes/security/import_archive; UI-heavy), matrix_sdk_extensions event/file/filtered_timeline/beacons/oidc, database_open_error, map_tile_config.
