// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:highlight/highlight.dart' show Mode, highlight;
import 'package:highlight/languages/all.dart' show allLanguages;
import 'package:html/parser.dart' as parser;
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat/events/html_message.dart';
import 'package:odango/utils/code_highlight_theme.dart';
import 'package:odango/utils/html_limits.dart';

import 'html_message_rich_test.dart' show htmlWidget;
import 'utils/golden.dart';
import 'utils/test_client.dart';

List<Color> _colors(WidgetTester tester) {
  final syntax = atomOneDarkTheme.values
      .map((style) => style.color)
      .whereType<Color>()
      .toSet();
  final colors = <Color>[];
  void walk(InlineSpan span) {
    if (span is! TextSpan) return;
    final color = span.style?.color;
    if (syntax.contains(color)) colors.add(color!);
    span.children?.forEach(walk);
  }

  for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
    walk(richText.text);
  }
  return colors;
}

String _plain(InlineSpan span) => span is TextSpan
    ? (span.text ?? '') + (span.children ?? []).map(_plain).join()
    : '';

void main() {
  late Room room;

  setUpAll(() async {
    final client = await prepareTestClient();
    room = Room(id: RoomId('!room:example.org'), client: client);
    highlight.registerLanguage(
      'broken',
      Mode(
        contains: [Mode(begin: r'(?<n>', end: 'x')],
      ),
    );
  });

  group('parseMessageHtml', () {
    test('the same body is parsed once', () {
      expect(
        identical(
          parseMessageHtml('<b>same-body</b>'),
          parseMessageHtml('<b>same-body</b>'),
        ),
        isTrue,
      );
    });

    test('an edited body is parsed again', () {
      final before = parseMessageHtml('<b>draft</b>');
      final after = parseMessageHtml('<b>final</b>');
      expect(identical(before, after), isFalse);
      expect(after.text, 'final');
    });

    test('the cache is bounded: the oldest body is parsed again', () {
      final first = parseMessageHtml('<i>bounded-0</i>');
      for (var i = 1; i <= 300; i++) {
        parseMessageHtml('<i>bounded-$i</i>');
      }
      expect(identical(first, parseMessageHtml('<i>bounded-0</i>')), isFalse);
    });

    test('the tree is capped like a fresh parse', () {
      final html = '<div>${List.filled(3000, '<b>x</b>').join()}</div>';
      final expected = parser.parse(html).body!;
      limitHtmlElements(expected);
      expect(parseMessageHtml(html).outerHtml, expected.outerHtml);
    });
  });

  group('highlightedCode', () {
    test('the same code and language are highlighted once', () {
      expect(
        identical(
          highlightedCode('var a = 1;', 'dart'),
          highlightedCode('var a = 1;', 'dart'),
        ),
        isTrue,
      );
    });

    test('the language is part of the key', () {
      expect(
        identical(
          highlightedCode('key-lang', 'dart'),
          highlightedCode('key-lang', 'python'),
        ),
        isFalse,
      );
    });

    test('an unknown language shows the code as it is', () {
      expect(_plain(highlightedCode('a = b', 'xyz')), 'a = b');
    });

    test('hostile code in every language never throws', () {
      final inputs = [
        '',
        '"' * 4000,
        '(' * 3000,
        '/*' * 2000,
        '\\' * 4000,
        '😀' * 300,
      ];
      for (final language in [...allLanguages.keys, 'xyz', 'LANGUAGE']) {
        for (final input in inputs) {
          expect(
            _plain(highlightedCode(input, language)),
            input,
            reason: language,
          );
        }
      }
    });

    test('a failing highlighter falls back to the plain code', () {
      expect(
        () => highlight.parse('x', language: 'broken'),
        throwsA(isA<Object>()),
        reason: 'the fixture language must really fail',
      );
      expect(_plain(highlightedCode('print(1)', 'broken')), 'print(1)');
    });
  });

  group('rendering', () {
    const html =
        '<pre><code class="language-dart">var cached = "yes";</code></pre>';

    testWidgets('a code block still renders, highlighted', (tester) async {
      await pumpGoldenWidget(tester, htmlWidget(room, html));
      expect(find.textContaining('cached', findRichText: true), findsWidgets);
      expect(_colors(tester), isNotEmpty);
    });

    testWidgets('the cached colors do not depend on the theme', (tester) async {
      await pumpGoldenWidget(tester, htmlWidget(room, html));
      final light = _colors(tester);
      await pumpGoldenWidget(
        tester,
        htmlWidget(room, html),
        brightness: Brightness.dark,
      );
      expect(light, isNotEmpty);
      expect(_colors(tester), light);
    });

    testWidgets('a broken language shows the code, not an error', (
      tester,
    ) async {
      await pumpGoldenWidget(
        tester,
        htmlWidget(
          room,
          '<pre><code class="language-broken">plain-fallback</code></pre>',
        ),
      );
      expect(
        find.textContaining('plain-fallback', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('Unable to render'), findsNothing);
    });
  });
}
