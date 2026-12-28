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

  /// Closes the native client below the SDK's wrapper, whose own `close()`
  /// does nothing. Cronet and NSURLSession refuse while a request runs, for
  /// example the sync long-poll of a disposed client, so this tries again.
  static Future<void> close(Client client) async {
    final wrapper = client.httpClient;
    if (wrapper is! TimeoutHttpClient) return;
    for (var attempt = 0; attempt < 60; attempt++) {
      try {
        return wrapper.inner.close();
      } catch (_) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    Logs().w('Unable to close the http client');
  }
}
