// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/pages/chat/chat_wallpaper.dart';
import 'package:odango/utils/account_config.dart';
import 'package:odango/utils/appearance/chat_appearance.dart';
import 'package:odango/utils/appearance/wallpaper_store.dart';
import 'package:odango/widgets/mxc_image.dart';

import 'utils/golden.dart';
import 'utils/test_client.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  late Client client;
  setUpAll(() async => client = await prepareTestClient());

  group('dot grid', () {
    test('20 by 40 dots on 360 x 720, centred in 18 px cells', () {
      final dots = WallpaperDots.dotCenters(const Size(360, 720));
      expect(dots.length, 800);
      expect(dots.first, const Offset(9, 9));
      expect(dots[20], const Offset(9, 27));
      expect(dots[1], const Offset(27, 9));
    });

    test('the number of dots is capped', () {
      final dots = WallpaperDots.dotCenters(const Size(5400, 5400));
      expect(dots.length, lessThanOrEqualTo(AppChat.maxWallpaperDots));
    });

    test('a huge height with no columns returns at once (SEC I1)', () {
      final watch = Stopwatch()..start();
      expect(WallpaperDots.dotCenters(const Size(5, 1e10)), isEmpty);
      expect(watch.elapsedMilliseconds, lessThan(200));
    });

    test('a huge height with one column is bounded by the cap (SEC I1)', () {
      final watch = Stopwatch()..start();
      final dots = WallpaperDots.dotCenters(const Size(18, 1e12));
      expect(dots.length, AppChat.maxWallpaperDots);
      expect(watch.elapsedMilliseconds, lessThan(1000));
    });

    test('empty or non-finite sizes give no dots', () {
      expect(WallpaperDots.dotCenters(Size.zero), isEmpty);
      expect(
        WallpaperDots.dotCenters(const Size(double.infinity, 10)),
        isEmpty,
      );
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('default wallpaper uses the supplied image in $brightness', (
      tester,
    ) async {
      await pumpGoldenWidget(
        tester,
        const ChatWallpaper(config: ApplicationAccountConfig()),
        brightness: brightness,
      );
      final image = tester.widget<Image>(
        find.byKey(ChatWallpaper.bundledImageKey),
      );
      expect(
        (image.image as AssetImage).assetName,
        brightness == Brightness.dark
            ? 'assets/wallpapers/telegram/1_dark.webp'
            : 'assets/wallpapers/telegram/1_light.webp',
      );
      expect(find.byKey(ChatWallpaper.dotsKey), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a custom wallpaper replaces the dots', (tester) async {
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        client: client,
        config: ApplicationAccountConfig(
          wallpaperUrl: Uri.parse('mxc://example.org/abc'),
          wallpaperOpacity: 0.5,
        ),
      ),
    );
    expect(find.byKey(ChatWallpaper.dotsKey), findsNothing);
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  void expectOneBoundedFilterLayer(WidgetTester tester) {
    final boundary = tester.widget<RepaintBoundary>(
      find
          .ancestor(
            of: find.byType(ImageFiltered),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    expect(boundary.child, isA<ImageFiltered>());
    expect(
      find.descendant(
        of: find.byType(ChatWallpaper),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
  }

  ImageFilter filterOf(WidgetTester tester) =>
      tester.widget<ImageFiltered>(find.byType(ImageFiltered)).imageFilter;

  ImageFilter expectedFilter(double opacity, double blur) =>
      ImageFilter.compose(
        outer: ColorFilter.mode(
          Color.fromRGBO(0, 0, 0, opacity),
          BlendMode.dstIn,
        ),
        inner: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      );

  Future<void> pumpAccountWallpaper(
    WidgetTester tester, {
    double? blur,
    double? opacity,
  }) => pumpGoldenWidget(
    tester,
    ChatWallpaper(
      client: client,
      config: ApplicationAccountConfig(
        wallpaperUrl: Uri.parse('mxc://example.org/abc'),
        wallpaperBlur: blur,
        wallpaperOpacity: opacity,
      ),
    ),
  );

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  testWidgets('the blurred picture has one repaint layer and no Opacity', (
    tester,
  ) async {
    await pumpAccountWallpaper(tester, blur: 8, opacity: 0.3);
    expectOneBoundedFilterLayer(tester);
    expect(filterOf(tester), expectedFilter(0.3, 8));
    await unmount(tester);
  });

  testWidgets('the defaults keep opacity 0.5 and no blur', (tester) async {
    await pumpAccountWallpaper(tester);
    expectOneBoundedFilterLayer(tester);
    expect(filterOf(tester), expectedFilter(0.5, 0));
    await unmount(tester);
  });

  testWidgets('a blurred account picture is asked for as a thumbnail', (
    tester,
  ) async {
    await pumpAccountWallpaper(tester, blur: 8);
    expect(tester.widget<MxcImage>(find.byType(MxcImage)).isThumbnail, isTrue);
    await unmount(tester);
  });

  testWidgets('a sharp account picture stays the full image', (tester) async {
    await pumpAccountWallpaper(tester, blur: 0);
    expect(tester.widget<MxcImage>(find.byType(MxcImage)).isThumbnail, isFalse);
    await unmount(tester);
  });

  testWidgets('a local picture has one repaint layer and no Opacity', (
    tester,
  ) async {
    final base = Directory.systemTemp.createTempSync('wallpaper');
    addTearDown(() => base.deleteSync(recursive: true));
    final store = LocalWallpaperStore(baseDir: () async => base);
    await tester.runAsync(() => store.save(_pixel));
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        config: const ApplicationAccountConfig(
          wallpaperBlur: 4,
          wallpaperOpacity: 0.7,
        ),
        store: store,
      ),
    );
    await tester.runAsync(() => AppSettings.chatWallpaperLocal.setItem(true));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.byKey(ChatWallpaper.localImageKey), findsOneWidget);
    expectOneBoundedFilterLayer(tester);
    expect(filterOf(tester), expectedFilter(0.7, 4));
    await unmount(tester);
  });

  testWidgets('a preset chosen for this chat beats a picture for all chats', (
    tester,
  ) async {
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        client: client,
        config: ApplicationAccountConfig(
          wallpaperUrl: Uri.parse('mxc://example.org/abc'),
        ),
        appearance: const ResolvedAppearance(
          preset: 'sunset',
          accentHue: 220,
          corners: BubbleCorners.standard,
          hasRoomOverride: true,
          hasRoomPreset: true,
        ),
      ),
    );
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.byKey(ChatWallpaper.dotsKey), findsOneWidget);
  });

  testWidgets('without a preset of this chat the picture stays', (
    tester,
  ) async {
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        client: client,
        config: ApplicationAccountConfig(
          wallpaperUrl: Uri.parse('mxc://example.org/abc'),
        ),
        appearance: const ResolvedAppearance(
          preset: 'default',
          accentHue: 220,
          corners: BubbleCorners.standard,
          hasRoomOverride: true,
          hasRoomPreset: false,
        ),
      ),
    );
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('Telegram wallpaper replaces dots and honors room precedence', (
    tester,
  ) async {
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        config: ApplicationAccountConfig(
          wallpaperUrl: Uri.parse('mxc://example.org/abc'),
        ),
        appearance: const ResolvedAppearance(
          preset: 'telegram_1',
          accentHue: 220,
          corners: BubbleCorners.standard,
          hasRoomOverride: true,
          hasRoomPreset: true,
        ),
      ),
    );
    expect(find.byKey(ChatWallpaper.bundledImageKey), findsOneWidget);
    expect(find.byKey(ChatWallpaper.dotsKey), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('a global photo still beats a global Telegram preset', (
    tester,
  ) async {
    await pumpGoldenWidget(
      tester,
      ChatWallpaper(
        client: client,
        config: ApplicationAccountConfig(
          wallpaperUrl: Uri.parse('mxc://example.org/abc'),
        ),
        appearance: const ResolvedAppearance(
          preset: 'telegram_1',
          accentHue: 220,
          corners: BubbleCorners.standard,
          hasRoomOverride: false,
          hasRoomPreset: false,
        ),
      ),
    );
    expect(find.byKey(ChatWallpaper.bundledImageKey), findsNothing);
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('Telegram wallpaper light, dark and RTL goldens', (tester) async {
    await expectGoldenVariants(
      tester,
      'telegram_wallpaper',
      const ChatWallpaper(
        config: ApplicationAccountConfig(),
        appearance: ResolvedAppearance(
          preset: 'telegram_1',
          accentHue: 220,
          corners: BubbleCorners.standard,
          hasRoomOverride: false,
          hasRoomPreset: false,
        ),
      ),
      size: const Size(360, 720),
    );
  });

  testWidgets('goldens in light and dark', (tester) async {
    for (final variant in goldenVariants.where((v) => !v.rtl)) {
      await pumpGoldenWidget(
        tester,
        const ChatWallpaper(config: ApplicationAccountConfig()),
        brightness: variant.brightness,
        size: const Size(180, 360),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/chat_wallpaper_${variant.suffix}.png'),
      );
    }
  });
}
