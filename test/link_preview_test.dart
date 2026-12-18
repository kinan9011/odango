// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/utils/link_preview.dart';

import 'utils/details_fixtures.dart';
import 'utils/recording_api.dart';
import 'utils/test_client.dart';

String? _first(String text) => firstPreviewUrl(text)?.toString();

void main() {
  late RecordingApi api;
  late Client client;
  var counter = 0;

  setUpAll(() async {
    api = RecordingApi();
    client = await prepareTestClient(httpClient: api);
  });

  setUp(() async {
    api.clear();
    api.getResponder = null;
    api.onRequest = null;
    api.notFound.clear();
    await AppSettings.showLinkPreviews.setItem(true);
  });

  Room room({bool encrypted = false, Map<String, Object?>? preview}) {
    final room = Room(
      id: RoomId('!lp${counter++}:example.org'),
      client: client,
    );
    if (encrypted) {
      putState(room, EventTypes.Encryption, {
        'algorithm': AlgorithmTypes.megolmV1AesSha2,
      });
    }
    if (preview != null) putState(room, linkPreviewsEventType, preview);
    return room;
  }

  Uri fresh() => Uri.parse('https://example.org/page-${counter++}');

  Map<String, Object?> page({String title = 'Title'}) => {
    'og:title': title,
    'og:description': 'Description',
    'og:site_name': 'Site',
    'og:image': 'mxc://example.org/image',
  };

  group('firstPreviewUrl', () {
    test('finds an address in plain text', () {
      expect(
        _first('look at https://example.org/a now'),
        'https://example.org/a',
      );
      expect(_first('http://example.org'), 'http://example.org');
      expect(_first('HTTPS://Example.org/x'), 'https://example.org/x');
    });

    test('has none without an address', () {
      expect(_first(''), isNull);
      expect(_first('no links here, example.org is not one'), isNull);
      expect(_first('https://'), isNull);
    });

    test('takes the first of several', () {
      expect(
        _first('https://first.example/a and https://second.example/b'),
        'https://first.example/a',
      );
    });

    test('drops punctuation that ends the sentence', () {
      expect(_first('see https://example.org/a.'), 'https://example.org/a');
      expect(_first('see https://example.org/a, ok'), 'https://example.org/a');
      expect(_first('really https://example.org/a?!'), 'https://example.org/a');
      expect(_first('"https://example.org/a"'), 'https://example.org/a');
      expect(_first('(https://example.org/a)'), 'https://example.org/a');
      expect(_first('[https://example.org/a]'), 'https://example.org/a');
    });

    test('keeps a closing bracket that belongs to the address', () {
      expect(
        _first('https://en.wikipedia.org/wiki/Foo_(bar)'),
        'https://en.wikipedia.org/wiki/Foo_(bar)',
      );
      expect(
        _first('(https://en.wikipedia.org/wiki/Foo_(bar))'),
        'https://en.wikipedia.org/wiki/Foo_(bar)',
      );
    });

    test('ignores matrix and mxc links and permalinks', () {
      expect(_first('mxc://example.org/abc matrix:r/room:example.org'), isNull);
      expect(_first('https://matrix.to/#/@a:example.org'), isNull);
      expect(
        _first('https://matrix.to/#/#room:example.org https://example.org/a'),
        'https://example.org/a',
      );
    });

    test('ignores other schemes', () {
      expect(_first('ftp://example.org/a'), isNull);
      expect(_first('javascript:alert(1)'), isNull);
      expect(_first('file:///etc/passwd'), isNull);
    });

    test('ignores an address with a user name or password', () {
      expect(_first('http://user:pass@host.example/a'), isNull);
      expect(_first('https://user@host.example/'), isNull);
      expect(
        _first('http://user:pass@host.example/a https://ok.example/'),
        'https://ok.example/',
      );
    });

    test('reads the text as text, not as markup', () {
      expect(
        _first('<a href="https://example.org/a">x</a>'),
        'https://example.org/a',
      );
    });

    test('ignores an address in the quote of a reply', () {
      final reply = Event(
        type: EventTypes.Message,
        eventId: EventId(r'$reply'),
        senderId: UserId('@a:example.org'),
        originServerTs: DateTime(2030),
        room: Room(id: RoomId('!r:example.org'), client: client),
        content: {
          'msgtype': MessageTypes.Text,
          'body': '> <@b:example.org> look https://quoted.example/a\n\nI agree',
          'm.relates_to': {
            'm.in_reply_to': {'event_id': r'$quoted'},
          },
        },
      );
      expect(
        firstPreviewUrl(reply.calcUnlocalizedBody(hideReply: true)),
        isNull,
      );
      expect(firstPreviewUrl(reply.body), isNotNull);
    });
  });

  group('which rooms preview', () {
    test('a room without encryption previews by default', () {
      expect(roomAllowsLinkPreviews(room()), isTrue);
      expect(linkPreviewsShown(room()), isTrue);
    });

    test('an encrypted room does not preview by default', () {
      expect(roomAllowsLinkPreviews(room(encrypted: true)), isFalse);
      expect(linkPreviewsShown(room(encrypted: true)), isFalse);
    });

    test('a room can switch previews off', () {
      expect(roomAllowsLinkPreviews(room(preview: {'disable': true})), isFalse);
    });

    test('an encrypted room previews when it says disable: false', () {
      expect(
        roomAllowsLinkPreviews(
          room(encrypted: true, preview: {'disable': false}),
        ),
        isTrue,
      );
    });

    test('an encrypted room stays off with disable: true or no value', () {
      expect(
        roomAllowsLinkPreviews(
          room(encrypted: true, preview: {'disable': true}),
        ),
        isFalse,
      );
      expect(
        roomAllowsLinkPreviews(room(encrypted: true, preview: {})),
        isFalse,
      );
    });

    test('an unrelated value does not switch an open room off', () {
      expect(roomAllowsLinkPreviews(room(preview: {'disable': 'yes'})), isTrue);
    });

    test('the global switch off hides every preview', () async {
      await AppSettings.showLinkPreviews.setItem(false);
      expect(linkPreviewsShown(room()), isFalse);
      expect(
        linkPreviewsShown(room(encrypted: true, preview: {'disable': false})),
        isFalse,
      );
    });
  });

  group('fetchLinkPreview', () {
    test('reads the preview of the homeserver', () async {
      api.getResponder = (url) =>
          url.path.endsWith('preview_url') ? page() : null;
      final url = fresh();
      final preview = await fetchLinkPreview(client, url);
      expect(preview?.title, 'Title');
      expect(preview?.description, 'Description');
      expect(preview?.siteName, 'Site');
      expect(preview?.image, Uri.parse('mxc://example.org/image'));
      final request = api.requests('preview_url').single;
      expect(request.path, contains('/client/v1/media/preview_url'));
      expect(request.url.queryParameters['url'], url.toString());
    });

    test('asks once per address', () async {
      api.getResponder = (url) =>
          url.path.endsWith('preview_url') ? page() : null;
      final url = fresh();
      final first = fetchLinkPreview(client, url);
      final second = fetchLinkPreview(client, url);
      expect(identical(first, second), isTrue);
      await first;
      await fetchLinkPreview(client, url);
      expect(api.requests('preview_url'), hasLength(1));
    });

    test('a refused answer is no preview and is not asked again', () async {
      api.notFound.add('preview_url');
      final url = fresh();
      expect(await fetchLinkPreview(client, url), isNull);
      expect(await fetchLinkPreview(client, url), isNull);
      expect(api.requests('preview_url'), hasLength(1));
    });

    test('an answer over the size cap is no preview', () async {
      api.getResponder = (url) => url.path.endsWith('preview_url')
          ? {'og:title': 'Big', 'og:description': 'x' * (70 * 1024)}
          : null;
      expect(await fetchLinkPreview(client, fresh()), isNull);
    });

    test('a page without title and description is no preview', () async {
      api.getResponder = (url) =>
          url.path.endsWith('preview_url') ? {'og:image': 'mxc://a/b'} : null;
      expect(await fetchLinkPreview(client, fresh()), isNull);
    });

    test('an image that is not an mxc address is dropped', () async {
      api.getResponder = (url) => url.path.endsWith('preview_url')
          ? {'og:title': 'T', 'og:image': 'https://tracker.example/pixel.png'}
          : null;
      final preview = await fetchLinkPreview(client, fresh());
      expect(preview?.title, 'T');
      expect(preview?.image, isNull);
    });

    test('text is cut short and loses direction overrides', () async {
      api.getResponder = (url) => url.path.endsWith('preview_url')
          ? {'og:title': '${String.fromCharCode(0x202E)}evil ${'t' * 500}'}
          : null;
      final preview = await fetchLinkPreview(client, fresh());
      expect(preview?.title, isNot(contains(String.fromCharCode(0x202E))));
      expect(preview!.title!.length, lessThanOrEqualTo(200));
    });

    testWidgets('a slow homeserver gives no preview after 10 seconds', (
      tester,
    ) async {
      final never = Completer<void>();
      api.onRequest = (_) => never.future;
      final result = <LinkPreview?>[];
      unawaited(fetchLinkPreview(client, fresh()).then(result.add));
      await tester.pump(const Duration(seconds: 9));
      expect(result, isEmpty);
      await tester.pump(const Duration(seconds: 2));
      expect(result, [null]);
    });
  });
}
