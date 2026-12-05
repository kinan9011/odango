// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/utils/bounded_matrix_request.dart';
import 'package:odango/utils/chat/text_direction.dart';
import 'package:odango/utils/lru_cache.dart';

/// Non-standard room state event that Element uses: `{"disable": bool}`.
const linkPreviewsEventType = 'org.matrix.room.preview_urls';

const _maxPreviewBytes = 64 * 1024;
const _previewTimeout = Duration(seconds: 10);
const _maxTitleLength = 200;
const _maxDescriptionLength = 400;

final _urlPattern = RegExp(r'https?://[^\s<>]+', caseSensitive: false);

/// The first web address in the plain text of a message that may get a
/// preview. Only the plain text counts, never the links of the formatted
/// body, which can show one address and open another.
Uri? firstPreviewUrl(String text) {
  for (final match in _urlPattern.allMatches(text)) {
    final uri = Uri.tryParse(_trimUrl(match[0]!));
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) continue;
    if (uri.host == 'matrix.to') continue;
    return uri;
  }
  return null;
}

String _trimUrl(String url) {
  var end = url.length;
  while (end > 0) {
    final last = url[end - 1];
    final prefix = url.substring(0, end);
    final opener = switch (last) {
      ')' => '(',
      ']' => '[',
      '}' => '{',
      _ => null,
    };
    final unbalanced =
        opener != null &&
        last.allMatches(prefix).length > opener.allMatches(prefix).length;
    if (!unbalanced && !'.,;:!?\'"*_'.contains(last)) break;
    end--;
  }
  return url.substring(0, end);
}

/// Whether the room allows previews: a chat that is not encrypted unless it
/// says otherwise, an encrypted one only when it says so, because the
/// homeserver would see every address.
bool roomAllowsLinkPreviews(Room room) {
  final disable = room.getState(linkPreviewsEventType)?.content['disable'];
  if (room.encrypted) return disable == false;
  return disable != true;
}

bool linkPreviewsShown(Room room) =>
    AppSettings.showLinkPreviews.value && roomAllowsLinkPreviews(room);

/// What a homeserver found at an address. Every field comes from the page
/// of a stranger, so it is text only and short.
class LinkPreview {
  const LinkPreview({this.title, this.description, this.siteName, this.image});

  final String? title;
  final String? description;
  final String? siteName;
  final Uri? image;

  static LinkPreview? fromJson(Map<String, Object?> json) {
    final title = _text(json['og:title'], _maxTitleLength);
    final description = _text(json['og:description'], _maxDescriptionLength);
    if (title == null && description == null) return null;
    final image = json['og:image'];
    final imageUri = image is String ? Uri.tryParse(image) : null;
    return LinkPreview(
      title: title,
      description: description,
      siteName: _text(json['og:site_name'], _maxTitleLength),
      image: imageUri != null && imageUri.scheme == 'mxc' ? imageUri : null,
    );
  }
}

String? _text(Object? value, int max) {
  if (value is! String) return null;
  final text = stripBidiOverrides(value).trim();
  if (text.isEmpty) return null;
  return text.length > max ? text.substring(0, max) : text;
}

final _previews = LruCache<(String, String), Future<LinkPreview?>>(200);

/// The preview of [url], asked once per session: a failure is remembered as
/// "no preview", so a bad address is never asked again.
Future<LinkPreview?> fetchLinkPreview(Client client, Uri url) =>
    _previews.putIfAbsent((client.clientName, url.toString()), () async {
      try {
        final json = await boundedMatrixJson(
          client,
          'GET',
          '_matrix/client/v1/media/preview_url',
          maxBytes: _maxPreviewBytes,
          query: {'url': url.toString()},
        ).timeout(_previewTimeout);
        return LinkPreview.fromJson(json);
      } catch (e) {
        Logs().v('No link preview', e);
        return null;
      }
    });
