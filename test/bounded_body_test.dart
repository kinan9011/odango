// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:odango/utils/bounded_body.dart';

class _Server extends BaseClient {
  _Server(this.chunks, {this.contentLength});

  final Stream<List<int>> chunks;
  final int? contentLength;
  int status = 200;

  @override
  Future<StreamedResponse> send(BaseRequest request) async =>
      StreamedResponse(chunks, status, contentLength: contentLength);
}

void main() {
  final url = Uri.parse('https://example.org/x');

  test('a small body is returned as text', () async {
    final client = _Server(Stream.value(utf8.encode('{"a":1}')));
    expect(await readBoundedBody(client, url, maxBytes: 100), '{"a":1}');
  });

  test('a declared length over the cap is refused before any read', () async {
    var read = false;
    final client = _Server(
      Stream.fromFuture(
        Future(() {
          read = true;
          return [1];
        }),
      ),
      contentLength: 1000,
    );
    expect(await readBoundedBody(client, url, maxBytes: 100), isNull);
    expect(read, isFalse);
  });

  test('a stream that lies about its length stops at the cap', () async {
    var chunks = 0;
    final endless = Stream<List<int>>.periodic(Duration.zero, (_) {
      chunks++;
      return List.filled(40, 0x61);
    });
    final client = _Server(endless);
    expect(await readBoundedBody(client, url, maxBytes: 100), isNull);
    expect(chunks, lessThan(10));
  });

  test('a body of exactly the cap is accepted', () async {
    final client = _Server(Stream.value(List.filled(100, 0x61)));
    expect(await readBoundedBody(client, url, maxBytes: 100), hasLength(100));
  });

  test('an error status gives nothing', () async {
    final client = _Server(Stream.value(utf8.encode('{}')))..status = 404;
    expect(await readBoundedBody(client, url, maxBytes: 100), isNull);
  });

  group('sendBounded', () {
    const idle = Duration(milliseconds: 50);
    Future<Response> send(Client client, {int maxBytes = 100}) => sendBounded(
      client,
      Request('GET', url),
      maxBytes: maxBytes,
      idleTimeout: idle,
    );

    test('a normal body comes back unchanged with its status', () async {
      final client = _Server(Stream.value([1, 2, 3]))..status = 404;
      final response = await send(client);
      expect(response.bodyBytes, [1, 2, 3]);
      expect(response.statusCode, 404);
    });

    test('a body of exactly the cap is accepted', () async {
      final client = _Server(Stream.value(List.filled(100, 1)));
      expect((await send(client)).bodyBytes, hasLength(100));
    });

    test('a body over the cap is refused without reading all of it', () async {
      var chunks = 0;
      final endless = Stream<List<int>>.periodic(Duration.zero, (_) {
        chunks++;
        return List.filled(40, 1);
      });
      await expectLater(
        send(_Server(endless)),
        throwsA(isA<BodyTooLargeException>()),
      );
      expect(chunks, lessThan(10));
    });

    test('a declared length over the cap is refused before any read', () async {
      var chunks = 0;
      final endless = Stream<List<int>>.periodic(Duration.zero, (_) {
        chunks++;
        return [1];
      });
      await expectLater(
        send(_Server(endless, contentLength: 1000)),
        throwsA(isA<BodyTooLargeException>()),
      );
      expect(chunks, 0);
    });

    test('an answer that never starts times out', () async {
      await expectLater(
        send(_Silent()),
        throwsA(
          isA<ClientException>()
              .having((e) => e.message, 'message', contains('No answer'))
              .having((e) => e is BodyTooLargeException, 'too large', false),
        ),
      );
    });

    test('a body that stalls half way times out', () async {
      final stalled = StreamController<List<int>>()..add([1, 2, 3]);
      addTearDown(stalled.close);
      await expectLater(
        send(_Server(stalled.stream)),
        throwsA(
          isA<ClientException>()
              .having((e) => e.message, 'message', contains('stalled'))
              .having((e) => e is BodyTooLargeException, 'too large', false),
        ),
      );
    });

    test('a slow body that keeps moving is not cut', () async {
      final slow = Stream<List<int>>.periodic(
        const Duration(milliseconds: 20),
        (_) => [1],
      ).take(10);
      expect((await send(_Server(slow))).bodyBytes, hasLength(10));
    });
  });
}

class _Silent extends BaseClient {
  @override
  Future<StreamedResponse> send(BaseRequest request) =>
      Completer<StreamedResponse>().future;
}
