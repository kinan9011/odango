// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/pages/chat/chat.dart';
import 'package:odango/pages/chat/events/link_preview_card.dart';
import 'package:odango/pages/chat/events/message_content.dart';
import 'package:odango/utils/link_preview.dart';

import 'utils/chat_page_harness.dart';
import 'utils/details_fixtures.dart';
import 'utils/recording_api.dart';

void main() {
  final api = RecordingApi();
  final harness = ChatPageHarness(httpClient: api);
  var counter = 0;

  setUpAll(harness.setUpAll);
  setUp(() async {
    harness.setUp();
    api.clear();
    api.getResponder = (url) => url.path.endsWith('preview_url')
        ? {'og:title': 'Preview title ${url.queryParameters['url']}'}
        : null;
    await AppSettings.showLinkPreviews.setItem(true);
  });
  tearDown(harness.tearDown);

  Room room({bool encrypted = false, Map<String, Object?>? preview}) {
    final room = detailsRoom(
      harness,
      '!msg${counter++}:example.org',
      encrypted: encrypted,
    );
    if (preview != null) putState(room, linkPreviewsEventType, preview);
    return room;
  }

  Event message(Room room, String body, {Map<String, Object?>? extra}) => Event(
    type: EventTypes.Message,
    content: {'msgtype': MessageTypes.Text, 'body': body, ...?extra},
    room: room,
    eventId: EventId('\$m${counter++}:example.org'),
    senderId: UserId('@alice:example.org'),
    originServerTs: DateTime.now(),
  );

  Future<void> show(WidgetTester tester, Event event) async {
    await harness.open(tester);
    final controller = tester.state<ChatController>(
      find.byType(ChatPageWithRoom),
    );
    final context = tester.element(find.byType(ChatPageWithRoom));
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => Material(
          type: MaterialType.transparency,
          child: Center(
            child: MessageContent(
              event,
              timeline: controller.timeline!,
              textColor: Colors.black,
              linkColor: Colors.blue,
              borderRadius: BorderRadius.zero,
              selected: false,
              bigEmojis: const {},
              onInfoTab: (_) {},
            ),
          ),
        ),
      ),
    );
    await harness.settle(tester, rounds: 4);
  }

  testWidgets('a link in a chat without encryption gets a card', (
    tester,
  ) async {
    await show(tester, message(room(), 'read https://example.org/one now'));
    expect(find.byType(LinkPreviewCard), findsOneWidget);
    expect(find.text('Preview title https://example.org/one'), findsOneWidget);
    expect(
      find.textContaining('read https://example.org/one now'),
      findsOneWidget,
    );
    expect(api.requests('preview_url'), hasLength(1));
    await harness.finish(tester);
  });

  testWidgets('an encrypted chat shows no card and asks no server', (
    tester,
  ) async {
    await show(
      tester,
      message(room(encrypted: true), 'https://example.org/secret'),
    );
    expect(find.byType(LinkPreviewCard), findsNothing);
    expect(api.requests('preview_url'), isEmpty);
    await harness.finish(tester);
  });

  testWidgets('an encrypted chat that opts in gets a card', (tester) async {
    await show(
      tester,
      message(
        room(encrypted: true, preview: {'disable': false}),
        'https://example.org/optin',
      ),
    );
    expect(find.byType(LinkPreviewCard), findsOneWidget);
    await harness.finish(tester);
  });

  testWidgets('a chat that opts out shows no card and asks no server', (
    tester,
  ) async {
    await show(
      tester,
      message(room(preview: {'disable': true}), 'https://example.org/out'),
    );
    expect(find.byType(LinkPreviewCard), findsNothing);
    expect(api.requests('preview_url'), isEmpty);
    await harness.finish(tester);
  });

  testWidgets('the global switch off hides the card and asks no server', (
    tester,
  ) async {
    await AppSettings.showLinkPreviews.setItem(false);
    await show(tester, message(room(), 'https://example.org/off'));
    expect(find.byType(LinkPreviewCard), findsNothing);
    expect(api.requests('preview_url'), isEmpty);
    await harness.finish(tester);
  });

  testWidgets('a link in the quote of a reply gets no card', (tester) async {
    await show(
      tester,
      message(
        room(),
        '> <@bob:example.org> https://example.org/quoted\n\nagreed',
        extra: {
          'm.relates_to': {
            'm.in_reply_to': {'event_id': r'$quoted:example.org'},
          },
        },
      ),
    );
    expect(find.byType(LinkPreviewCard), findsNothing);
    expect(api.requests('preview_url'), isEmpty);
    await harness.finish(tester);
  });

  testWidgets('a message without a link asks no server', (tester) async {
    await show(tester, message(room(), 'just words'));
    expect(find.byType(LinkPreviewCard), findsNothing);
    expect(api.requests('preview_url'), isEmpty);
    await harness.finish(tester);
  });

  testWidgets('a failed preview leaves the message alone', (tester) async {
    api.getResponder = null;
    api.notFound.add('preview_url');
    await show(tester, message(room(), 'broken https://example.org/gone'));
    expect(find.byType(LinkPreviewCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LinkPreviewCard),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    expect(
      find.textContaining('broken https://example.org/gone'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await harness.finish(tester);
  });
}
