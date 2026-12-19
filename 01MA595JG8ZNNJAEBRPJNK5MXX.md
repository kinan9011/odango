---
id: 01MA595JG8ZNNJAEBRPJNK5MXX
title: "Bug hunt over the whole app: find bugs and file one fix ticket each"
status: signoff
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
updated-at: 2026-12-19T11:00:27Z
updated-by: Kinan
claimed-by: DZQ75T-1434850
claimed-at: 2026-12-19T10:32:28Z
outcome-what: "Ran a 5-hunter Opus bug hunt over lib/ at 32a33f18a (chat/send/scheduling, media/export, push/background, calls, settings/storage/chat list); filed 49 fix tickets following NK5MXX; no code changed"
outcome-why: User asked for a bug hunt after the upstream sync so verified bugs land on the board as workable tickets
outcome-resolves: "Every verified finding is its own ticket with repro and file:line; rejected suspicions and coverage/skips recorded in notes. Checked concurrency, error paths, unusual input, permissions in each module."
review-summary: "Review of a no-code bug-hunt ticket (diff empty; worktree only carries the pre-existing CLAUDE.md/AGENTS.md/graphify cache changes, none from this ticket). The hunt read lib/ at 32a33f18a in five module groups and filed 49 fix tickets, all follows=NK5MXX, all in backlog, each with goal, DoD and a context naming file:line and a severity. Coverage and skips are in the 'hunt coverage' note; rejected suspicions and seed dispositions in the 'rejected suspicions' note. I spot-checked 13 tickets against the code at HEAD and the matrix-20.0.0 SDK source: 2T20QP, 01RGVS, 3HAVJ5, WFF38E, 1GR534, 2XMCK4, 67JJB5, CJF4MS, Y6QM17 (reproduced the Uri FormatException with dart run), 46GAAV, C0PBHH, PAZ2KR, KMCCMQ. Every one of the 13 core claims holds at the cited lines. No duplicates found; 2T20QP and VARNYD touch the same connect() cleanup in call_view_model.dart but have different triggers."
review-gaps: |-
  note: edge: DoD 3 asks for a repro in every context, but 23 of 49 have no repro step. Most state the trigger in prose (D2ZKZP, 75KJY4, CJF4MS, Y6QM17). GF0GM3, TTK30A, FTVFG1, GR1RJX, ZMJ0DH, 197YQ0 have no reproducible steps; GF0GM3 and ZMJ0DH also say part of the claim is unverified. Fix: add a repro note to each of those six.
  note: edge: the 10 seeds S1-S10 are not described anywhere on the board, so a reader cannot check them. S2-S10 map to tickets in the rejected-suspicions note. S1 only says 'RV12 id has 43 not 44 chars; helper matrix_room_id.dart is right'; the note does not say whether S1 was rejected or filed (likely 67JJB5). Fix: one note listing S1-S10 with their text and outcome.
  note: limit: tags push and settings are new on this board. No existing tag (bughunt, chat, ci, media, upstream-sync) fits notifications or settings, so they are acceptable. Call tickets went under chat, as no calls tag exists.
  note: elsewhere: 2XMCK4 repro says to tap the video on Android or Linux. On Linux, video_player.dart:41 opens saveFile and never plays, so only voice messages trigger the bug there. Fix the repro on 2XMCK4.
  note: elsewhere: 2T20QP and VARNYD both fix leftover delayed-leave and subscription state in connect() at call_view_model.dart:335-372. They are not duplicates, but fix them in one change.
review-verdict: "accept: DoD 1, 2, 4 and 5 are met and DoD 3 is mostly met; all 13 spot-checked tickets hold at the cited code. Gaps are repro coverage on six tickets and the S1 seed wording, both notes."
review-round: 1
review-verdict-gaps: |-
  note: edge: DoD 3 asks for a repro in every context, but 23 of 49 have no repro step. Most state the trigger in prose (D2ZKZP, 75KJY4, CJF4MS, Y6QM17). GF0GM3, TTK30A, FTVFG1, GR1RJX, ZMJ0DH, 197YQ0 have no reproducible steps; GF0GM3 and ZMJ0DH also say part of the claim is unverified. Fix: add a repro note to each of those six.
  note: edge: the 10 seeds S1-S10 are not described anywhere on the board, so a reader cannot check them. S2-S10 map to tickets in the rejected-suspicions note. S1 only says 'RV12 id has 43 not 44 chars; helper matrix_room_id.dart is right'; the note does not say whether S1 was rejected or filed (likely 67JJB5). Fix: one note listing S1-S10 with their text and outcome.
  note: limit: tags push and settings are new on this board. No existing tag (bughunt, chat, ci, media, upstream-sync) fits notifications or settings, so they are acceptable. Call tickets went under chat, as no calls tag exists.
  note: elsewhere: 2XMCK4 repro says to tap the video on Android or Linux. On Linux, video_player.dart:41 opens saveFile and never plays, so only voice messages trigger the bug there. Fix the repro on 2XMCK4.
  note: elsewhere: 2T20QP and VARNYD both fix leftover delayed-leave and subscription state in connect() at call_view_model.dart:335-372. They are not duplicates, but fix them in one change.
review-check: "1. Run: jaira list --json and count the tickets whose follows ends in NK5MXX. Expect 49, all in backlog.  2. Run: jaira show NK5MXX and read the notes 'hunt coverage' and 'rejected suspicions'.  3. Open lib/pages/settings_homeserver/settings_homeserver.dart line 87 (ticket Y6QM17). Run in a dart file: Uri(scheme:'https', host:'example.com:8448', port:8448). Expect FormatException: Illegal IPv6 address.  4. Open lib/pages/chat/chat.dart lines 1682-1688 (PAZ2KR). Expect the lookup to use selectedEvents.first.senderId, not event.senderId.  5. Open lib/utils/notifications/push_helper.dart lines 182-189 (01RGVS). Expect catchError((_) => null) followed by client.onSync.value! and clientName!.  6. Run: git status --short. Expect only M CLAUDE.md, ?? AGENTS.md and ?? graphify-out/cache/, with nothing under lib/ or test/."
---

# Bug hunt over the whole app: find bugs and file one fix ticket each

## Definition of Done

- [x] Hunt covered the modules listed in the context; ticket note lists which modules were covered and which were skipped, with a reason
  proof: notes 'hunt coverage' on NK5MXX list covered and skipped modules with reasons
- [x] Every finding was verified by reading the code or running a repro; unverified suspicions are not filed
  proof: each hunter verified by reading code/SDK source; E6 reproduced with dart run; unverified items listed as caveats in ticket contexts (D2 Synapse assumption, C6 olm impact) or rejected in 'rejected suspicions' note
- [x] Each verified bug is its own jaira ticket with goal, definition of done and a context with repro and file:line, tagged with an existing tag from 'jaira tags'
  proof: 49 tickets created with --follows NK5MXX, goal/dod/context, tags from jaira tags (bughunt + chat/media; new push, settings where none fitted): 2T20QP VARNYD 9JME5J RC3DKE 0AYZXA 83YV7W GF0GM3 TTK30A TBHEEJ FE384Q WFF38E PAZ2KR 3KZ4KA 7MV9QG KMCCMQ HMXMC6 STPGFX 3E5TZZ Y7T3SZ 75KJY4 1GR534 2XMCK4 NH0VYA JPZBSR QWTWVT C8R52R 9TC9KA Y5CSRX 35Q20W 01RGVS 3HAVJ5 7K25MN 46GAAV C0PBHH 197YQ0 ZMJ0DH XJG7CW WVDBTZ F898XC FTVFG1 67JJB5 CJF4MS YJPH6H Y6QM17 D2ZKZP PB34MW EHNZTA PWHPQD GR1RJX
- [x] Rejected suspicions are listed in a ticket note with the reason
  proof: ticket note 'rejected suspicions' (includes rejected/narrowed seeds S9, S6)
- [x] No source file changed by this ticket
  proof: git status --short shows only pre-existing M CLAUDE.md, ?? AGENTS.md, ?? graphify-out/cache/; nothing under lib/ test/

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress
- **2026-12-19 10:45 · Kinan** — hunt coverage: covered (5 Opus hunters, files read whole): pages/chat (chat.dart, events/message, chat_event_list, message_action_runner/menu, send_file_dialog/sheet, scheduling/*), utils/scheduling/*, utils/location live share, utils/chat/message_actions; utils/media/*, utils/export/* + pages/export, pages/media_editor, pages/image_viewer, resize_video, ogg_opus_remuxer, custom_image_resizer, bounded_body, share-intent Android plugin; utils/notifications/*, main.dart, desktop_tray, app_lock/*, settings_notifications; utils/matrix_live_kit_calls/*, pages/call, pages/calls, incoming_call_dialog, key_verification_dialog; config/setting_keys, utils/client_manager/logout_cleanup/draft_store/secure_storage, matrix_sdk_extensions (user_id, notes_room, safe_init_client, db builder/cipher/purge/quarantine), chat_list, new_group, space_overview, public_room_dialog, spaces, settings (main, homeserver, password, 3pid, ignore list, folders), new_private_chat, invitation_selection, archive. Skipped/thin: events/* bubbles other than message (audio_player/image/video/album/view_once/link_preview_card), beacon_parser/geo_uri/live_locations (untrusted input, worth a second pass), round_video, edit_history/pinned/typing/recording widgets, scheduled_messages_view/schedule_sheet/send_options_menu/poll_composer_view/live_location views (budget), iOS share extension Swift (not compiled in CI) and plugin Dart lib, FCM script, widgets/app_lock.dart (grepped only), settings view files (appearance/emotes/security/import_archive; UI-heavy), matrix_sdk_extensions event/file/filtered_timeline/beacons/oidc, database_open_error, map_tile_config.
- **2026-12-19 10:45 · Kinan** — rejected suspicions: SEEDS - S9 as originally worded (Linux/Windows copy avatar to temp) holds only partly: Linux/Windows use the persistent getNotificationAvatarPath cache, but the macOS: DarwinNotificationDetails argument at show_local_notification.dart:189 is evaluated on every platform so getIosNotificationAvatar copies to temp on Linux/Windows too -> filed as 7K25MN. S6 retry-sends-twice: partly; first attempt cannot reach server as a message (sendEvent never throws M_LIMIT_EXCEEDED) so no automatic double send, but a failed duplicate + orphan upload remains -> filed JPZBSR with that narrower claim. S1 noted RV12 id has 43 not 44 base64url chars; helper matrix_room_id.dart is right. All other seeds (S2 7MV9QG, S3 PAZ2KR, S4 CJF4MS, S5 WFF38E, S7 YJPH6H, S8 01RGVS, S10 KMCCMQ) verified. OTHER rejected: typed RoomId/UserId/EventId as map keys/string compare (extension types implementing String, fine); setSendingClient loading old client's room (first await yields before setState); scrollToIndex(eventIndex+1) off by one (upstream, no visible effect); undecryptable Edit/Copy (gated on readable); poll maxSelection<=0 (clamped); ScheduledQueue _userCameOnline mode check (validation forbids untilOnline on server entries); send_file_dialog label controller after dispose; goToNewRoomAction context after go; message.dart:129 ownMessage active client (ChatPage key includes clientName); member LiveKit URL receiving our OpenID token (by design, https enforced); attacker-chosen membershipID key sharing (Olm-encrypted to owner); (index+1)%256 vs keyRingSize 255 (native behaviour unverifiable); call_kit_params token to avatar URL (own homeserver); AppSettings RMW races (SharedPreferences cache sync); config.json trust (validated), MDM trusted; draft store write after logout (guarded); init failure deleting account list (SafeInitClient keeps data); 3PID client_secret guessable (same as upstream); clients==null branch in push_helper (unreachable); PinLockout/PinEntry/appLockMustBlock/resolvePushGateway correct; background_tab_port listener dead code not bug; video thumbnail mimetype (magic bytes first); downloadMxcCached key clash; _convertToCircularImage pixel cap (server thumbnails first); media editor rotation order; JSON export key stripping; Ogg remuxer; share filter path checks; notification avatar path traversal via encoded / in mxc id (unproven, depends on homeserver).
- **2026-12-19 10:45 · Kinan** — bughunt: done at 32a33f18a - 49 findings (tickets) in 5 module groups, first hunt; concurrency, error paths, input, permissions checked; tickets: 2T20QP VARNYD 9JME5J RC3DKE 0AYZXA 83YV7W GF0GM3 TTK30A TBHEEJ FE384Q WFF38E PAZ2KR 3KZ4KA 7MV9QG KMCCMQ HMXMC6 STPGFX 3E5TZZ Y7T3SZ 75KJY4 1GR534 2XMCK4 NH0VYA JPZBSR QWTWVT C8R52R 9TC9KA Y5CSRX 35Q20W 01RGVS 3HAVJ5 7K25MN 46GAAV C0PBHH 197YQ0 ZMJ0DH XJG7CW WVDBTZ F898XC FTVFG1 67JJB5 CJF4MS YJPH6H Y6QM17 D2ZKZP PB34MW EHNZTA PWHPQD GR1RJX; files: see hunt coverage note
- **2026-12-19 10:49 · Kinan** — review: done at 32a33f18a
- **2026-12-19 10:49 · Kinan** — report: bug hunt of 5 module groups at 32a33f18a filed 49 fix tickets (all follow NK5MXX, all in backlog, new tags push and settings); review spot-checked 13 of 49, all hold, verdict accept; no source changed | signoff, context unknown (subagent transport, workers do not outlive me) | person must accept in signoff; 23 contexts lack a repro step (GF0GM3 TTK30A FTVFG1 GR1RJX ZMJ0DH 197YQ0 have none), thin coverage in events/* bubbles, beacon_parser/geo_uri/live_locations, round_video, iOS share extension, widgets/app_lock.dart; 36 tickets not independently re-verified
- **2026-12-19 11:00 · Kinan** — accepted by Kinan in chat 2026-12-19 ("i accept the tickets"); moved to done by teamlead with --force to carry out that decision; no seen-by-a-person items were open.
