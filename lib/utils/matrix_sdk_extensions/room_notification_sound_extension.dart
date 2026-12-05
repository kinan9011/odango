// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

/// How one chat sounds. Another tone later is one more value that writes
/// `set_tweak: sound` with its name: the push rule is the only place the
/// choice is stored, so nothing has to be migrated.
enum RoomNotificationSound { system, silent }

/// A room rule that notifies but has no sound tweak is the silent choice. No
/// rule, a rule with a sound and a mentions-only rule (no actions) are not.
RoomNotificationSound soundOfRoomRule(List<Object?>? actions) {
  if (actions == null || !actions.contains('notify')) {
    return RoomNotificationSound.system;
  }
  final hasSound = actions.any(
    (action) => action is Map && action['set_tweak'] == 'sound',
  );
  return hasSound ? RoomNotificationSound.system : RoomNotificationSound.silent;
}

extension RoomNotificationSoundExtension on Room {
  RoomNotificationSound get notificationSound => soundOfRoomRule(
    client.globalPushRules?.room
        ?.where((rule) => rule.ruleId == id)
        .firstOrNull
        ?.actions,
  );

  /// Writes or removes the room rule that carries the sound choice. Mute and
  /// mentions-only live in rules of the same id, so nothing is written
  /// unless the chat notifies: the level is never changed from here.
  Future<void> setNotificationSound(RoomNotificationSound sound) async {
    if (pushRuleState != PushRuleState.notify) return;
    if (sound == notificationSound) return;
    switch (sound) {
      case RoomNotificationSound.silent:
        await client.setPushRule(PushRuleKind.room, id, ['notify']);
      case RoomNotificationSound.system:
        await client.deletePushRule(PushRuleKind.room, id);
    }
  }
}
