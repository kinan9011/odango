// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show BaseRequest, StreamedResponse;
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat/chat.dart';
import 'package:odango/pages/pdf_viewer/pdf_viewer_page.dart';
import 'package:pdfrx/pdfrx.dart';

import 'utils/chat_page_harness.dart';

class _MediaServer extends FakeMatrixApi {
  Uint8List bytes = Uint8List(0);
  int status = 200;
  Completer<void>? gate;
  int downloads = 0;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final path = request.url.path;
    if (!path.contains('/media/') || !path.contains('/download/')) {
      return super.send(request);
    }
    downloads++;
    await gate?.future;
    return StreamedResponse(Stream.value(bytes), status);
  }
}

Uint8List _onePagePdf() {
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] >>',
  ];
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets) {
    out.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xref\n%%EOF\n',
  );
  return Uint8List.fromList(latin1.encode(out.toString()));
}

void main() {
  final server = _MediaServer();
  final harness = ChatPageHarness(httpClient: server);

  setUpAll(harness.setUpAll);
  late Directory cache;

  setUp(() {
    harness.setUp();
    cache = Directory.systemTemp.createTempSync('pdf_viewer_test');
    addTearDown(() => cache.deleteSync(recursive: true));
    Pdfrx.cacheDirectoryPath = cache.path;
    server
      ..bytes = _onePagePdf()
      ..status = 200
      ..gate = null
      ..downloads = 0;
  });
  tearDown(harness.tearDown);

  var counter = 0;

  Event fileEvent({
    String name = 'plan.pdf',
    String mimetype = 'application/pdf',
    Map<String, Object?>? unsigned,
  }) {
    counter++;
    return Event(
      type: EventTypes.Message,
      content: {
        'msgtype': MessageTypes.File,
        'body': name,
        'url': 'mxc://example.org/file$counter',
        'info': {'mimetype': mimetype, 'size': 1000},
      },
      room: harness.fixtureRoom,
      eventId: EventId('\$file$counter:example.org'),
      senderId: UserId('@alice:example.org'),
      originServerTs: DateTime.now(),
      unsigned: unsigned,
    );
  }

  Future<void> openChatWith(WidgetTester tester, Event event) async {
    await harness.open(tester);
    final controller = tester.state<ChatController>(
      find.byType(ChatPageWithRoom),
    );
    controller.timeline!.events.insert(0, event);
    controller.updateView();
    await harness.settle(tester, rounds: 3);
  }

  Future<void> tapFile(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await harness.settle(tester, rounds: 3);
  }

  testWidgets('tapping a PDF opens the viewer and a non-PDF does not', (
    tester,
  ) async {
    server.status = 404;
    await openChatWith(
      tester,
      fileEvent(name: 'notes.txt', mimetype: 'text/plain'),
    );
    await tapFile(tester, 'notes.txt');
    expect(find.byType(PdfViewerPage), findsNothing);
    expect(server.downloads, 1);
    await harness.finish(tester);
  });

  testWidgets('a PDF opens in the viewer with save and share in the app bar', (
    tester,
  ) async {
    await openChatWith(tester, fileEvent());
    await tapFile(tester, 'plan.pdf');
    expect(find.byType(PdfViewerPage), findsOneWidget);
    expect(find.byType(PdfViewer), findsOneWidget);
    expect(find.byIcon(Icons.download_outlined), findsOneWidget);
    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    await harness.finish(tester);
  });

  testWidgets('a PDF that is still being sent keeps the save behaviour', (
    tester,
  ) async {
    server.status = 404;
    await openChatWith(
      tester,
      fileEvent(
        unsigned: {fileSendingStatusKey: FileSendingStatus.uploading.name},
      ),
    );
    await tapFile(tester, 'plan.pdf');
    expect(find.byType(PdfViewerPage), findsNothing);
    expect(server.downloads, 1);
    await harness.finish(tester);
  });

  testWidgets('the viewer shows a loading state and survives being closed', (
    tester,
  ) async {
    server.gate = Completer<void>();
    await openChatWith(tester, fileEvent());
    await tapFile(tester, 'plan.pdf');
    expect(find.byType(PdfViewerPage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await harness.settle(tester, rounds: 2);
    expect(find.byType(PdfViewerPage), findsNothing);
    server.gate!.complete();
    await harness.settle(tester, rounds: 3);
    expect(tester.takeException(), isNull);
    await harness.finish(tester);
  });

  for (final entry in {
    'a failed download': (Uint8List(0), 500),
    'an empty file': (Uint8List(0), 200),
    'corrupt bytes': (Uint8List.fromList(utf8.encode('not a pdf')), 200),
  }.entries) {
    testWidgets('${entry.key} shows the error state with try again', (
      tester,
    ) async {
      server
        ..bytes = entry.value.$1
        ..status = entry.value.$2;
      await openChatWith(tester, fileEvent());
      await tapFile(tester, 'plan.pdf');
      expect(find.text('This PDF could not be opened'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byIcon(Icons.download_outlined), findsOneWidget);
      await harness.finish(tester);
    });
  }

  for (final (name, icon) in [
    ('save', Icons.download_outlined),
    ('share', Icons.share_outlined),
  ]) {
    testWidgets('the $name app bar action fetches the file', (tester) async {
      server.gate = Completer<void>();
      await openChatWith(tester, fileEvent());
      await tapFile(tester, 'plan.pdf');
      expect(server.downloads, 1);
      await tester.tap(find.byIcon(icon));
      await harness.settle(tester, rounds: 3);
      expect(server.downloads, 2);
      await harness.finish(tester);
    });
  }

  Future<void> loadDocument(WidgetTester tester) async {
    final listenable = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .documentRef
        .resolveListenable();
    for (var i = 0; i < 100 && listenable.document == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(listenable.error, isNull);
    expect(listenable.document, isNotNull);
  }

  testWidgets('try again downloads the file once more', (tester) async {
    server.status = 500;
    await openChatWith(tester, fileEvent());
    await tapFile(tester, 'plan.pdf');
    expect(find.text('This PDF could not be opened'), findsOneWidget);
    server
      ..status = 200
      ..gate = Completer<void>();
    await tester.tap(find.text('Try again'));
    await harness.settle(tester, rounds: 3);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('This PDF could not be opened'), findsNothing);
    server.gate!.complete();
    await harness.settle(tester, rounds: 3);
    expect(server.downloads, 2);
    expect(find.text('This PDF could not be opened'), findsNothing);
    expect(find.byType(PdfViewer), findsOneWidget);
    await loadDocument(tester);
    await harness.finish(tester);
  });

  testWidgets('try again re-opens a PDF that failed to parse', (tester) async {
    server.bytes = Uint8List.fromList(utf8.encode('not a pdf'));
    await openChatWith(tester, fileEvent());
    await tapFile(tester, 'plan.pdf');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await harness.settle(tester, rounds: 3);
    expect(find.text('This PDF could not be opened'), findsOneWidget);
    server.bytes = _onePagePdf();
    await tester.tap(find.text('Try again'));
    await harness.settle(tester, rounds: 3);
    expect(find.text('This PDF could not be opened'), findsNothing);
    await loadDocument(tester);
    await harness.finish(tester);
  });

  testWidgets('attachments of one event get different document keys', (
    tester,
  ) async {
    final first = fileEvent(name: 'a.pdf');
    final second = Event(
      type: first.type,
      content: {...first.content, 'url': 'mxc://example.org/other'},
      room: first.room,
      eventId: first.eventId,
      senderId: first.senderId,
      originServerTs: first.originServerTs,
    );
    await harness.open(tester);
    final navigator = Navigator.of(
      tester.element(find.byType(ChatPageWithRoom)),
    );
    final keys = <String>[];
    for (final event in [first, second]) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => PdfViewerPage(event)),
      );
      await harness.settle(tester, rounds: 3);
      keys.add(
        tester
            .state<PdfViewerPageController>(find.byType(PdfViewerPage))
            .documentKey,
      );
      navigator.pop();
      await harness.settle(tester, rounds: 3);
    }
    expect(keys.first, isNot(keys.last));
    await harness.finish(tester);
  });

  testWidgets('opening a PDF writes no file to disk', (tester) async {
    Set<String> files() => [Directory.systemTemp, cache]
        .expand((dir) => dir.listSync(recursive: dir == cache))
        .map((f) => f.path)
        .toSet();
    final before = files();
    await openChatWith(tester, fileEvent());
    await tapFile(tester, 'plan.pdf');
    await loadDocument(tester);
    await tester.tap(find.byIcon(Icons.close));
    await harness.settle(tester, rounds: 3);
    expect(find.byType(PdfViewerPage), findsNothing);
    expect(files().difference(before), isEmpty);
    await harness.finish(tester);
  });
}
