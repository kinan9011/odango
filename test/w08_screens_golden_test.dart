// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

import 'utils/golden.dart';
import 'utils/test_client.dart';
import 'utils/w08_golden_screens.dart';

void main() {
  late Room room;

  setUpAll(() async {
    room = Room(
      id: RoomId('!r:example.org'),
      client: await prepareTestClient(),
    );
  });

  testWidgets('goldens: share sheet, live bubble and map server sheet, '
      'light and dark', (tester) async {
    await expectW08Goldens(tester, room, goldenVariants.where((v) => !v.rtl));
  });
}
