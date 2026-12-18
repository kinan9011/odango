// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat/chat_event_list.dart';

import 'utils/chat_page_harness.dart';

class _BrokenRoom extends Room {
  _BrokenRoom(String id, Client client)
    : super(id: RoomId(id), client: client, membership: Membership.join);

  @override
  Future<Timeline> getTimeline({
    void Function(int index)? onChange,
    void Function(int index)? onRemove,
    void Function(int insertID)? onInsert,
    void Function()? onNewEvent,
    void Function()? onUpdate,
    String? eventContextId,
    int? limit = Room.defaultHistoryCount,
  }) async => throw Exception('timeline unavailable');
}

void main() {
  final harness = ChatPageHarness();
  late _BrokenRoom broken;

  setUpAll(harness.setUpAll);
  setUp(() {
    harness.setUp();
    broken = _BrokenRoom('!broken:example.org', harness.client);
    harness.client.rooms.insert(0, broken);
  });
  tearDown(() async {
    harness.client.rooms.remove(broken);
    await harness.tearDown();
  });

  testWidgets('the timeline error panel works right to left', (tester) async {
    await harness.open(
      tester,
      path: '/rooms/${broken.id}',
      locale: const Locale('ar'),
    );
    final dialog = find.byType(AlertDialog);
    if (dialog.evaluate().isNotEmpty) {
      Navigator.of(tester.element(dialog)).pop();
      await harness.settle(tester, rounds: 2);
    }
    final retry = find.byKey(ChatEventList.retryKey);

    expect(retry, findsOneWidget);
    expect(Directionality.of(tester.element(retry)), TextDirection.rtl);
    expect(
      find.descendant(
        of: find.byType(ChatEventList),
        matching: find.byType(CupertinoActivityIndicator),
      ),
      findsNothing,
    );
    expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
    await harness.finish(tester);
  });
}
