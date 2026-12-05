// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart'
    show BaseRequest, ClientException, StreamedResponse;
import 'package:matrix/matrix.dart';
import 'package:odango/utils/bounded_body.dart';
import 'package:odango/widgets/mxc_image.dart';

import 'utils/golden.dart';
import 'utils/test_client.dart';

class _MediaServer extends FakeMatrixApi {
  Object Function(Uri url)? failure;
  int requests = 0;

  @override
  Future<StreamedResponse> send(BaseRequest request) {
    if (!request.url.path.contains('/thumbnail/')) return super.send(request);
    requests++;
    final error = failure?.call(request.url);
    if (error != null) return Future.error(error);
    return Future.value(StreamedResponse(Stream.value([1, 2, 3]), 200));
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
      clientName: 'MxcErrors${counter++}',
      httpClient: server,
    );
  });

  tearDown(() => client.dispose(closeDatabase: true));

  const retry = Duration(milliseconds: 100);

  Future<void> pumpImage(WidgetTester tester) => pumpGoldenWidget(
    tester,
    MxcImage(
      uri: Uri.parse('mxc://example.org/image'),
      client: client,
      width: 24,
      height: 24,
      retryDuration: retry,
    ),
    settle: false,
  );

  Future<void> wait(WidgetTester tester, int rounds) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(retry);
    }
  }

  testWidgets('a stalled download is tried again', (tester) async {
    server.failure = (url) {
      server.failure = null;
      return ClientException('Body stalled for 0:00:30', url);
    };
    await pumpImage(tester);
    await wait(tester, 6);

    expect(server.requests, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a download that is too large is not tried again', (
    tester,
  ) async {
    server.failure = (url) =>
        BodyTooLargeException('Body is over 10 bytes', url);
    await pumpImage(tester);
    await wait(tester, 8);

    expect(server.requests, 1);
    expect(tester.takeException(), isNull);
  });
}
