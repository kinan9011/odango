---
id: 01MA6YE8F9TF3PXR1JBY7K25MN
title: Desktop notifications copy the room avatar to the temp dir on every notification and never delete it
status: backlog
ready: false
creator: Kinan
goal: The iOS/macOS avatar copy only runs on iOS/macOS.
context: |-
  [medium, privacy on Linux] lib/utils/notifications/show_local_notification.dart:189-191: the 'macOS: DarwinNotificationDetails(attachments: await client.getIosNotificationAvatar(...))' argument is evaluated on every platform (no PlatformInfos.isMacOS guard). lib/utils/notifications/notification_avatar_extension.dart:39-48 copies the cached avatar to getTemporaryDirectory()/<micros>.png each time. On Linux/Windows nothing uses or deletes the copy. On Linux that is the shared /tmp which app_temp_directory.dart deliberately avoids; private room avatars land there with default umask. The copy has no try: if it fails (disk full) the whole notification is lost via an unhandled error since widgets/matrix.dart:553 does not await it. macOS moves the attachment so no leak there; iOS path push_helper.dart:375 is correctly guarded.
  Repro: Linux, receive a notification in a room with avatar, ls /tmp/*.png.
  Fix: wrap in 'PlatformInfos.isMacOS ? ... : null'.
definition-of-done: No temp avatar copy on Linux/Windows
tags:
  - bughunt
  - push
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:44:24Z
updated-at: 2026-12-19T10:44:24Z
---

# Desktop notifications copy the room avatar to the temp dir on every notification and never delete it

## Definition of Done

- [ ] No temp avatar copy on Linux/Windows
- [ ] Copy failure does not drop the notification

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

