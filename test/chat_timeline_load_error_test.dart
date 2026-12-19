// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat/chat.dart';
import 'package:odango/pages/chat/chat_event_list.dart';

import 'utils/chat_page_harness.dart';

class _FlakyRoom extends Room {
  int attempts = 0;
  int failFirst = 0;
  Completer<void>? gate;

  _FlakyRoom(String id, Client client)
    : super(id: RoomId(id), client: client, membership: Membership.join);

  @override
  Future<Timeline> getTimeline({
    void Function(int index)? onChange,
    void Function(int index)? onRemove,
    void Function(int insertID)? onInsert,
    void Function()? onNewEvent,
    void Function()? onUpdate,
    EventId? eventContextId,
    int? limit = Room.defaultHistoryCount,
  }) async {
    attempts++;
    await gate?.future;
    if (attempts <= failFirst) throw Exception('timeline unavailable');
    return super.getTimeline(
      onChange: onChange,
      onRemove: onRemove,
      onInsert: onInsert,
      onNewEvent: onNewEvent,
      onUpdate: onUpdate,
      eventContextId: eventContextId,
      limit: limit,
    );
  }
}

void main() {
  final harness = ChatPageHarness();
  late _FlakyRoom flaky;

  setUpAll(harness.setUpAll);
  setUp(() {
    harness.setUp();
    flaky = _FlakyRoom('!flaky:example.org', harness.client);
    harness.client.rooms.insert(0, flaky);
  });
  tearDown(() async {
    harness.client.rooms.remove(flaky);
    await harness.tearDown();
  });

  final spinner = find.descendant(
    of: find.byType(ChatEventList),
    matching: find.byType(CupertinoActivityIndicator),
  );
  final retry = find.byKey(ChatEventList.retryKey);

  String message(WidgetTester tester) =>
      L10n.of(tester.element(find.byType(ChatEventList))).chatLoadFailed;

  Future<void> closeErrorReport(WidgetTester tester) async {
    final dialog = find.byType(AlertDialog);
    if (dialog.evaluate().isEmpty) return;
    Navigator.of(tester.element(dialog)).pop();
    await harness.settle(tester, rounds: 2);
    expect(dialog, findsNothing);
  }

  ChatController controller(WidgetTester tester) =>
      tester.state<ChatController>(find.byType(ChatPageWithRoom));

  testWidgets(
    'a timeline that cannot be loaded shows an error, not a spinner',
    (tester) async {
      final handle = tester.ensureSemantics();
      flaky.failFirst = 2;
      await harness.open(tester, path: '/rooms/${flaky.id}');

      await closeErrorReport(tester);

      expect(retry, findsOneWidget);
      expect(spinner, findsNothing);
      expect(find.text(message(tester)), findsOneWidget);
      expect(
        find.semantics.byLabel(RegExp(RegExp.escape(message(tester)))),
        findsOneWidget,
      );
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
      expect(controller(tester).timeline, isNull);
      expect(tester.takeException(), isNull);
      handle.dispose();
      await harness.finish(tester);
    },
  );

  testWidgets('retry shows the spinner while loading, then the timeline', (
    tester,
  ) async {
    flaky.failFirst = 2;
    await harness.open(tester, path: '/rooms/${flaky.id}');
    await closeErrorReport(tester);
    expect(retry, findsOneWidget);

    flaky.gate = Completer<void>();
    await tester.tap(retry);
    await harness.settle(tester, rounds: 2);

    expect(flaky.attempts, 3);
    expect(spinner, findsOneWidget);
    expect(retry, findsNothing);

    flaky.gate!.complete();
    await harness.settle(tester);

    expect(controller(tester).timeline, isNotNull);
    expect(spinner, findsNothing);
    expect(retry, findsNothing);
    expect(tester.takeException(), isNull);
    await harness.finish(tester);
  });

  testWidgets('a failing retry shows the error again without looping', (
    tester,
  ) async {
    flaky.failFirst = 100;
    await harness.open(tester, path: '/rooms/${flaky.id}');
    expect(flaky.attempts, 2);
    await closeErrorReport(tester);

    await tester.tap(retry);
    await harness.settle(tester);
    await closeErrorReport(tester);

    expect(flaky.attempts, 4);
    expect(retry, findsOneWidget);
    expect(spinner, findsNothing);
    expect(tester.takeException(), isNull);
    await harness.finish(tester);
  });

  testWidgets('a chat that is still loading shows the spinner', (tester) async {
    flaky.gate = Completer<void>();
    await harness.open(tester, path: '/rooms/${flaky.id}');

    expect(spinner, findsOneWidget);
    expect(retry, findsNothing);

    flaky.gate!.complete();
    await harness.settle(tester);
    expect(controller(tester).timeline, isNotNull);
    await harness.finish(tester);
  });
}
