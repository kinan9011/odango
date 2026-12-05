// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/pages/chat/chat.dart';
import 'package:odango/pages/chat/send_file_dialog.dart';
import 'package:odango/pages/chat/send_file_sheet.dart';
import 'package:odango/widgets/app_sheet.dart';
import 'package:odango/widgets/settings/settings_pill_button.dart';
import 'package:odango/widgets/settings/settings_toggle_row.dart';

import 'utils/chat_page_harness.dart';
import 'utils/details_fixtures.dart';
import 'utils/golden.dart';
import 'utils/media_fixtures.dart';
import 'utils/recording_api.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _Item extends DropItem {
  int reads = 0;
  bool failFirstRead = false;

  _Item.fromData(super.bytes, {required String name, String? mime, int? length})
    : super.fromData(
        name: name,
        mimeType: mime,
        length: length ?? bytes.length,
        path: '/tmp/$name',
      );

  @override
  Future<Uint8List> readAsBytes() {
    reads++;
    if (failFirstRead && reads == 1) {
      return Future.error(const FileSystemException('busy'));
    }
    return super.readAsBytes();
  }
}

void main() {
  final api = RecordingApi();
  final h = ChatPageHarness(httpClient: api);

  setUpAll(h.setUpAll);
  setUp(() {
    h.setUp();
    h.resetRooms();
    api.clear();
  });
  tearDown(h.tearDown);

  _Item image(String name) =>
      _Item.fromData(_png, name: name, mime: 'image/png');

  var counter = 0;

  Future<ChatController> drop(
    WidgetTester tester,
    List<DropItem> files, {
    bool encrypted = false,
    String? thread,
  }) async {
    final room = detailsRoom(
      h,
      '!send${counter++}:example.org',
      encrypted: encrypted,
    );
    await h.open(tester, path: '/rooms/${room.id}');
    final controller = tester.state<ChatController>(
      find.byType(ChatPageWithRoom),
    );
    if (thread != null) {
      controller.enterThread(thread);
      await h.settle(tester, rounds: 2);
    }
    controller.onDragDone(
      DropDoneDetails(
        files: files,
        localPosition: Offset.zero,
        globalPosition: Offset.zero,
      ),
    );
    await h.settle(tester, rounds: 4);
    return controller;
  }

  testWidgets('one image: preview, caption, compress and two buttons', (
    tester,
  ) async {
    await drop(tester, [image('a.png')]);
    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Send image'), findsOneWidget);
    expect(find.byKey(const ValueKey('send_preview_0')), findsOneWidget);
    expect(find.byKey(SendFileDialog.captionKey), findsOneWidget);
    expect(find.byKey(SendFileDialog.compressKey), findsOneWidget);
    expect(find.byKey(SendFileDialog.sendKey), findsOneWidget);
    expect(find.byKey(SendFileDialog.cancelKey), findsOneWidget);
    expect(find.byKey(SendFileDialog.countKey), findsNothing);
    final image0 = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const ValueKey('send_preview_0')),
        matching: find.byType(Image),
      ),
    );
    expect((image0.image as ResizeImage).width, AppInChat.previewDecode);
    await h.finish(tester);
  });

  testWidgets('three images: a count on the button, no caption field', (
    tester,
  ) async {
    await drop(tester, [image('a.png'), image('b.png'), image('c.png')]);
    expect(find.text('Send 3 images'), findsOneWidget);
    expect(find.byKey(SendFileDialog.captionKey), findsNothing);
    expect(
      find.text('You can add a caption when you send one file.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(SendFileDialog.countKey),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    await h.finish(tester);
  });

  testWidgets('25 images show 20 tiles and a plus five tile', (tester) async {
    await drop(tester, [for (var i = 0; i < 25; i++) image('i$i.png')]);
    await tester.drag(
      find.byKey(SendFileDialog.previewsKey),
      const Offset(-6000, 0),
    );
    await h.settle(tester, rounds: 2);
    expect(find.text('+5'), findsOneWidget);
    expect(find.byKey(const ValueKey('send_preview_19')), findsOneWidget);
    expect(find.byKey(const ValueKey('send_preview_20')), findsNothing);
    await h.finish(tester);
  });

  testWidgets('a document is a row with its name and size', (tester) async {
    await drop(tester, [
      _Item.fromData(
        Uint8List(2048),
        name: 'report.pdf',
        mime: 'application/pdf',
      ),
    ]);
    expect(find.text('Send file'), findsOneWidget);
    expect(find.text('report.pdf'), findsOneWidget);
    expect(find.byKey(SendFileDialog.compressKey), findsNothing);
    await h.finish(tester);
  });

  testWidgets('a very long file name is cut', (tester) async {
    await drop(tester, [
      _Item.fromData(
        Uint8List(100),
        name: '${'n' * 400}.bin',
        mime: 'application/octet-stream',
      ),
    ]);
    final longest = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => (t.data ?? '').length)
        .reduce((a, b) => a > b ? a : b);
    expect(longest, lessThanOrEqualTo(AppProfile.nameCap + 40));
    await h.finish(tester);
  });

  testWidgets('a name with an override is shown without it', (tester) async {
    await drop(tester, [
      _Item.fromData(
        Uint8List(100),
        name: 'photo\u202Egpj.exe',
        mime: 'application/octet-stream',
      ),
    ]);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .join('|');
    expect(texts.contains('\u202E'), isFalse);
    await h.finish(tester);
  });

  testWidgets('the files are read once however often the sheet rebuilds', (
    tester,
  ) async {
    final item = image('a.png');
    await drop(tester, [item]);
    for (var i = 0; i < 4; i++) {
      await tester.tap(
        find
            .descendant(
              of: find.byKey(SendFileDialog.compressKey),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(item.reads, 1);
    await h.finish(tester);
  });

  testWidgets('the compress row switches and says what it does', (
    tester,
  ) async {
    await drop(tester, [image('a.png')]);
    expect(find.text('Smaller files, less detail.'), findsOneWidget);
    final row = find.byKey(SendFileDialog.compressKey);
    expect(tester.widget<SettingsToggleRow>(row).value, isTrue);
    await tester.tap(
      find.descendant(of: row, matching: find.byType(InkWell)).first,
    );
    await h.settle(tester, rounds: 2);
    expect(tester.widget<SettingsToggleRow>(row).value, isFalse);
    expect(find.text('Smaller files, less detail.'), findsNothing);
    await h.finish(tester);
  });

  group('closing the sheet any way sends nothing', () {
    void expectNothingSent() {
      expect(api.requests('/send/'), isEmpty);
      expect(api.requests('/upload'), isEmpty);
    }

    testWidgets('a tap outside', (tester) async {
      await drop(tester, [image('a.png')]);
      await tester.tapAt(const Offset(200, 20), kind: PointerDeviceKind.touch);
      await h.settle(tester, rounds: 3);
      expect(find.byType(AppSheet), findsNothing);
      expectNothingSent();
      await h.finish(tester);
    });

    testWidgets('the close button', (tester) async {
      await drop(tester, [image('a.png')]);
      await tester.tap(find.byTooltip('Close'));
      await h.settle(tester, rounds: 3);
      expect(find.byType(AppSheet), findsNothing);
      expectNothingSent();
      await h.finish(tester);
    });

    testWidgets('Cancel', (tester) async {
      await drop(tester, [image('a.png')]);
      await tester.tap(find.byKey(SendFileDialog.cancelKey));
      await h.settle(tester, rounds: 3);
      expect(find.byType(AppSheet), findsNothing);
      expectNothingSent();
      await h.finish(tester);
    });
  });

  testWidgets('Send closes the sheet and starts the upload of the file', (
    tester,
  ) async {
    await drop(tester, [
      _Item.fromData(Uint8List(300), name: 'file.mp3', mime: 'audio/mpeg'),
    ]);
    await tester.enterText(find.byKey(SendFileDialog.captionKey), 'my caption');
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    for (var i = 0; i < 20 && api.requests('/upload').isEmpty; i++) {
      await h.settle(tester, rounds: 1);
    }
    expect(find.byType(AppSheet), findsNothing);
    expect(api.requests('/upload', method: 'POST'), isNotEmpty);
    expect(
      api.requests('/upload').first.url.queryParameters['filename'],
      'file.mp3',
    );
    for (var i = 0; i < 40; i++) {
      final sending = find.textContaining('Sending 1 files');
      if (sending.evaluate().isEmpty && i > 2) break;
      await h.settle(tester, rounds: 1);
    }
    expect(
      api.requests('/send/', method: 'PUT').single.body,
      contains('my caption'),
    );
    await h.finish(tester);
    expect(tester.takeException(), isNull);
  });

  Future<String> uploadedBody(WidgetTester tester) async {
    await drop(tester, [
      _Item.fromData(
        jpegWith([exifApp1(tiffWithGps())]),
        name: 'gps.jpg',
        mime: 'image/jpeg',
      ),
    ]);
    await tester.ensureVisible(find.byKey(SendFileDialog.asFileKey));
    await tester.tap(find.byKey(SendFileDialog.asFileKey));
    await h.settle(tester, rounds: 2);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    for (var i = 0; i < 30 && api.requests('/upload').isEmpty; i++) {
      await h.settle(tester, rounds: 1);
    }
    final body = api.requests('/upload', method: 'POST').first.body;
    for (
      var i = 0;
      i < 40 && api.requests('/send/', method: 'PUT').isEmpty;
      i++
    ) {
      await h.settle(tester, rounds: 1);
    }
    for (var i = 0; i < 40; i++) {
      final sending = find.textContaining('Sending 1 files');
      if (sending.evaluate().isEmpty && i > 2) break;
      await h.settle(tester, rounds: 1);
    }
    await h.finish(tester);
    return body;
  }

  testWidgets('T-2 a photo with a GPS position is uploaded without it', (
    tester,
  ) async {
    final body = await uploadedBody(tester);
    expect(body, isNotEmpty);
    expect(body.contains('Exif'), isFalse);
  });

  testWidgets('T-2 control: with the setting off the position goes along', (
    tester,
  ) async {
    await AppSettings.stripMediaMetadata.setItem(false);
    addTearDown(() => AppSettings.stripMediaMetadata.setItem(true));
    final body = await uploadedBody(tester);
    expect(body.contains('Exif'), isTrue);
  });

  testWidgets('the system back button closes the sheet and sends nothing', (
    tester,
  ) async {
    await drop(tester, [image('a.png')]);
    await tester.binding.handlePopRoute();
    await h.settle(tester, rounds: 3);
    expect(find.byType(AppSheet), findsNothing);
    expect(api.requests('/send/'), isEmpty);
    expect(api.requests('/upload'), isEmpty);
    await h.finish(tester);
  });

  Future<void> untilSent(WidgetTester tester, {int sends = 1}) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
      await h.settle(tester, rounds: 1);
      if (i > 1 &&
          api.requests('/send/', method: 'PUT').length >= sends &&
          find.textContaining('Sending').evaluate().isEmpty) {
        break;
      }
    }
    await h.settle(tester, rounds: 3);
  }

  Future<void> sendAndWait(WidgetTester tester) async {
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
  }

  testWidgets('the name that is sent is the raw one, the shown one is clean', (
    tester,
  ) async {
    await drop(tester, [
      _Item.fromData(
        Uint8List(300),
        name: 'au\u202Edio.mp3',
        mime: 'audio/mpeg',
      ),
    ]);
    final shown = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .join('|');
    expect(shown.contains('\u202E'), isFalse);
    await sendAndWait(tester);
    expect(
      api.requests('/upload').first.url.queryParameters['filename'],
      'au\u202Edio.mp3',
    );
    await h.finish(tester);
  });

  testWidgets('a second tap on Send does not send a second time', (
    tester,
  ) async {
    await drop(tester, [
      _Item.fromData(Uint8List(300), name: 'file.mp3', mime: 'audio/mpeg'),
    ]);
    final send = tester.widget<SettingsPillButton>(
      find.descendant(
        of: find.byKey(SendFileDialog.sendKey),
        matching: find.byType(SettingsPillButton),
      ),
    );
    send.onPressed!();
    send.onPressed!();
    await untilSent(tester);
    expect(api.requests('/upload', method: 'POST'), hasLength(1));
    expect(api.requests('/send/', method: 'PUT'), hasLength(1));
    await h.finish(tester);
  });

  testWidgets('W10 a failure before the upload does not kill the Send button', (
    tester,
  ) async {
    final controller = await drop(tester, [
      _Item.fromData(Uint8List(300), name: 'file.mp3', mime: 'audio/mpeg'),
    ], encrypted: true);
    controller.room.summary.mJoinedMemberCount = 50;
    api.forbidden.add('/members');
    final send = tester.widget<SettingsPillButton>(
      find.descendant(
        of: find.byKey(SendFileDialog.sendKey),
        matching: find.byType(SettingsPillButton),
      ),
    );
    for (var attempt = 1; attempt <= 2; attempt++) {
      await tester.runAsync(() async {
        await (Function.apply(send.onPressed!, []) as Future<void>);
      });
      await h.settle(tester, rounds: 2);
      expect(api.requests('/members'), hasLength(attempt));
      expect(find.byType(SnackBar), findsOneWidget, reason: 'told, not silent');
    }
    expect(find.byType(AppSheet), findsOneWidget);
    expect(api.requests('/upload', method: 'POST'), isEmpty);
    await h.finish(tester);
  });

  testWidgets('a refused send tells the user and sends nothing', (
    tester,
  ) async {
    final damaged = u8([
      ...box('ftyp', [...'heic'.codeUnits, 0, 0, 0, 0, ...'heic'.codeUnits]),
      ...box('mdat', List.filled(40, 1)),
    ]);
    await drop(tester, [
      _Item.fromData(damaged, name: 'x.heic', mime: 'image/heic'),
    ]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    for (var i = 0; i < 10 && find.byType(SnackBar).evaluate().isEmpty; i++) {
      await h.settle(tester, rounds: 1);
    }
    expect(find.byType(SnackBar), findsOneWidget);
    expect(api.requests('/upload', method: 'POST'), isEmpty);
    expect(api.requests('/send/', method: 'PUT'), isEmpty);
    await h.finish(tester);
  });

  Uint8List damagedHeic() => u8([
    ...box('ftyp', [...'heic'.codeUnits, 0, 0, 0, 0, ...'heic'.codeUnits]),
    ...box('mdat', List.filled(40, 1)),
  ]);

  testWidgets('R-4 a refused file in the middle is skipped, the rest is sent '
      'once and the notice names it', (tester) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    await drop(tester, [
      image('a.png'),
      _Item.fromData(damagedHeic(), name: 'x.heic', mime: 'image/heic'),
      image('c.png'),
    ]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester, sends: 2);
    final uploads = [
      for (final r in api.requests('/upload', method: 'POST'))
        r.url.queryParameters['filename'],
    ];
    // every picture uploads its thumbnail under the same name
    expect(uploads, ['a.png', 'a.png', 'c.png', 'c.png']);
    final sends = api.requests('/send/', method: 'PUT');
    expect(sends, hasLength(2));
    final contents = [
      for (final r in sends)
        (jsonDecode(r.body) as Map).cast<String, Object?>(),
    ];
    expect(contents.map((c) => c['body']), ['a.png', 'c.png']);
    expect(sends.map((r) => r.url.pathSegments.last).toSet(), hasLength(2));
    expect(contents.map((c) => (c['org.odango.album'] as Map)['i']), [0, 2]);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text(
        'This file was not sent, its location could not be removed: x.heic',
      ),
      findsOneWidget,
    );
    await h.finish(tester);
  });

  testWidgets('R-4 any other failure still stops the send and is not hidden '
      'behind the skipped-files notice', (tester) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    await drop(tester, [image('a.png'), image('b.png'), image('c.png')]);
    api.failNextSend = true;
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
    expect(find.textContaining('were not sent'), findsNothing);
    expect(
      api
          .requests('/upload', method: 'POST')
          .map((r) => r.url.queryParameters['filename'])
          .toSet(),
      {'a.png'},
    );
    await h.finish(tester);
  });

  testWidgets('R-4 two refused files are counted and named in one notice', (
    tester,
  ) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    await drop(tester, [
      _Item.fromData(damagedHeic(), name: 'x.heic', mime: 'image/heic'),
      image('b.png'),
      _Item.fromData(damagedHeic(), name: 'y.heic', mime: 'image/heic'),
    ]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
    expect(api.requests('/send/', method: 'PUT'), hasLength(1));
    expect(
      [
        for (final r in api.requests('/upload', method: 'POST'))
          r.url.queryParameters['filename'],
      ],
      ['b.png', 'b.png'],
    );
    expect(
      find.text(
        '2 files were not sent, their location could not be removed: x.heic, y.heic',
      ),
      findsOneWidget,
    );
    await h.finish(tester);
  });

  Future<void> uploadLimit(WidgetTester tester, int? bytes) async {
    await tester.runAsync(
      () => h.client.database.cacheCustomObject('media_config', {
        'm.upload.size': bytes ?? 50000000,
      }),
    );
  }

  _Item bigAudio(int length) => _Item.fromData(
    Uint8List(300),
    name: 'big.mp3',
    mime: 'audio/mpeg',
    length: length,
  );

  Finder warningButton(String label) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(label));

  testWidgets('#305 above 50 MB the user is asked first and sees the size', (
    tester,
  ) async {
    await uploadLimit(tester, 100000000);
    try {
      await drop(tester, [bigAudio(50000001)]);
      await tester.tap(find.byKey(SendFileDialog.sendKey));
      await h.settle(tester, rounds: 3);
      expect(find.text('Large file'), findsOneWidget);
      expect(find.textContaining('a file of 50.0 MB'), findsOneWidget);
      expect(api.requests('/upload', method: 'POST'), isEmpty);

      await tester.tap(warningButton('Cancel'));
      await h.settle(tester, rounds: 3);
      expect(find.text('Large file'), findsNothing);
      expect(find.byType(AppSheet), findsOneWidget);
      expect(api.requests('/upload', method: 'POST'), isEmpty);
      expect(api.requests('/send/', method: 'PUT'), isEmpty);

      await tester.tap(find.byKey(SendFileDialog.sendKey));
      await h.settle(tester, rounds: 3);
      expect(find.text('Large file'), findsOneWidget);
      await tester.tap(warningButton('Send'));
      await untilSent(tester);
      expect(api.requests('/upload', method: 'POST'), hasLength(1));
      expect(api.requests('/send/', method: 'PUT'), hasLength(1));
      await h.finish(tester);
    } finally {
      await uploadLimit(tester, null);
    }
  });

  testWidgets('#305 at exactly 50 MB nobody is asked', (tester) async {
    await uploadLimit(tester, 100000000);
    try {
      await drop(tester, [bigAudio(50000000)]);
      await tester.tap(find.byKey(SendFileDialog.sendKey));
      await untilSent(tester);
      expect(find.text('Large file'), findsNothing);
      expect(api.requests('/upload', method: 'POST'), hasLength(1));
      expect(api.requests('/send/', method: 'PUT'), hasLength(1));
      await h.finish(tester);
    } finally {
      await uploadLimit(tester, null);
    }
  });

  testWidgets('#305 a file over the 100 MB limit is refused before it is '
      'read', (tester) async {
    await uploadLimit(tester, 100000000);
    try {
      final item = bigAudio(100000001);
      await drop(tester, [item]);
      await tester.tap(find.byKey(SendFileDialog.sendKey));
      await h.settle(tester, rounds: 3);
      await tester.tap(warningButton('Send'));
      for (var i = 0; i < 10 && find.byType(SnackBar).evaluate().isEmpty; i++) {
        await h.settle(tester, rounds: 1);
      }
      expect(
        find.text(
          'Unable to send! The server only supports attachments up to 100 MB.',
        ),
        findsOneWidget,
      );
      expect(item.reads, 0);
      expect(api.requests('/upload', method: 'POST'), isEmpty);
      await h.finish(tester);
    } finally {
      await uploadLimit(tester, null);
    }
  });

  testWidgets('#305 a file on disk is read from its path and sent whole', (
    tester,
  ) async {
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('send_path_'),
    ))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    final content = List.filled(200, 'path-read-marker ').join();
    final file = File('${dir.path}/real.mp3');
    await tester.runAsync(() => file.writeAsString(content));
    await drop(tester, [
      DropItemFile(file.path, name: 'real.mp3', mimeType: 'audio/mpeg'),
    ]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    for (
      var i = 0;
      i < 100 && api.requests('/send/', method: 'PUT').isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(api.requests('/upload', method: 'POST').single.body, content);
    expect(api.requests('/send/', method: 'PUT'), hasLength(1));
    await h.finish(tester);
  });

  testWidgets('#305 a picture that was shown as a preview is read once', (
    tester,
  ) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    final item = image('a.png');
    await drop(tester, [item]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
    expect(api.requests('/send/', method: 'PUT'), hasLength(1));
    expect(item.reads, 1);
    await h.finish(tester);
  });

  testWidgets('#305 a preview that failed to load does not stop the send', (
    tester,
  ) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    final item = image('a.png')..failFirstRead = true;
    await drop(tester, [item]);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
    expect(api.requests('/send/', method: 'PUT'), hasLength(1));
    expect(item.reads, 2);
    await h.finish(tester);
  });

  Future<List<Map<String, Object?>>> sentContents(
    WidgetTester tester, {
    required bool album,
  }) async {
    await AppSettings.showThumbnailsInTimeline.setItem(false);
    addTearDown(() => AppSettings.showThumbnailsInTimeline.setItem(true));
    await drop(tester, [image('a.png'), image('b.png')]);
    if (!album) await tester.tap(find.byKey(SendFileDialog.albumKey));
    await h.settle(tester, rounds: 2);
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester, sends: 2);
    return [
      for (final r in api.requests('/send/', method: 'PUT'))
        (jsonDecode(r.body) as Map).cast<String, Object?>(),
    ];
  }

  testWidgets('two pictures with the album switch on carry one album mark', (
    tester,
  ) async {
    final sent = await sentContents(tester, album: true);
    expect(sent, hasLength(2));
    final marks = sent.map((c) => c['org.odango.album']).toList();
    expect(marks.every((m) => m is Map), isTrue);
    expect((marks[0] as Map)['id'], (marks[1] as Map)['id']);
    expect(sent.any((c) => c.containsKey('org.odango.not_album')), isFalse);
    await h.finish(tester);
  });

  testWidgets('with the album switch off every picture is marked not-album', (
    tester,
  ) async {
    final sent = await sentContents(tester, album: false);
    expect(sent, hasLength(2));
    expect(sent.every((c) => c['org.odango.not_album'] == true), isTrue);
    expect(sent.any((c) => c.containsKey('org.odango.album')), isFalse);
    await h.finish(tester);
  });

  testWidgets('a rate limited upload is tried again in the same thread', (
    tester,
  ) async {
    final controller = await drop(tester, [
      _Item.fromData(Uint8List(300), name: 'file.mp3', mime: 'audio/mpeg'),
    ], thread: r'$root');
    expect(controller.activeThreadId, r'$root');
    api.limitNextWrite = '/upload';
    await tester.tap(find.byKey(SendFileDialog.sendKey));
    await untilSent(tester);
    expect(api.requests('/upload', method: 'POST'), hasLength(2));
    final send = api.requests('/send/', method: 'PUT').single;
    final relates = (jsonDecode(send.body) as Map)['m.relates_to'] as Map;
    expect(relates['rel_type'], 'm.thread');
    expect(relates['event_id'], r'$root');
    await h.finish(tester);
  });

  testWidgets('the sheet opens on the nearest navigator, not the root one', (
    tester,
  ) async {
    final nested = GlobalKey<NavigatorState>();
    await pumpGoldenWidget(
      tester,
      Navigator(
        key: nested,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => showSendFileSheet(
                context: context,
                room: h.room,
                files: [image('a.png')],
                threadRootEventId: null,
                threadLastEventId: null,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      size: const Size(400, 720),
      settle: false,
    );
    await tester.tap(find.text('open'));
    await h.settle(tester, rounds: 3);
    expect(
      find.descendant(
        of: find.byWidget(nested.currentWidget!),
        matching: find.byType(AppSheet),
      ),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(200, 20));
    await h.settle(tester, rounds: 3);
    expect(find.byType(AppSheet), findsNothing);
    expect(nested.currentState!.canPop(), isFalse);
  });

  testWidgets('goldens: one image, three images and a file', (tester) async {
    final cases = <String, List<DropItem>>{
      'one': [image('a.png')],
      'three': [image('a.png'), image('b.png'), image('c.png')],
      'file': [
        _Item.fromData(
          Uint8List(2048),
          name: 'report.pdf',
          mime: 'application/pdf',
        ),
      ],
    };
    for (final entry in cases.entries) {
      for (final variant in goldenVariants) {
        await pumpGoldenWidget(
          tester,
          Builder(
            builder: (context) => SendFileDialog(
              key: ValueKey('${entry.key}${variant.suffix}'),
              room: h.room,
              files: entry.value,
              outerContext: context,
              threadLastEventId: null,
              threadRootEventId: null,
            ),
          ),
          brightness: variant.brightness,
          rtl: variant.rtl,
          locale: variant.locale,
          size: const Size(400, 720),
          settle: false,
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/in_chat_c_send_file_${entry.key}_${variant.suffix}.png',
          ),
        );
      }
    }
  });
}
