// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';

import 'package:cronet_http/cronet_http.dart';
import 'package:cupertino_http/cupertino_http.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';

/// Only the TCP connect. A total request timeout would kill the sync
/// long-poll that shares this client.
const ioConnectionTimeout = Duration(seconds: 30);

HttpClient createIoHttpClient() =>
    HttpClient()..connectionTimeout = ioConnectionTimeout;

/// Let's Encrypt roots for older Android versions come from
/// `android/app/src/main/res/xml/network_security_config.xml`, which Cronet
/// respects.
http.Client createPlatformHttpClient() {
  if (Platform.isAndroid) {
    try {
      return CronetClient.fromCronetEngine(
        CronetEngine.build(),
        closeEngine: true,
      );
    } catch (_) {
      Logs().d(
        'No cronet provider available. Using default http client. OS proxy won\'t be used!',
      );
      return IOClient(createIoHttpClient());
    }
  }
  if (Platform.isIOS || Platform.isMacOS) {
    // The default configuration caches responses unencrypted on disk.
    // It also gives up after 60 s without data, too short for joining a large
    // room. The SDK has its own limit of 30 minutes.
    return CupertinoClient.fromSessionConfiguration(
      URLSessionConfiguration.ephemeralSessionConfiguration()
        ..timeoutIntervalForRequest = const Duration(minutes: 30),
    );
  }
  return http.Client();
}
