// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart';

class BodyTooLargeException extends ClientException {
  BodyTooLargeException(super.message, super.uri);
}

/// GETs [url] and returns the body as text, or null when the answer is not a
/// success or is longer than [maxBytes]. The body is read as a stream and the
/// read stops at the cap, so a server cannot make the app buffer more than
/// that, whatever length it declares.
Future<String?> readBoundedBody(
  Client client,
  Uri url, {
  int maxBytes = 64 * 1024,
}) => readBoundedResponse(client, Request('GET', url), maxBytes: maxBytes);

/// Sends [request] and returns the whole answer as bytes. Throws a
/// [ClientException] when no answer or no further data arrives within
/// [idleTimeout], or when the body is longer than [maxBytes]. The timeout is
/// per wait, not for the whole transfer, so a slow download that keeps
/// moving is not cut. The read stops at the cap, so a server cannot make the
/// app buffer more than that, whatever length it declares.
Future<Response> sendBounded(
  Client client,
  BaseRequest request, {
  required int maxBytes,
  required Duration idleTimeout,
}) async {
  final url = request.url;
  final StreamedResponse response;
  try {
    response = await client.send(request).timeout(idleTimeout);
  } on TimeoutException {
    throw ClientException('No answer within $idleTimeout', url);
  }
  final declared = response.contentLength;
  if (declared != null && declared > maxBytes) {
    unawaited(response.stream.listen(null).cancel());
    throw BodyTooLargeException(
      'Body of $declared bytes is over $maxBytes',
      url,
    );
  }
  final body = BytesBuilder(copy: false);
  try {
    await for (final chunk in response.stream.timeout(idleTimeout)) {
      body.add(chunk);
      if (body.length > maxBytes) {
        throw BodyTooLargeException('Body is over $maxBytes bytes', url);
      }
    }
  } on TimeoutException {
    throw ClientException('Body stalled for $idleTimeout', url);
  }
  return Response.bytes(
    body.takeBytes(),
    response.statusCode,
    request: request,
    headers: response.headers,
    isRedirect: response.isRedirect,
    persistentConnection: response.persistentConnection,
    reasonPhrase: response.reasonPhrase,
  );
}

/// Sends [request] and reads the answer like [readBoundedBody].
Future<String?> readBoundedResponse(
  Client client,
  BaseRequest request, {
  int maxBytes = 64 * 1024,
}) async {
  final response = await client.send(request);
  if (response.statusCode < 200 || response.statusCode >= 300) return null;
  final declared = response.contentLength;
  if (declared != null && declared > maxBytes) return null;
  final body = BytesBuilder(copy: false);
  await for (final chunk in response.stream) {
    body.add(chunk);
    if (body.length > maxBytes) return null;
  }
  return utf8.decode(body.takeBytes(), allowMalformed: true);
}
