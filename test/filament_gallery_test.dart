// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n_en.dart';
import 'package:odango/utils/matrix_sdk_extensions/filament_gallery.dart';
import 'package:odango/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:odango/utils/matrix_sdk_extensions/safe_localized_body.dart';

import 'utils/filament_gallery_fixtures.dart';
import 'utils/test_client.dart';

void main() {
  late Client client;
  late Room room;
  final locals = MatrixLocals(L10nEn());

  setUpAll(() async {
    client = await prepareTestClient();
    client.backgroundSync = false;
    room = client.rooms.first;
  });
  tearDownAll(() => client.dispose(closeDatabase: true));

  Event gallery(
    Map<String, dynamic> content, {
    Map<String, dynamic>? unsigned,
  }) => Event(
    type: EventTypes.Message,
    content: content,
    room: room,
    eventId: EventId(r'$gallery:example.org'),
    senderId: UserId('@alice:example.org'),
    originServerTs: DateTime(2026),
    unsigned: unsigned,
  );

  test('both PDFs retain their metadata without changing the source event', () {
    final content = filamentGalleryContent();
    final original = jsonEncode(content);
    final source = gallery(content);
    final attachments = source.filamentGalleryAttachments;
    expect(attachments.map((e) => e.body), [
      'visa-letter.pdf',
      'itinerary.pdf',
    ]);
    for (final (index, attachment) in attachments.indexed) {
      expect(attachment.messageType, MessageTypes.File);
      expect(attachment.isAttachmentEncrypted, isTrue);
      expect(attachment.content['file'], content['itemtypes'][index]['file']);
      expect(attachment.infoMap, content['itemtypes'][index]['info']);
      expect(attachment.room, same(room));
      expect(attachment.eventId, source.eventId);
      expect(attachment.senderId, source.senderId);
      expect(attachment.originServerTs, source.originServerTs);
      expect(attachment.status, source.status);
    }
    expect(jsonEncode(content), original);
  });

  test('previews include filenames and caption with safe display text', () {
    final content = filamentGalleryContent()..['body'] = 'Travel documents';
    content['itemtypes'][0]['body'] = 'visa\u202e-letter.pdf';
    final source = gallery(content);
    expect(
      source.safeLocalizedBodyFallback(locals, withSenderNamePrefix: true),
      'Alice: Travel documents, visa -letter.pdf, itinerary.pdf',
    );
    expect(
      source.filamentGalleryAttachments.first.body,
      'visa\u202e-letter.pdf',
    );
  });

  test('malformed items do not hide valid files or crash parsing', () {
    final content = filamentGalleryContent();
    final valid = content['itemtypes'][1];
    content['itemtypes'] = [
      null,
      42,
      'file',
      {'itemtype': 'm.file', 'body': 42},
      {'itemtype': 'm.file', 'body': 'missing.pdf'},
      {'itemtype': 'm.file', 'body': 'bad.pdf', 'file': 'invalid'},
      {'itemtype': 'm.file', 'body': 'bad.pdf', 'url': 'https://example.org/a'},
      {'itemtype': 'm.file', 'body': 'bad.pdf', 'url': 'mxc:///a'},
      {'itemtype': 'm.file', 'body': 'bad.pdf', 'url': 'mxc://example.org/'},
      {'itemtype': 'unknown', 'body': 'bad.pdf', 'url': 'mxc://example.org/a'},
      valid,
    ];
    expect(
      gallery(content).filamentGalleryAttachments.single.body,
      'itinerary.pdf',
    );
    for (final items in [null, 42, 'files', <String, dynamic>{}, <dynamic>[]]) {
      expect(
        gallery({...content, 'itemtypes': items}).filamentGalleryAttachments,
        isEmpty,
      );
    }
  });

  test('plain attachments work and normal messages are unchanged', () {
    final content = filamentGalleryContent();
    final item = content['itemtypes'][0] as Map<String, dynamic>;
    item.remove('file');
    item['url'] = 'mxc://example.org/plain';
    expect(
      gallery(content).filamentGalleryAttachments.first.isAttachmentEncrypted,
      isFalse,
    );
    final text = gallery({'msgtype': 'm.text', 'body': 'hello'});
    expect(text.filamentGalleryAttachments, isEmpty);
    expect(text.safeLocalizedBodyFallback(locals), 'hello');
  });

  test('redacted galleries expose no files or filenames', () {
    final source = gallery(
      filamentGalleryContent(),
      unsigned: {
        'redacted_because': {
          'type': EventTypes.Redaction,
          'event_id': r'$redaction:example.org',
          'sender': '@alice:example.org',
          'origin_server_ts': 1,
          'content': <String, dynamic>{},
        },
      },
    );
    expect(source.redacted, isTrue);
    expect(source.filamentGalleryAttachments, isEmpty);
    expect(source.safeLocalizedBodyFallback(locals), isNot(contains('.pdf')));
  });

  test(
    'downloads decrypt each file independently and verify its hash',
    () async {
      final content = filamentGalleryContent();
      final expected = <Uint8List>[];
      final ciphertext = <Uint8List>[];
      for (var index = 0; index < 2; index++) {
        final bytes = Uint8List.fromList(
          utf8.encode('%PDF-1.7 document $index'),
        );
        final encrypted = await MatrixFile(
          bytes: bytes,
          name: 'test.pdf',
        ).encrypt();
        expected.add(bytes);
        ciphertext.add(encrypted.data);
        content['itemtypes'][index]['file'] = {
          'url': 'mxc://example.org/encrypted-gallery-$index',
          'v': 'v2',
          'key': {
            'alg': 'A256CTR',
            'ext': true,
            'k': encrypted.k,
            'key_ops': ['decrypt', 'encrypt'],
            'kty': 'oct',
          },
          'iv': encrypted.iv,
          'hashes': {'sha256': encrypted.sha256},
        };
      }
      final attachments = gallery(content).filamentGalleryAttachments;
      for (final (index, attachment) in attachments.indexed) {
        final file = await attachment.downloadAndDecryptAttachment(
          downloadCallback: (uri) async {
            expect(uri.path, endsWith('/encrypted-gallery-$index'));
            return ciphertext[index];
          },
        );
        expect(file.bytes, expected[index]);
        expect(file.name, attachment.body);
        expect(file.mimeType, 'application/pdf');
      }
      final file = content['itemtypes'][0]['file'] as Map<String, dynamic>;
      file['hashes'] = {'sha256': base64.encode(Uint8List(32))};
      await expectLater(
        gallery(
          content,
        ).filamentGalleryAttachments.first.downloadAndDecryptAttachment(
          downloadCallback: (_) async => ciphertext.first,
        ),
        throwsA(contains('Unable to decrypt file')),
      );
    },
  );
}
