// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';
import 'package:odango/utils/matrix_sdk_extensions/filtered_timeline_extension.dart';
import 'package:odango/utils/matrix_sdk_extensions/notes_room_extension.dart';

const _notRelayed = ['m.relates_to', 'm.new_content', 'm.mentions'];

/// What goes into the notes room: the content of the (edited) message with
/// no reply, edit or thread relation and no mentions, so nobody is pinged and
/// the note stands on its own.
Map<String, Object?> notesContentFor(Event displayEvent) => {
  for (final entry in displayEvent.content.entries)
    if (!_notRelayed.contains(entry.key)) entry.key: entry.value,
};

bool canSaveEventToNotes(Event event) =>
    event.type == EventTypes.Message &&
    event.status.isSent &&
    !event.redacted &&
    !event.isUndecryptable &&
    !event.room.isNotesRoom;
