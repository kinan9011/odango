// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat_list/chat_list_item.dart';
import 'package:odango/pages/chat_list/swipe_action_row.dart';
import 'package:odango/utils/chat_list/swipe_actions.dart';

import 'utils/chat_row_fixtures.dart';
import 'utils/golden.dart';
import 'utils/test_client.dart';

void main() {
  late Client client;
  late List<(String, SwipeAction)> runs;

  setUpAll(() async => client = await prepareTestClient());

  setUp(() => runs = []);

  ChatRowActions actions() => ChatRowActions(
    run: (id, action) async => runs.add((id, action)),
    more: (_, _) {},
    peek: (_, _) {},
  );

  Widget swipeRow(
    String id, {
    SwipeAction? right = SwipeAction.toggleRead,
    SwipeAction? left = SwipeAction.archive,
    bool unread = true,
    bool muted = false,
    bool pinned = false,
    bool archived = false,
  }) => SwipeActionRow(
    key: ValueKey('swipe_$id'),
    roomId: id,
    actions: actions(),
    right: right,
    left: left,
    unread: unread,
    muted: muted,
    pinned: pinned,
    archived: archived,
    child: SizedBox(height: 76, child: Center(child: Text('row $id'))),
  );

  Future<void> pumpRows(
    WidgetTester tester,
    List<Widget> rows, {
    bool rtl = false,
    bool disableAnimations = false,
  }) => pumpGoldenWidget(
    tester,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: Column(mainAxisSize: MainAxisSize.min, children: rows),
      ),
    ),
    rtl: rtl,
    size: const Size(400, 400),
  );

  Finder rowFinder(String id) => find.byKey(ValueKey('swipe_$id'));

  testWidgets('swiping right past the threshold runs the right action', (
    tester,
  ) async {
    await pumpRows(tester, [swipeRow('!a:x')]);
    await tester.drag(rowFinder('!a:x'), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(runs, [('!a:x', SwipeAction.toggleRead)]);
  });

  testWidgets('swiping left past the threshold runs the left action', (
    tester,
  ) async {
    await pumpRows(tester, [swipeRow('!a:x', left: SwipeAction.pin)]);
    await tester.drag(rowFinder('!a:x'), const Offset(-80, 0));
    await tester.pumpAndSettle();
    expect(runs, [('!a:x', SwipeAction.pin)]);
  });

  testWidgets('the revealed tile is labelled and the row closes again', (
    tester,
  ) async {
    await pumpRows(tester, [swipeRow('!a:x', archived: true)]);
    final gesture = await tester.startGesture(
      tester.getCenter(rowFinder('!a:x')),
    );
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(find.text('Unarchive'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Unarchive'), findsNothing);
  });

  testWidgets('labels follow the state of the chat', (tester) async {
    await pumpRows(tester, [
      swipeRow('!a:x', left: SwipeAction.mute, muted: true),
    ]);
    final gesture = await tester.startGesture(
      tester.getCenter(rowFinder('!a:x')),
    );
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(find.text('Unmute'), findsOneWidget);
    await gesture.up();
  });

  testWidgets('a short swipe runs nothing', (tester) async {
    await pumpRows(tester, [swipeRow('!a:x')]);
    await tester.drag(rowFinder('!a:x'), const Offset(-30, 0));
    await tester.pumpAndSettle();
    expect(runs, isEmpty);
  });

  testWidgets('a side without an action does not move or run', (tester) async {
    await pumpRows(tester, [swipeRow('!a:x', left: null)]);
    await tester.drag(rowFinder('!a:x'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(runs, isEmpty);
    expect(tester.getTopLeft(find.text('row !a:x')).dx, greaterThan(100));
  });

  testWidgets('RTL flips the directions', (tester) async {
    await pumpRows(tester, [swipeRow('!a:x')], rtl: true);
    await tester.drag(rowFinder('!a:x'), const Offset(-80, 0));
    await tester.pumpAndSettle();
    expect(runs, [('!a:x', SwipeAction.toggleRead)]);
    await tester.drag(rowFinder('!a:x'), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(runs.last, ('!a:x', SwipeAction.archive));
  });

  testWidgets('a mouse drag does nothing', (tester) async {
    await pumpRows(tester, [swipeRow('!a:x')]);
    final gesture = await tester.startGesture(
      tester.getCenter(rowFinder('!a:x')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(-250, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(runs, isEmpty);
  });

  testWidgets('with disabled animations nothing keeps running', (tester) async {
    await pumpRows(tester, [swipeRow('!a:x')], disableAnimations: true);
    await tester.drag(rowFinder('!a:x'), const Offset(80, 0));
    await tester.pump();
    expect(runs, [('!a:x', SwipeAction.toggleRead)]);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a row reused for another chat starts closed', (tester) async {
    final gesture = await (() async {
      await pumpRows(tester, [swipeRow('!a:x')]);
      final g = await tester.startGesture(tester.getCenter(rowFinder('!a:x')));
      await g.moveBy(const Offset(-60, 0));
      await tester.pump();
      return g;
    })();
    expect(find.text('Archive'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    await pumpRows(tester, [
      SwipeActionRow(
        roomId: '!b:x',
        actions: actions(),
        right: SwipeAction.toggleRead,
        left: SwipeAction.archive,
        unread: false,
        muted: false,
        pinned: false,
        archived: false,
        child: const SizedBox(height: 76, child: Text('row')),
      ),
    ]);
    expect(find.text('Archive'), findsNothing);
  });

  group('semantics custom actions', () {
    Future<void> pumpItem(WidgetTester tester, Room room) => pumpGoldenWidget(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: ChatListItem(room, onTap: () {}, actions: actions()),
      ),
      size: const Size(400, 400),
    ).then((_) => tester.pump(const Duration(seconds: 35)));

    testWidgets('the row exposes the six actions and runs them', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final room = testChat(
        client,
        '!a:x',
        name: 'Anna',
        unread: 2,
        lastBody: 'Hi',
      );
      client.rooms.add(room);
      addTearDown(() => client.rooms.remove(room));
      await pumpItem(tester, room);
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(ChatListItem),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                w.properties.label?.startsWith('Anna') == true,
          ),
        ),
      );
      final data = node.getSemanticsData();
      final ids = data.customSemanticsActionIds!;
      final labels = {
        for (final id in ids) CustomSemanticsAction.getAction(id)!.label: id,
      };
      expect(labels.keys.toSet(), {
        'Mute',
        'Pin',
        'Archive',
        'Mark as read',
        'Peek',
        'More options',
      });
      tester.semantics.performAction(
        find.semantics.byLabel(RegExp('^Anna')),
        SemanticsAction.customAction,
        args: labels['Archive'],
      );
      await tester.pump();
      expect(runs, [('!a:x', SwipeAction.archive)]);
      handle.dispose();
    });

    testWidgets('an invite and a left room have no swipe actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final invite = testChat(
        client,
        '!i:x',
        name: 'Ivy',
        membership: Membership.invite,
      );
      await pumpItem(tester, invite);
      expect(find.byType(SwipeActionRow), findsNothing);
      handle.dispose();
    });
  });
}
