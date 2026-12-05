// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/config/themes.dart';
import 'package:odango/utils/oklch.dart';
import 'package:odango/widgets/theme_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

const green = Color(0xFF2E7D32);
const orange = Color(0xFFEF6C00);

void main() {
  final greenHue = accentHueOf(green)!;
  final orangeHue = accentHueOf(orange)!;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init(loadWebConfigFile: false);
    await AppSettings.store.clear();
  });

  tearDown(() => FluffyThemes.systemAccent = null);

  group('accentHue with follow system colour', () {
    test('follow on and a system colour: the system hue wins', () async {
      await AppSettings.accentHue.setItem(155);
      await AppSettings.followSystemAccent.setItem(true);
      FluffyThemes.systemAccent = green;
      expect(FluffyThemes.accentHue(), greenHue);
    });

    test('follow on without a system colour: the old result', () async {
      await AppSettings.followSystemAccent.setItem(true);
      expect(FluffyThemes.accentHue(), 268);
      await AppSettings.accentHue.setItem(155);
      expect(FluffyThemes.accentHue(), 155);
    });

    test('follow on and a grey system colour: the old result', () async {
      await AppSettings.followSystemAccent.setItem(true);
      FluffyThemes.systemAccent = const Color(0xFF9E9E9E);
      expect(FluffyThemes.accentHue(), 268);
    });

    test('follow off: the stored hue, whatever the system says', () async {
      await AppSettings.accentHue.setItem(155);
      FluffyThemes.systemAccent = green;
      expect(FluffyThemes.accentHue(), 155);
    });
  });

  group('ThemeController with a fake palette', () {
    Color? system;

    setUp(() => system = green);

    Future<void> pumpApp(WidgetTester tester, List<ThemeData> builds) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DynamicColorPlugin.channel,
        (call) async => call.method == DynamicColorPlugin.accentColorMethodName
            ? system?.toARGB32()
            : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          DynamicColorPlugin.channel,
          null,
        ),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: ThemeBuilder(
            builder: (context, _) {
              builds.add(FluffyThemes.buildTheme(context, Brightness.dark));
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('the accent follows the palette and later changes', (
      tester,
    ) async {
      await AppSettings.followSystemAccent.setItem(true);
      final builds = <ThemeData>[];
      await pumpApp(tester, builds);
      expect(builds.last.extension<AppTokens>(), AppTokens.dark(hue: greenHue));

      system = orange;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(
        builds.last.extension<AppTokens>(),
        AppTokens.dark(hue: orangeHue),
      );
      expect(
        AppSettings.accentHue.value,
        268,
        reason: 'nothing resolved is stored',
      );
    });

    testWidgets('follow off keeps the stored hue', (tester) async {
      await AppSettings.accentHue.setItem(155);
      final builds = <ThemeData>[];
      await pumpApp(tester, builds);
      expect(builds.last.extension<AppTokens>(), AppTokens.dark(hue: 155));
    });

    testWidgets('turning follow on re-themes without a restart', (
      tester,
    ) async {
      final builds = <ThemeData>[];
      await pumpApp(tester, builds);
      expect(builds.last.extension<AppTokens>(), AppTokens.dark());
      await AppSettings.followSystemAccent.setItem(true);
      await tester.pump();
      expect(builds.last.extension<AppTokens>(), AppTokens.dark(hue: greenHue));
    });

    testWidgets('no palette on the platform: the old hue applies', (
      tester,
    ) async {
      system = null;
      await AppSettings.followSystemAccent.setItem(true);
      await AppSettings.accentHue.setItem(155);
      final builds = <ThemeData>[];
      await pumpApp(tester, builds);
      expect(FluffyThemes.systemAccent, isNull);
      expect(builds.last.extension<AppTokens>(), AppTokens.dark(hue: 155));
    });

    testWidgets('a platform error leaves the old hue', (tester) async {
      await AppSettings.followSystemAccent.setItem(true);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DynamicColorPlugin.channel,
        (call) async => throw PlatformException(code: 'boom'),
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          DynamicColorPlugin.channel,
          null,
        ),
      );
      await tester.pumpWidget(
        ThemeBuilder(builder: (context, _) => const SizedBox()),
      );
      await tester.pump();
      expect(FluffyThemes.accentHue(), 268);
    });

    testWidgets('after dispose, settings and lifecycle changes do nothing', (
      tester,
    ) async {
      await pumpApp(tester, <ThemeData>[]);
      await tester.pumpWidget(const SizedBox());
      await AppSettings.followSystemAccent.setItem(true);
      await AppSettings.pureBlackDark.setItem(true);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: ThemeBuilder(builder: (context, _) => const SizedBox()),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
