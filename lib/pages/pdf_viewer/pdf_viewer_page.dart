// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/pdf_viewer/pdf_viewer_page_view.dart';
import 'package:odango/utils/matrix_sdk_extensions/event_extension.dart';

class PdfViewerPage extends StatefulWidget {
  final Event event;

  const PdfViewerPage(this.event, {super.key});

  @override
  PdfViewerPageController createState() => PdfViewerPageController();
}

class PdfViewerPageController extends State<PdfViewerPage> {
  late Future<MatrixFile> file = widget.event.downloadAndDecryptAttachment();

  void retry() => setState(() {
    file = widget.event.downloadAndDecryptAttachment();
  });

  void close() => Navigator.of(context).pop();

  void save() => widget.event.saveFile(context);

  void share() => widget.event.shareFile(context);

  @override
  Widget build(BuildContext context) => PdfViewerPageView(this);
}
