// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

const notesTag = 'com.swovo.odango.notes';

final _creating = Expando<Future<Room>>('notesRoomCreation');
final _created = Expando<Room>('notesRoomCreated');

extension NotesRoomExtension on Room {
  bool get isNotesRoom =>
      membership == Membership.join &&
      (tags.containsKey(notesTag) || identical(_created[client], this));
}

extension NotesClientExtension on Client {
  Room? get notesRoom => rooms.where((room) => room.isNotesRoom).firstOrNull;

  /// The room of this account that holds the saved messages. One creation
  /// runs at a time per account, so two taps make one room.
  Future<Room> ensureNotesRoom() {
    final existing = notesRoom;
    if (existing != null) return Future.value(existing);
    return _creating[this] ??= _createNotesRoom().whenComplete(
      () => _creating[this] = null,
    );
  }

  Future<Room> _createNotesRoom() async {
    final roomId = await createGroupChat();
    final room = getRoomById(roomId) ?? Room(id: roomId, client: this);
    // The tag only shows up after the next sync; until then the room is
    // remembered here so a second call does not create another one.
    _created[this] = room;
    try {
      await room.addTag(notesTag);
    } catch (_) {
      await room.addTag(notesTag);
    }
    await room.addToDirectChat(userID!);
    return room;
  }
}
