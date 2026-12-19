// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/widgets/adaptive_dialogs/user_dialog.dart';

import 'utils/chat_page_harness.dart';
import 'utils/recording_api.dart';

const _peer = '@rtlpeer:example.com';

/// The Arabic delegate loads asynchronously and only the first test of a file
/// gets it reliably, so the RTL check has a file of its own.
void main() {
  final api = RecordingApi();
  final harness = ChatPageHarness(httpClient: api);

  setUpAll(harness.setUpAll);
  setUp(() async {
    harness.setUp();
    await AppSettings.store.clear();
    api.clear();
    api.getOverrides['/client/versions'] = {
      'versions': ['v1.1'],
      'unstable_features': {'uk.tcpip.msc4133': true},
    };
    api.getResponder = (url) => Uri.decodeFull(url.path).endsWith(_peer)
        ? {
            'm.tz': 'Europe/Berlin',
            'io.fsky.nyx.pronouns': [
              {'summary': 'هي/ها', 'language': 'ar'},
            ],
          }
        : null;
  });
  tearDown(() async {
    api.getResponder = null;
    await harness.tearDown();
  });

  testWidgets('the profile fields of another user mirror in RTL', (
    tester,
  ) async {
    await harness.open(tester, path: '/settings', locale: const Locale('ar'));
    final context = tester.element(find.byType(Scaffold).first);
    unawaited(
      UserDialog.show(
        context: context,
        profile: Profile(userId: UserId(_peer), displayName: 'Alice'),
      ),
    );
    await harness.settle(tester, rounds: 8);
    final screen = tester.view.physicalSize.width;
    final pronouns = tester.getRect(find.textContaining('هي/ها'));
    final zone = tester.getRect(find.textContaining('Europe/Berlin'));
    expect(pronouns.center.dx, greaterThan(screen / 2));
    expect(zone.center.dx, greaterThan(screen / 2));
    await harness.finish(tester);
  });
}
