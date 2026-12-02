// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

Map<String, dynamic> filamentGalleryContent() => {
  'msgtype': 'dm.filament.gallery',
  'body': '',
  'itemtypes': [
    for (final (index, name) in ['visa-letter.pdf', 'itinerary.pdf'].indexed)
      {
        'itemtype': 'm.file',
        'body': name,
        'info': {'mimetype': 'application/pdf', 'size': 180036 + index},
        'file': {
          'url': 'mxc://example.org/pdf$index',
          'v': 'v2',
          'key': {
            'alg': 'A256CTR',
            'ext': true,
            'k': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
            'key_ops': ['decrypt', 'encrypt'],
            'kty': 'oct',
          },
          'iv': 'AAAAAAAAAAAAAAAAAAAAAA',
          'hashes': {'sha256': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'},
        },
      },
  ],
  'm.mentions': <String, dynamic>{},
};
