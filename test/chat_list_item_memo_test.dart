// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat_list/chat_list_item.dart';

import 'utils/golden.dart';
import 'utils/test_client.dart';

class _CountingRoom extends Room {
  int heroLoads = 0;
  int previewLoads = 0;
  Completer<void>? previewGate;

  _CountingRoom(String id, Client client)
    : super(id: RoomId(id), client: client);

  @override
  Future<List<User>> loadHeroUsers() async {
    heroLoads++;
    return [];
  }
}

class _CountingEvent extends Event {
  _CountingEvent(_CountingRoom room, String eventId)
    : super(
        type: EventTypes.Message,
        content: {'msgtype': MessageTypes.Text, 'body': 'hello $eventId'},
        room: room,
        eventId: EventId(eventId),
        senderId: UserId('@bob:example.org'),
        originServerTs: DateTime(2030),
      );

  @override
  Future<User?> fetchSenderUser() async {
    final counting = room as _CountingRoom;
    counting.previewLoads++;
    await counting.previewGate?.future;
    return null;
  }
}

void main() {
  late Client client;

  setUpAll(() async => client = await prepareTestClient());

  _CountingRoom chat(String id) {
    final room = _CountingRoom(id, client);
    room.lastEvent = _CountingEvent(room, r'$first');
    return room;
  }

  final shown = ValueNotifier<(Room, int)?>(null);

  Future<void> show(WidgetTester tester, Room room) async {
    shown.value = (room, (shown.value?.$2 ?? 0) + 1);
    await tester.pump();
  }

  Future<void> start(WidgetTester tester, Room room) async {
    shown.value = (room, 0);
    await pumpGoldenWidget(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: ValueListenableBuilder(
          valueListenable: shown,
          builder: (context, value, _) => ChatListItem(value!.$1, onTap: () {}),
        ),
      ),
      size: const Size(400, 600),
    );
  }

  testWidgets('hero users and preview are loaded once across rebuilds', (
    tester,
  ) async {
    final room = chat('!memo1:example.org');
    await start(tester, room);
    for (var i = 0; i < 4; i++) {
      await show(tester, room);
    }
    await tester.pumpAndSettle();

    expect(room.heroLoads, 1);
    expect(room.previewLoads, 1);
  });

  testWidgets('a new last event loads the preview again, not the heroes', (
    tester,
  ) async {
    final room = chat('!memo2:example.org');
    await start(tester, room);
    room.lastEvent = _CountingEvent(room, r'$second');
    await show(tester, room);
    await show(tester, room);
    await tester.pumpAndSettle();

    expect(room.previewLoads, 2);
    expect(room.heroLoads, 1);
    expect(find.textContaining(r'hello $second'), findsOneWidget);
  });

  testWidgets('changed heroes load the hero users again', (tester) async {
    final room = chat('!memo3:example.org');
    room.summary.mHeroes = ['@anna:example.org'];
    await start(tester, room);
    room.summary.mHeroes = ['@anna:example.org', '@carl:example.org'];
    await show(tester, room);
    await tester.pumpAndSettle();

    expect(room.heroLoads, 2);
    expect(room.previewLoads, 1);
  });

  testWidgets('equal heroes do not load the hero users again', (tester) async {
    final room = chat('!memo4:example.org');
    room.summary.mHeroes = ['@anna:example.org'];
    await start(tester, room);
    room.summary.mHeroes = ['@anna:example.org'];
    await show(tester, room);
    await tester.pumpAndSettle();

    expect(room.heroLoads, 1);
  });

  testWidgets('another room loads its own heroes and preview', (tester) async {
    final first = chat('!memo5:example.org');
    final second = chat('!memo6:example.org');
    await start(tester, first);
    await show(tester, second);
    await show(tester, second);
    await tester.pumpAndSettle();

    expect(first.heroLoads, 1);
    expect(first.previewLoads, 1);
    expect(second.heroLoads, 1);
    expect(second.previewLoads, 1);
  });

  testWidgets('a preview finishing after the row is gone does nothing', (
    tester,
  ) async {
    final room = chat('!memo7:example.org');
    room.previewGate = Completer<void>();
    await start(tester, room);
    await tester.pumpWidget(const SizedBox());
    room.previewGate!.complete();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
