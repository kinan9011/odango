// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart'
    show BaseRequest, ClientException, StreamedResponse;
import 'package:matrix/matrix.dart';
import 'package:odango/utils/client_download_content_extension.dart';
import 'package:odango/utils/custom_http_client.dart';

import 'utils/test_client.dart';

class _MediaServer extends FakeMatrixApi {
  Stream<List<int>> Function() body = () => Stream.value([1, 2, 3]);
  int status = 200;
  final media = <Uri>[];
  String? authorization;

  @override
  Future<StreamedResponse> send(BaseRequest request) {
    final path = request.url.path;
    if (!path.contains('/media/') ||
        !(path.contains('/download/') || path.contains('/thumbnail/'))) {
      return super.send(request);
    }
    media.add(request.url);
    authorization = request.headers['authorization'];
    return Future.value(StreamedResponse(body(), status));
  }
}

void main() {
  late _MediaServer server;
  late Client client;
  var counter = 0;

  setUp(() async {
    server = _MediaServer();
    client = await prepareTestClient(
      loggedIn: true,
      clientName: 'Download${counter++}',
      httpClient: server,
    );
  });

  tearDown(() => client.dispose(closeDatabase: true));

  test('a normal download is unchanged', () async {
    final mxc = Uri.parse('mxc://example.org/normal');
    expect(await client.downloadMxcCached(mxc), [1, 2, 3]);
    expect(server.media.single.path, endsWith('/download/example.org/normal'));
    expect(server.authorization, 'Bearer 1234');
  });

  test('an over-cap thumbnail is rejected without buffering it all', () async {
    var chunks = 0;
    server.body = () => Stream<List<int>>.periodic(Duration.zero, (_) {
      chunks++;
      return List.filled(1024 * 1024, 0);
    });
    await expectLater(
      client.downloadMxcCached(
        Uri.parse('mxc://example.org/huge'),
        width: 64,
        height: 64,
        isThumbnail: true,
      ),
      throwsA(isA<ClientException>()),
    );
    expect(
      chunks,
      lessThanOrEqualTo(maxThumbnailDownloadBytes ~/ (1024 * 1024) + 2),
    );
  });

  test('a full file may be larger than a thumbnail', () async {
    server.body = () => Stream.fromIterable([
      for (var i = 0; i < 11; i++) List.filled(1024 * 1024, 0),
    ]);
    final data = await client.downloadMxcCached(
      Uri.parse('mxc://example.org/big'),
    );
    expect(data, hasLength(11 * 1024 * 1024));
  });

  test('an error status still throws the Matrix error', () async {
    server
      ..status = 404
      ..body = () =>
          Stream.value(utf8.encode('{"errcode":"M_NOT_FOUND","error":"gone"}'));
    await expectLater(
      client.downloadMxcCached(Uri.parse('mxc://example.org/gone')),
      throwsA(isA<MatrixException>()),
    );
  });

  test('the shared http client has a connection timeout', () {
    final http = CustomHttpClient.customHttpClient();
    addTearDown(http.close);
    expect(http.connectionTimeout, CustomHttpClient.connectionTimeout);
  });
}
