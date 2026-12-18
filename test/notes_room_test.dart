// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/chat/message_actions.dart';
import 'package:odango/utils/chat/notes_content.dart';
import 'package:odango/utils/chat_list/folder_filter.dart';
import 'package:odango/utils/chat_list/folder_ref.dart';
import 'package:odango/utils/chat_list/space_tabs_model.dart';
import 'package:odango/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:odango/utils/matrix_sdk_extensions/notes_room_extension.dart';
import 'package:odango/utils/matrix_sdk_extensions/safe_room_name.dart';

import 'utils/recording_api.dart';
import 'utils/space_fixtures.dart';
import 'utils/test_client.dart';

const _newRoomId = '!1234:fakeServer.notExisting';

void main() {
  late RecordingApi api;
  late Client client;
  var counter = 0;

  setUp(() async {
    api = RecordingApi()..acceptWrites.addAll(['/tags/', '/account_data/']);
    client = await prepareTestClient(
      httpClient: api,
      clientName: 'Notes${counter++}',
    );
    client.rooms.clear();
    api.clear();
  });

  void joinNewRoom(Client on) {
    on.rooms.removeWhere((room) => room.id == _newRoomId);
    on.rooms.add(Room(id: RoomId(_newRoomId), client: on, membership: .join));
  }

  Iterable<RecordedRequest> creations() =>
      api.requests('/createRoom', method: 'POST');

  Iterable<RecordedRequest> tagWrites() =>
      api.requests('/tags/$notesTag', method: 'PUT');

  group('ensureNotesRoom', () {
    test('creates one encrypted room and tags it', () async {
      joinNewRoom(client);
      final room = await client.ensureNotesRoom();
      expect(room.id, _newRoomId);
      expect(creations(), hasLength(1));
      final body = creations().single.json! as Map;
      expect(body['invite'], isNull);
      final states = (body['initial_state'] as List).cast<Map>();
      expect(
        states.where((s) => s['type'] == 'm.room.encryption'),
        hasLength(1),
      );
      expect(tagWrites(), hasLength(1));
      expect(
        api.requests('/account_data/m.direct', method: 'PUT'),
        hasLength(1),
      );
    });

    test('a tagged room is reused', () async {
      final tagged = testSpaceChild(client, '!notes:x', tags: [notesTag]);
      client.rooms.add(tagged);
      expect(await client.ensureNotesRoom(), same(tagged));
      expect(creations(), isEmpty);
    });

    test('a second call reuses the room before the tag is synced', () async {
      joinNewRoom(client);
      final first = await client.ensureNotesRoom();
      final second = await client.ensureNotesRoom();
      expect(second, same(first));
      expect(creations(), hasLength(1));
    });

    test('two calls at once create one room', () async {
      joinNewRoom(client);
      final rooms = await Future.wait([
        client.ensureNotesRoom(),
        client.ensureNotesRoom(),
      ]);
      expect(rooms.first, same(rooms.last));
      expect(creations(), hasLength(1));
    });

    test('a failed tag write is tried once more', () async {
      joinNewRoom(client);
      var failures = 0;
      api.onRequest = (request) async {
        if (request.method == 'PUT' && request.url.path.contains('/tags/')) {
          if (failures++ == 0) throw Exception('network');
        }
      };
      final room = await client.ensureNotesRoom();
      expect(room.isNotesRoom, isTrue);
      expect(creations(), hasLength(1));
      expect(tagWrites(), hasLength(2));
    });

    test('every account gets its own room', () async {
      final otherApi = RecordingApi()
        ..acceptWrites.addAll(['/tags/', '/account_data/']);
      final other = await prepareTestClient(
        httpClient: otherApi,
        clientName: 'NotesOther${counter++}',
        userId: '@other:fakeServer.notExisting',
      );
      other.rooms.clear();
      joinNewRoom(client);
      joinNewRoom(other);
      final mine = await client.ensureNotesRoom();
      final theirs = await other.ensureNotesRoom();
      expect(mine.client, same(client));
      expect(theirs.client, same(other));
      expect(creations(), hasLength(1));
      expect(otherApi.requests('/createRoom', method: 'POST'), hasLength(1));
    });
  });

  group('chat list', () {
    Room tagged(String id, String tag) {
      final room = testSpaceChild(client, id);
      room.roomAccountData['m.tag'] = BasicEvent(
        type: 'm.tag',
        content: {
          'tags': {tag: <String, Object?>{}},
        },
      );
      return room;
    }

    test('the notes room sorts above favourites', () {
      final plain = testSpaceChild(client, '!plain:x');
      final pinned = tagged('!pinned:x', TagType.favourite);
      final notes = tagged('!notes:x', notesTag);
      final all = [pinned, plain, notes];
      final rooms = FolderFilter.apply(
        all,
        const ChatListScope(),
        FolderContext(spaces: SpaceTabsModel.build(all, nameOf: (r) => r.id)),
      );
      expect(rooms.map((r) => r.id), ['!notes:x', '!pinned:x', '!plain:x']);
    });

    test(
      'the title is the localized one, other rooms keep their name',
      () async {
        final l10n = await L10n.delegate.load(const Locale('en'));
        final notes = tagged('!notes:x', notesTag);
        final plain = testSpaceChild(client, '!plain:x');
        expect(
          notes.safeLocalizedDisplayname(MatrixLocals(l10n)),
          l10n.savedMessages,
        );
        expect(
          plain.safeLocalizedDisplayname(MatrixLocals(l10n)),
          isNot(l10n.savedMessages),
        );
      },
    );
  });

  group('save to notes', () {
    Event message(Room room, Map<String, Object?> content, {String? type}) =>
        Event(
          type: type ?? EventTypes.Message,
          content: content,
          room: room,
          eventId: EventId('\$e'),
          senderId: UserId('@alice:x'),
          originServerTs: DateTime(2030),
        );

    test('relations and mentions are not copied, the text is', () {
      final room = testSpaceChild(client, '!r:x');
      final content = notesContentFor(
        message(room, {
          'msgtype': 'm.text',
          'body': 'see https://example.org',
          'm.relates_to': {
            'm.in_reply_to': {'event_id': '\$other'},
          },
          'm.new_content': {'body': 'x'},
          'm.mentions': {
            'user_ids': ['@bob:x'],
          },
        }),
      );
      expect(content, {'msgtype': 'm.text', 'body': 'see https://example.org'});
    });

    test('an edited message is saved with its latest text and no relation', () {
      final room = testSpaceChild(client, '!r:x');
      final original = message(room, {'msgtype': 'm.text', 'body': 'old'});
      final edit = message(room, {
        'msgtype': 'm.text',
        'body': '* new',
        'm.new_content': {'msgtype': 'm.text', 'body': 'new'},
        'm.relates_to': {'rel_type': 'm.replace', 'event_id': original.eventId},
      });
      expect(notesContentFor(edit), {'msgtype': 'm.text', 'body': '* new'});
      final display = message(room, {'msgtype': 'm.text', 'body': 'new'});
      expect(notesContentFor(display), {'msgtype': 'm.text', 'body': 'new'});
    });

    test('file content keeps its url', () {
      final room = testSpaceChild(client, '!r:x');
      final content = notesContentFor(
        message(room, {
          'msgtype': 'm.file',
          'body': 'a.pdf',
          'url': 'mxc://example.org/a',
          'info': {'size': 3},
        }),
      );
      expect(content['url'], 'mxc://example.org/a');
      expect(content['info'], {'size': 3});
    });

    test('the action is offered for a message and not in the notes room', () {
      final room = testSpaceChild(client, '!r:x');
      expect(canSaveEventToNotes(message(room, {'body': 'hi'})), isTrue);
      expect(
        canSaveEventToNotes(message(room, {'body': 'hi'}, type: 'm.reaction')),
        isFalse,
      );
      room.roomAccountData['m.tag'] = BasicEvent(
        type: 'm.tag',
        content: {
          'tags': {notesTag: <String, Object?>{}},
        },
      );
      expect(canSaveEventToNotes(message(room, {'body': 'hi'})), isFalse);
    });

    test('the menu lists it only when allowed', () {
      expect(
        availableMessageActions(
          const MessageActionContext(canSaveToNotes: true),
        ),
        contains(MessageAction.saveToNotes),
      );
      expect(
        availableMessageActions(const MessageActionContext()),
        isNot(contains(MessageAction.saveToNotes)),
      );
    });
  });
}
