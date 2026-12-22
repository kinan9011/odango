---
id: 01MA6YAVTYC5XARF06M2WFF38E
title: Failed sends reported as success because SDK 20 Room.sendEvent returns null instead of throwing
status: backlog
ready: false
creator: Kinan
goal: Every caller of Room.sendEvent/sendTextEvent/sendLocation/sendReaction treats a null result as failure.
context: |-
  [medium] SDK 20 (matrix-20.0.0 lib/src/room.dart:1429-1466) Room.sendEvent returns null for any MatrixException except M_FORBIDDEN, and after sendTimelineEventTimeout on network errors; EventTooLarge and M_FORBIDDEN are rethrown. Callers that take 'no exception' as sent:
  - lib/utils/scheduling/scheduled_queue.dart:56 (-> _dispatch :248-260, _store.remove :260): scheduled entry deleted though send failed, never marked failed.
  - lib/utils/notifications/notification_background_handler.dart:215-219: notification reply with displayPendingEvent:false is lost silently (client disposed right after).
  - lib/utils/matrix_sdk_extensions/matrix_live_share_ports.dart:139 sendBeacon (displayPendingEvent:false); live_share_controller.dart:293-294 resets _failures=0 so the 3-failure auto-stop never triggers.
  - lib/pages/chat/chat.dart:1786 saveToNotesAction shows 'Saved to notes' on failure.
  - lib/pages/chat/poll_composer/poll_composer.dart:149 and lib/pages/topics/topic_create_sheet.dart:77: composer closes as if sent.
  - lib/pages/chat/send_location_dialog.dart:87.
  - lib/utils/matrix_live_kit_calls/matrix_live_kit_call.dart:195-223 raise/lower hand, :314/:316 sendRtcNotification (ring silently not sent).
  - media_send_pipeline.dart / send_file_dialog.dart: pipeline.send null ignored.
  Repro: schedule a message, go offline at send time: entry vanishes from the list, only a red bubble in the timeline.
  Fix direction: one small helper that throws when sendEvent returns null; use at all sites.
definition-of-done: One helper treats a null send result as failure
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:33Z
updated-at: 2026-12-19T10:42:33Z
---

# Failed sends reported as success because SDK 20 Room.sendEvent returns null instead of throwing

## Definition of Done

- [ ] One helper treats a null send result as failure
- [ ] All listed call sites use it and surface the failure
- [ ] scheduled queue marks entry failed on null

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

