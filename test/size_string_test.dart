// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:odango/utils/size_string.dart';

void main() {
  test('sizes are written in the unit that fits', () {
    expect(999.sizeString, '999 Bytes');
    expect(1500.sizeString, '1.5 KB');
    expect(50000000.sizeString, '50.0 MB');
    expect(999000000.sizeString, '999.0 MB');
  });

  test('a size of 1 GB and above is divided, not multiplied', () {
    expect(1000000000.sizeString, '1.0 GB');
    expect(2500000000.sizeString, '2.5 GB');
  });
}
