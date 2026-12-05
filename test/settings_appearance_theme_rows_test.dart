// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/config/themes.dart';
import 'package:odango/pages/settings_appearance/settings_appearance.dart';
import 'package:odango/widgets/fluffy_chat_app.dart';

import 'utils/chat_page_harness.dart';

const path = '/settings/appearance';
const tallWindow = 2000.0;

void main() {
  final harness = ChatPageHarness();

  setUpAll(harness.setUpAll);
  setUp(() async {
    harness.setUp();
    await AppSettings.store.clear();
  });
  tearDown(() async {
    FluffyThemes.systemAccent = null;
    // The static router keeps its location, and going to the same path again
    // would not rebuild the page.
    FluffyChatApp.router.go('/settings');
    await harness.tearDown();
  });

  void mockPalette(WidgetTester tester, Color? accent) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      DynamicColorPlugin.channel,
      (call) async => call.method == DynamicColorPlugin.accentColorMethodName
          ? accent?.toARGB32()
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DynamicColorPlugin.channel,
        null,
      ),
    );
  }

  testWidgets('the pure black row toggles the stored setting', (tester) async {
    mockPalette(tester, null);
    await harness.open(
      tester,
      path: path,
      height: tallWindow,
      locale: const Locale('en'),
    );
    expect(AppSettings.pureBlackDark.value, isFalse);
    await tester.tap(find.text('Pure black'));
    await tester.pump();
    expect(AppSettings.pureBlackDark.value, isTrue);
    await tester.tap(find.text('Pure black'));
    await tester.pump();
    expect(AppSettings.pureBlackDark.value, isFalse);
    await harness.finish(tester);
  });

  testWidgets('without a system palette there is no follow row', (
    tester,
  ) async {
    mockPalette(tester, null);
    await harness.open(
      tester,
      path: path,
      height: tallWindow,
      locale: const Locale('en'),
    );
    expect(find.text('Follow system color'), findsNothing);
    await harness.finish(tester);
  });

  testWidgets('with a palette the follow row stores only the boolean', (
    tester,
  ) async {
    mockPalette(tester, const Color(0xFF2E7D32));
    await harness.open(
      tester,
      path: path,
      height: tallWindow,
      locale: const Locale('en'),
    );
    expect(find.text('Follow system color'), findsOneWidget);
    await tester.tap(find.text('Follow system color'));
    await tester.pump();
    expect(AppSettings.followSystemAccent.value, isTrue);
    expect(AppSettings.store.containsKey(AppSettings.accentHue.key), isFalse);
    await harness.finish(tester);
  });

  testWidgets('picking a fixed colour leaves follow mode', (tester) async {
    mockPalette(tester, const Color(0xFF2E7D32));
    await harness.open(
      tester,
      path: path,
      height: tallWindow,
      locale: const Locale('en'),
    );
    await AppSettings.followSystemAccent.setItem(true);
    final controller = tester.state<SettingsAppearanceController>(
      find.byType(SettingsAppearance),
    );
    await tester.runAsync(
      () => controller.setChatColor(const Color(0xFFEF6C00)),
    );
    expect(AppSettings.followSystemAccent.value, isFalse);
    expect(AppSettings.accentHue.value, isNot(268));
    await harness.finish(tester);
  });
}
