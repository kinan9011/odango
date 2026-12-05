// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:odango/config/app_config.dart';
import 'package:odango/utils/matrix_sdk_extensions/room_notification_sound_extension.dart';

/// The Android channel a message of this room is posted on. A silent room
/// gets a channel of its own, because the sound of a channel is fixed when
/// it is created.
String notificationChannelId(String roomId, RoomNotificationSound sound) =>
    switch (sound) {
      RoomNotificationSound.system => AppConfig.pushNotificationsChannelId,
      RoomNotificationSound.silent =>
        '${AppConfig.pushNotificationsChannelId}_silent_$roomId',
    };
