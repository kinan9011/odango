// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/utils/matrix_sdk_extensions/user_id_extension.dart';

void main() {
  group('UserId.localpartOrId', () {
    for (final (id, expected) in [
      ('@alice:server', 'alice'),
      ('@:server', '@:server'),
      ('@', '@'),
      ('', ''),
    ]) {
      test('"$id" gives "$expected"', () {
        expect(UserId(id).localpartOrId, expected);
      });
    }
  });
}
