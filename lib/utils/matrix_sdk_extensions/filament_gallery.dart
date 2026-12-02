// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

const filamentGalleryMessageType = 'dm.filament.gallery';

extension FilamentGallery on Event {
  /// Attachment views only: keep the original event for replies and actions.
  List<Event> get filamentGalleryAttachments {
    if (type != EventTypes.Message ||
        messageType != filamentGalleryMessageType ||
        redacted) {
      return const [];
    }
    final items = content['itemtypes'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map<String, dynamic> &&
            const {
              MessageTypes.File,
              MessageTypes.Image,
              MessageTypes.Video,
              MessageTypes.Audio,
            }.contains(item['itemtype']) &&
            item['body'] is String &&
            (item['body'] as String).isNotEmpty &&
            _hasAttachmentUrl(item))
          Event(
            type: EventTypes.Message,
            content: {...item, 'msgtype': item['itemtype']},
            room: room,
            eventId: eventId,
            senderId: senderId,
            originServerTs: originServerTs,
            status: status,
          ),
    ];
  }
}

bool _hasAttachmentUrl(Map<String, dynamic> item) {
  final file = item['file'];
  final url = file == null
      ? item['url']
      : file is Map<String, dynamic>
      ? file['url']
      : null;
  final uri = url is String ? Uri.tryParse(url) : null;
  return uri != null &&
      uri.scheme == 'mxc' &&
      uri.host.isNotEmpty &&
      uri.path.length > 1;
}
