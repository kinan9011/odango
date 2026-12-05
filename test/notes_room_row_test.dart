// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat_list/chat_list_item.dart';
import 'package:odango/utils/matrix_sdk_extensions/notes_room_extension.dart';
import 'package:odango/widgets/avatar.dart';

import 'utils/golden.dart';
import 'utils/space_fixtures.dart';
import 'utils/test_client.dart';

void main() {
  late Client client;

  setUpAll(() async => client = await prepareTestClient());

  Future<void> show(WidgetTester tester, Room room) => pumpGoldenWidget(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: ChatListItem(room, onTap: () {}),
    ),
    size: const Size(400, 600),
  );

  testWidgets('the notes room shows its title and a bookmark, no avatar', (
    tester,
  ) async {
    final room = testSpaceChild(client, '!notes:x', tags: [notesTag]);
    await show(tester, room);
    final l10n = L10n.of(tester.element(find.byType(ChatListItem)));
    expect(find.text(l10n.savedMessages), findsOneWidget);
    expect(find.byKey(const ValueKey('notes_badge')), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    expect(find.byType(Avatar), findsNothing);
  });

  testWidgets('another room keeps its avatar and has no bookmark', (
    tester,
  ) async {
    final room = testSpaceChild(client, '!plain:x');
    await show(tester, room);
    final l10n = L10n.of(tester.element(find.byType(ChatListItem)));
    expect(find.text(l10n.savedMessages), findsNothing);
    expect(find.byKey(const ValueKey('notes_badge')), findsNothing);
    expect(find.byType(Avatar), findsOneWidget);
  });
}
