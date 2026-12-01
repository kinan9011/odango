// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:odango/utils/glass_policy.dart';
import 'package:sqflite_common/utils/utils.dart' as sqflite_utils;

/// Whatever machine runs the tests, the glass looks the same: the device is
/// not low end unless a test says so.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  DeviceClass.lowEnd = false;
  // Workaround: sqflite arms a 10 s lock-warning timer on real-async DB calls.
  // Inside a fake-async test it is still pending when the test ends and fails
  // the timer invariant.
  // ignore: deprecated_member_use
  sqflite_utils.lockWarningDuration = null;
  await testMain();
}
