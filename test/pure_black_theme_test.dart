// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/config/themes.dart';
import 'package:odango/widgets/theme_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

const black = Color(0xFF000000);

Future<ThemeData> build(WidgetTester tester, Brightness brightness) async {
  late ThemeData theme;
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(400, 800)),
      child: Builder(
        builder: (context) {
          theme = FluffyThemes.buildTheme(context, brightness);
          return const SizedBox();
        },
      ),
    ),
  );
  return theme;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init(loadWebConfigFile: false);
    await AppSettings.store.clear();
  });

  group('pure black dark theme', () {
    testWidgets(
      'dark with the setting on: backgrounds and surfaces are black',
      (tester) async {
        await AppSettings.pureBlackDark.setItem(true);
        final theme = await build(tester, Brightness.dark);
        final tokens = theme.extension<AppTokens>()!;
        final normal = AppTokens.dark();
        expect(tokens.bg, black);
        expect(tokens.surf, black);
        expect(theme.scaffoldBackgroundColor, black);
        expect(theme.colorScheme.surface, black);
        expect(theme.colorScheme.surfaceContainerLowest, black);
        expect(theme.colorScheme.surfaceContainerLow, black);
        expect(theme.colorScheme.surfaceContainerHigh, black);
        expect(theme.dialogTheme.backgroundColor, black);
        expect(theme.bottomSheetTheme.backgroundColor, black);
        expect(tokens.fg, normal.fg);
        expect(tokens.acc, normal.acc);
        expect(tokens.surf2, normal.surf2);
        expect(theme.colorScheme.onSurface, normal.fg);
      },
    );

    testWidgets('dark with the setting off is unchanged', (tester) async {
      final theme = await build(tester, Brightness.dark);
      expect(theme.extension<AppTokens>(), AppTokens.dark());
      expect(theme.scaffoldBackgroundColor, AppTokens.dark().bg);
    });

    testWidgets('light ignores the setting', (tester) async {
      final off = await build(tester, Brightness.light);
      await AppSettings.pureBlackDark.setItem(true);
      final on = await build(tester, Brightness.light);
      expect(on.extension<AppTokens>(), off.extension<AppTokens>());
      expect(on.scaffoldBackgroundColor, off.scaffoldBackgroundColor);
      expect(on.colorScheme.surface, off.colorScheme.surface);
    });

    for (final (enabled, matcher) in [(true, black), (false, isNot(black))]) {
      testWidgets('a Scaffold under dark is ${enabled ? '' : 'not '}black', (
        tester,
      ) async {
        await AppSettings.pureBlackDark.setItem(enabled);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: Builder(
              builder: (context) => MaterialApp(
                themeMode: ThemeMode.dark,
                darkTheme: FluffyThemes.buildTheme(context, Brightness.dark),
                home: const Scaffold(body: SizedBox.expand()),
              ),
            ),
          ),
        );
        final material = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(Scaffold),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(material.color, matcher);
      });
    }
  });

  group('migration: old stored values keep the old result', () {
    Future<(ThemeMode, ThemeData)> pumpWithStored(
      WidgetTester tester,
      Map<String, Object> stored,
    ) async {
      for (final MapEntry(:key, :value) in stored.entries) {
        await switch (value) {
          final int number => AppSettings.store.setInt(key, number),
          _ => AppSettings.store.setString(key, value as String),
        };
      }
      await AppSettings.migrateLegacyAccent(AppSettings.store);
      ThemeMode? mode;
      late ThemeData dark;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: ThemeBuilder(
            builder: (context, themeMode) {
              mode = themeMode;
              dark = FluffyThemes.buildTheme(context, Brightness.dark);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
      return (mode!, dark);
    }

    testWidgets('dark mode and hue 330 stored by an older version', (
      tester,
    ) async {
      final (mode, dark) = await pumpWithStored(tester, {
        'theme_mode': 'dark',
        AppSettings.accentHue.key: 330,
      });
      expect(mode, ThemeMode.dark);
      expect(AppSettings.pureBlackDark.value, isFalse);
      expect(AppSettings.followSystemAccent.value, isFalse);
      expect(FluffyThemes.accentHue(), 330);
      expect(dark.extension<AppTokens>(), AppTokens.dark(hue: 330));
    });

    testWidgets('light mode and the legacy primary colour', (tester) async {
      final (mode, dark) = await pumpWithStored(tester, {
        'theme_mode': 'light',
        AppSettings.legacyPrimaryColorKey: 0xFF4CAF50,
      });
      expect(mode, ThemeMode.light);
      expect(FluffyThemes.accentHue(), isNot(268));
      expect(
        dark.extension<AppTokens>(),
        AppTokens.dark(hue: FluffyThemes.accentHue()),
      );
    });

    testWidgets('nothing stored: system mode, hue 268, grey dark surfaces', (
      tester,
    ) async {
      final (mode, dark) = await pumpWithStored(tester, {});
      expect(mode, ThemeMode.system);
      expect(dark.extension<AppTokens>(), AppTokens.dark());
    });
  });
}
