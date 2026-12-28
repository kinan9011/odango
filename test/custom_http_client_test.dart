// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:matrix/matrix.dart';
import 'package:odango/utils/custom_http_client.dart';

class _BusyClient extends http.BaseClient {
  int attempts = 0;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError();

  @override
  void close() {
    if (++attempts < 3) throw StateError('cannot close with running requests');
    closed = true;
  }
}

class _FakeClient extends Fake implements Client {
  _FakeClient(this.httpClient);

  @override
  final http.Client httpClient;
}

void main() {
  testWidgets('close reaches the native client and waits for running '
      'requests', (tester) async {
    final native = _BusyClient();
    final client = _FakeClient(
      FixedTimeoutHttpClient(native, const Duration(minutes: 1)),
    );
    unawaited(CustomHttpClient.close(client));
    expect(native.closed, isFalse);
    await expectLater(
      client.httpClient.get(Uri.https('example.org')),
      throwsA(isA<http.ClientException>()),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(native.closed, isTrue);
    expect(native.attempts, 3);
  });
}
