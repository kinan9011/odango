// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/utils/matrix_sdk_extensions/event_extension.dart';

import 'utils/test_client.dart';

void main() {
  late Room room;

  setUpAll(() async {
    room = Room(id: RoomId('!r:x'), client: await prepareTestClient());
  });

  Event file({String? mimetype, String? filename, String body = ''}) => Event(
    type: EventTypes.Message,
    content: {
      'msgtype': MessageTypes.File,
      'body': body,
      'filename': ?filename,
      'info': {'mimetype': ?mimetype},
    },
    room: room,
    eventId: EventId(r'$pdf:x'),
    senderId: UserId('@a:x'),
    originServerTs: DateTime(2026),
  );

  final cases = <String, (Event Function(), bool)>{
    'pdf mimetype': (() => file(mimetype: 'application/pdf', body: 'a'), true),
    'upper case mimetype': (
      () => file(mimetype: 'Application/PDF', body: 'a'),
      true,
    ),
    'mimetype with parameters': (
      () => file(mimetype: 'application/pdf; charset=binary', body: 'a'),
      true,
    ),
    'missing mimetype, .pdf filename': (() => file(filename: 'a.pdf'), true),
    'missing mimetype, .pdf body': (() => file(body: 'a.pdf'), true),
    'octet-stream, upper case .PDF': (
      () => file(mimetype: 'application/octet-stream', filename: 'A.PDF'),
      true,
    ),
    'missing mimetype, .txt': (() => file(filename: 'a.txt'), false),
    'a real mimetype wins over the extension': (
      () => file(mimetype: 'image/png', filename: 'x.pdf'),
      false,
    ),
    'empty filename and body': (file, false),
  };

  for (final entry in cases.entries) {
    test('isPdf: ${entry.key}', () {
      expect(entry.value.$1().isPdf, entry.value.$2);
    });
  }
}
