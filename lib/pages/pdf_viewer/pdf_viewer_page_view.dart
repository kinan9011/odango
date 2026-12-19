// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/pdf_viewer/pdf_viewer_page.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfViewerPageView extends StatelessWidget {
  final PdfViewerPageController controller;

  const PdfViewerPageView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final event = controller.widget.event;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.close,
          onPressed: controller.close,
        ),
        title: Text(
          safeDisplayText(
            event.content.tryGet<String>('filename') ?? event.body,
            maxGraphemes: 255,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: l10n.save,
            onPressed: controller.save,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: l10n.share,
            onPressed: controller.share,
          ),
        ],
      ),
      body: FutureBuilder<MatrixFile>(
        future: controller.file,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final file = snapshot.data;
          if (snapshot.hasError || file == null) {
            return _PdfError(onRetry: controller.retry);
          }
          return PdfViewer.data(
            file.bytes,
            sourceName: controller.documentKey,
            params: PdfViewerParams(
              errorBannerBuilder: (context, error, stackTrace, documentRef) =>
                  _PdfError(onRetry: controller.retry),
            ),
          );
        },
      ),
    );
  }
}

class _PdfError extends StatelessWidget {
  final VoidCallback onRetry;

  const _PdfError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.pdfCouldNotBeOpened),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
        ],
      ),
    );
  }
}
