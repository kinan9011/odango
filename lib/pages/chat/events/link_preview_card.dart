// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat/events/message_bubble.dart';
import 'package:odango/utils/link_preview.dart';
import 'package:odango/utils/url_launcher.dart';
import 'package:odango/widgets/auto_direction.dart';
import 'package:odango/widgets/mxc_image.dart';

const _imageSize = 64.0;
const _cardMaxWidth = 320.0;

/// The card under a message with a link. It shows nothing until the preview
/// is there and nothing when there is none, so the text of the message never
/// waits for it. Title and description come from a stranger's page: they are
/// plain text, never markup.
class LinkPreviewCard extends StatelessWidget {
  const LinkPreviewCard({
    required this.preview,
    required this.url,
    required this.client,
    required this.outgoing,
    super.key,
  });

  final Future<LinkPreview?> preview;
  final Uri url;
  final Client client;
  final bool outgoing;

  @override
  Widget build(BuildContext context) => FutureBuilder<LinkPreview?>(
    future: preview,
    builder: (context, snapshot) {
      final data = snapshot.data;
      if (data == null) return const SizedBox.shrink();
      final tokens = AppTokens.of(context);
      final colors = BubbleColors.of(tokens, outgoing: outgoing);
      final image = data.image;
      final siteName = data.siteName;
      final title = data.title;
      final description = data.description;
      return Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 13,
          end: 13,
          top: 6,
          bottom: 4,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
          child: Semantics(
            link: true,
            label: L10n.of(context).linkPreview,
            child: AutoDirection(
              text: '${title ?? ''} ${description ?? ''}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Material(
                  color: outgoing
                      ? tokens.outFg.withValues(alpha: 0.16)
                      : tokens.acc.withValues(alpha: 0.14),
                  child: InkWell(
                    onTap: () =>
                        UrlLauncher(context, url.toString()).launchUrl(),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: kMinInteractiveDimension,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: outgoing
                              ? null
                              : BorderDirectional(
                                  start: BorderSide(
                                    color: tokens.acc,
                                    width: 3,
                                  ),
                                ),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (siteName != null)
                                      Text(
                                        siteName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: colors.secondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    if (title != null)
                                      Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: outgoing
                                              ? tokens.outFg
                                              : tokens.acc,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    if (description != null)
                                      Text(
                                        description,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: colors.text,
                                          fontSize: 13,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (image != null)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 8,
                                  ),
                                  child: ExcludeSemantics(
                                    child: MxcImage(
                                      uri: image,
                                      client: client,
                                      width: _imageSize,
                                      height: _imageSize,
                                      fit: BoxFit.cover,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
