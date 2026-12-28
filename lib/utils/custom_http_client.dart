// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:http/http.dart' as http;
import 'package:http/retry.dart' as retry;
import 'package:matrix/matrix.dart';

import 'custom_http_client_stub.dart'
    if (dart.library.io) 'custom_http_client_native.dart';

/// Creates the HTTP client used by the Matrix SDK: Cronet on Android,
/// NSURLSession on iOS/macOS, the default client elsewhere.
class CustomHttpClient {
  static http.Client createHTTPClient() =>
      retry.RetryClient(createPlatformHttpClient());

  /// Refuses new requests of [client] at once. Call it before
  /// `client.dispose()`: that drops the encryption, and a send still being
  /// retried would go out as plain text.
  ///
  /// Then closes the native client below the SDK's wrapper, whose own
  /// `close()` does nothing. Cronet and NSURLSession refuse while a request
  /// runs, for example the sync long-poll, so this tries again.
  static Future<void> close(Client client) async {
    final wrapper = client.httpClient;
    if (wrapper is! TimeoutHttpClient) return;
    final native = wrapper.inner;
    wrapper.inner = _ClosedClient();
    for (var attempt = 0; attempt < 60; attempt++) {
      try {
        return native.close();
      } catch (_) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    Logs().w('Unable to close the http client');
  }
}

class _ClosedClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw http.ClientException('Client is already closed.', request.url);
}
