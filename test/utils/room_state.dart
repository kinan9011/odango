// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: invalid_use_of_internal_member

import 'package:matrix/matrix.dart';

/// The SDK keeps `Room.states` read-only and has no way to drop a state, so a
/// test empties the content of every state of [type] instead.
void clearState(Room room, String type) {
  for (final entry in {...?room.states[type]}.entries) {
    room.setState(
      Event(
        type: type,
        stateKey: entry.key,
        content: const {},
        room: room,
        eventId: EventId('\$cleared_${type}_${entry.key}'),
        senderId: entry.value.senderId,
        originServerTs: DateTime(2030),
      ),
    );
  }
}
