// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:odango/utils/chat/text_direction.dart';
import 'package:odango/utils/matrix_sdk_extensions/filament_gallery.dart';

const _textOnlyMessageTypes = {
  MessageTypes.Text,
  MessageTypes.Notice,
  MessageTypes.Emote,
  MessageTypes.None,
};

extension SafeLocalizedBody on Event {
  /// [calcLocalizedBody] with the sender prefix composed here from a
  /// clean name: the SDK puts the raw name in front, and an isolate the name
  /// leaves open would reorder the body.
  String safeLocalizedBodyFallback(
    MatrixLocalizations i18n, {
    bool withSenderNamePrefix = false,
    bool hideReply = false,
    bool hideEdit = false,
    bool plaintextBody = false,
    bool removeMarkdown = false,
  }) {
    final attachments = filamentGalleryAttachments;
    final caption = content.tryGet<String>('body');
    final body = attachments.isNotEmpty
        ? [
            if (caption != null && caption.isNotEmpty) safeDisplayText(caption),
            for (final attachment in attachments)
              safeDisplayText(
                attachment.content.tryGet<String>('filename') ??
                    attachment.body,
                maxGraphemes: 255,
              ),
          ].join(', ')
        : stripBidiOverrides(
            calcLocalizedBody(
              i18n,
              hideReply: hideReply,
              hideEdit: hideEdit,
              plaintextBody: plaintextBody,
              removeMarkdown: removeMarkdown,
            ),
          );
    if (!withSenderNamePrefix ||
        redactedBecause != null ||
        type != EventTypes.Message ||
        (attachments.isEmpty && !_textOnlyMessageTypes.contains(messageType))) {
      return body;
    }
    final name = senderId == room.client.userID
        ? i18n.you
        : inlineName(senderFromMemoryOrFallback.calcDisplayname(i18n: i18n));
    return '$name: $body';
  }

  Future<String> safeLocalizedBody(
    MatrixLocalizations i18n, {
    bool withSenderNamePrefix = false,
    bool hideReply = false,
    bool hideEdit = false,
    bool plaintextBody = false,
    bool removeMarkdown = false,
  }) async {
    if (redacted) await redactedBecause?.fetchSenderUser();
    if (withSenderNamePrefix &&
        (type == EventTypes.Message || type.contains(EventTypes.Encrypted))) {
      await fetchSenderUser();
    }
    return safeLocalizedBodyFallback(
      i18n,
      withSenderNamePrefix: withSenderNamePrefix,
      hideReply: hideReply,
      hideEdit: hideEdit,
      plaintextBody: plaintextBody,
      removeMarkdown: removeMarkdown,
    );
  }
}
