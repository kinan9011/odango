// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/config/themes.dart';

import 'utils/chat_page_harness.dart';

/// The Arabic delegate loads asynchronously and only the first test of a file
/// gets it reliably (m10), so the RTL check has a file of its own.
void main() {
  final harness = ChatPageHarness();

  setUpAll(harness.setUpAll);
  setUp(() async {
    harness.setUp();
    await AppSettings.store.clear();
  });
  tearDown(() async {
    FluffyThemes.systemAccent = null;
    await harness.tearDown();
  });

  testWidgets('the new appearance rows mirror in RTL', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      DynamicColorPlugin.channel,
      (call) async => call.method == DynamicColorPlugin.accentColorMethodName
          ? const Color(0xFF2E7D32).toARGB32()
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DynamicColorPlugin.channel,
        null,
      ),
    );
    await harness.open(
      tester,
      path: '/settings/appearance',
      height: 2000,
      locale: const Locale('ar'),
    );
    final screen = tester.view.physicalSize.width;
    for (final (icon, title) in [
      (Icons.contrast_rounded, 'Pure black'),
      (Icons.palette_rounded, 'Follow system color'),
    ]) {
      final iconRect = tester.getRect(find.byIcon(icon));
      final titleRect = tester.getRect(find.text(title));
      expect(iconRect.center.dx, greaterThan(screen / 2), reason: title);
      expect(iconRect.center.dx, greaterThan(titleRect.center.dx));
    }
    await harness.finish(tester);
  });
}
