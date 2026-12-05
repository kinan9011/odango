// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat/events/link_preview_card.dart';
import 'package:odango/utils/link_preview.dart';
import 'package:odango/widgets/mxc_image.dart';

import 'utils/golden.dart';
import 'utils/test_client.dart';

const _full = LinkPreview(
  title: 'A <b>bold</b> &amp; title',
  description: '<script>alert(1)</script> described',
  siteName: 'example.org',
  image: null,
);

void main() {
  late Client client;

  setUpAll(() async {
    client = await prepareTestClient();
  });

  Widget card(
    Future<LinkPreview?> preview, {
    bool outgoing = false,
    Widget? above,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ?above,
      LinkPreviewCard(
        preview: preview,
        url: Uri.parse('https://example.org/a'),
        client: client,
        outgoing: outgoing,
      ),
    ],
  );

  testWidgets('shows site name, title and description', (tester) async {
    await pumpGoldenWidget(tester, card(Future.value(_full)));
    expect(find.text('example.org'), findsOneWidget);
    expect(find.text('A <b>bold</b> &amp; title'), findsOneWidget);
    expect(find.text('<script>alert(1)</script> described'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('title and description are text, not markup', (tester) async {
    await pumpGoldenWidget(tester, card(Future.value(_full)));
    expect(find.byType(Text), findsNWidgets(3));
    expect(find.byType(RichText), findsNWidgets(3));
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.textSpan, isNull);
      expect(text.data, isNotNull);
    }
  });

  testWidgets('a missing preview shows nothing', (tester) async {
    await pumpGoldenWidget(tester, card(Future.value(null)));
    expect(find.byType(Text), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('a failed fetch shows nothing and no error', (tester) async {
    final pending = Completer<LinkPreview?>();
    await pumpGoldenWidget(tester, card(pending.future));
    pending.completeError(StateError('boom'));
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsNothing);
    expect(find.byType(InkWell), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a slow preview does not block the message', (tester) async {
    final pending = Completer<LinkPreview?>();
    await pumpGoldenWidget(
      tester,
      card(pending.future, above: const Text('the message')),
      settle: false,
    );
    expect(find.text('the message'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
    pending.complete(_full);
    await tester.pumpAndSettle();
    expect(find.text('the message'), findsOneWidget);
    expect(find.text('example.org'), findsOneWidget);
  });

  testWidgets('is a link for assistive technology', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpGoldenWidget(tester, card(Future.value(_full)));
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Link preview')),
    );
    expect(node.getSemanticsData().flagsCollection.isLink, isTrue);
    expect(
      find.bySemanticsLabel(RegExp('A <b>bold</b> &amp; title')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the tap target is at least 48 by 48', (tester) async {
    await pumpGoldenWidget(
      tester,
      card(Future.value(const LinkPreview(title: 'T'))),
    );
    final size = tester.getSize(find.byType(InkWell));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('long text is cut, not overflowing', (tester) async {
    await pumpGoldenWidget(
      tester,
      card(
        Future.value(
          LinkPreview(
            title: 'word ' * 200,
            description: 'long ' * 400,
            siteName: 'site' * 100,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(InkWell)).width, lessThanOrEqualTo(320));
  });

  Future<void> drainImageRetry(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }

  group('direction', () {
    final withImage = LinkPreview(
      title: 'title',
      image: Uri.parse('mxc://example.org/image'),
    );

    testWidgets('the image trails the text', (tester) async {
      await pumpGoldenWidget(
        tester,
        card(Future.value(withImage)),
        settle: false,
      );
      expect(
        tester.getCenter(find.byType(MxcImage)).dx,
        greaterThan(tester.getCenter(find.text('title')).dx),
      );
      await drainImageRetry(tester);
    });

    testWidgets('a right to left title puts the image on the left', (
      tester,
    ) async {
      await pumpGoldenWidget(
        tester,
        card(
          Future.value(
            LinkPreview(
              title: 'عنوان الصفحة',
              image: Uri.parse('mxc://example.org/image'),
            ),
          ),
        ),
        rtl: true,
        settle: false,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(find.byType(MxcImage)).dx,
        lessThan(tester.getCenter(find.text('عنوان الصفحة')).dx),
      );
      await drainImageRetry(tester);
    });

    testWidgets('a right to left title is laid out from the right', (
      tester,
    ) async {
      await pumpGoldenWidget(
        tester,
        card(Future.value(const LinkPreview(title: 'عنوان الصفحة'))),
        rtl: true,
      );
      expect(tester.takeException(), isNull);
      final card0 = tester.getRect(find.byType(InkWell));
      final title = tester.getRect(find.text('عنوان الصفحة'));
      expect(card0.right - title.right, lessThan(title.left - card0.left));
    });
  });
}
