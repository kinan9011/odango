// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/utils/account_config.dart';
import 'package:odango/utils/appearance/chat_appearance.dart';
import 'package:odango/utils/appearance/chat_appearance_scope.dart';
import 'package:odango/utils/appearance/wallpaper_store.dart';
import 'package:odango/widgets/mxc_image.dart';

/// Bundled artwork by default, with gradient and dot-grid presets. A picture
/// the user picked (local file, or the legacy account data one) is drawn over
/// the gradient without the dots.
class ChatWallpaper extends StatefulWidget {
  @visibleForTesting
  static const dotsKey = ValueKey('chat_wallpaper_dots');
  @visibleForTesting
  static const localImageKey = ValueKey('chat_wallpaper_local_image');
  @visibleForTesting
  static const bundledImageKey = ValueKey('chat_wallpaper_bundled_image');

  final ApplicationAccountConfig config;
  final Client? client;
  final ResolvedAppearance? appearance;
  final LocalWallpaperStore? store;

  const ChatWallpaper({
    required this.config,
    this.client,
    this.appearance,
    this.store,
    super.key,
  });

  @override
  State<ChatWallpaper> createState() => _ChatWallpaperState();
}

class _ChatWallpaperState extends State<ChatWallpaper> {
  Uint8List? _local;
  int _loads = 0;

  LocalWallpaperStore get _store => widget.store ?? LocalWallpaperStore();

  @override
  void initState() {
    super.initState();
    AppSettings.chatWallpaperLocal.listenable.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    AppSettings.chatWallpaperLocal.listenable.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final load = ++_loads;
    if (!AppSettings.chatWallpaperLocal.value) {
      if (_local != null && mounted) setState(() => _local = null);
      return;
    }
    Uint8List? bytes;
    try {
      bytes = await (await _store.current())?.readAsBytes();
    } catch (_) {
      bytes = null;
    }
    if (!mounted || load != _loads) return;
    setState(() => _local = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final config = widget.config;
    final size = MediaQuery.sizeOf(context);
    final appearance =
        widget.appearance ?? ChatAppearanceScope.maybeOf(context);
    final presetWins = appearance?.hasRoomPreset ?? false;
    final url = presetWins ? null : config.wallpaperUrl;
    final local = presetWins ? null : _local;
    final preset = wallpaperPresetById(appearance?.preset);
    final colors = preset.colors;
    final asset = preset.assetForBrightness(
      dark: Theme.of(context).brightness == Brightness.dark,
    );
    final blur = config.wallpaperBlur ?? 0.0;
    final opacity = config.wallpaperOpacity ?? 0.5;
    final blurred = blur > 0;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors == null
                ? tokens.wallG
                : LinearGradient(
                    begin: const Alignment(-0.34, -0.94),
                    end: const Alignment(0.34, 0.94),
                    colors: colors,
                  ),
          ),
        ),
        if (local != null)
          _BlurredWallpaper(
            opacity: opacity,
            blur: blur,
            child: Image.memory(
              local,
              key: ChatWallpaper.localImageKey,
              fit: BoxFit.cover,
              cacheWidth: math
                  .min(
                    size.width * MediaQuery.devicePixelRatioOf(context),
                    2048,
                  )
                  .round(),
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          )
        else if (url == null && asset != null)
          Image.asset(
            asset,
            key: ChatWallpaper.bundledImageKey,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          )
        else if (url == null)
          RepaintBoundary(
            key: ChatWallpaper.dotsKey,
            child: CustomPaint(painter: WallpaperDots(tokens.dot2)),
          )
        else
          _BlurredWallpaper(
            opacity: opacity,
            blur: blur,
            child: MxcImage(
              client: widget.client,
              cacheKey: '$url-$blurred',
              uri: url,
              fit: BoxFit.cover,
              height: size.height,
              width: size.width,
              isThumbnail: blurred,
              placeholder: (_) => Container(),
            ),
          ),
      ],
    );
  }
}

/// One filter layer inside its own repaint layer: the opacity is a colour
/// filter applied to the blurred picture, not an extra Opacity layer.
class _BlurredWallpaper extends StatelessWidget {
  final double opacity;
  final double blur;
  final Widget child;

  const _BlurredWallpaper({
    required this.opacity,
    required this.blur,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.compose(
          outer: ui.ColorFilter.mode(
            Color.fromRGBO(0, 0, 0, opacity),
            BlendMode.dstIn,
          ),
          inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        ),
        child: child,
      ),
    );
  }
}

class WallpaperDots extends CustomPainter {
  final Color color;

  const WallpaperDots(this.color);

  @visibleForTesting
  static List<Offset> dotCenters(Size size) {
    if (!size.width.isFinite || !size.height.isFinite) return [];
    const grid = AppChat.wallpaperGrid;
    final columns = (size.width / grid).floor();
    if (columns <= 0) return [];
    final rows = math.min(
      (size.height / grid).floor(),
      AppChat.maxWallpaperDots ~/ columns + 1,
    );
    final dots = <Offset>[];
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        if (dots.length >= AppChat.maxWallpaperDots) return dots;
        dots.add(Offset(grid / 2 + column * grid, grid / 2 + row * grid));
      }
    }
    return dots;
  }

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPoints(
    ui.PointMode.points,
    dotCenters(size),
    Paint()
      ..color = color
      ..strokeWidth = AppChat.wallpaperDotRadius * 2
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(WallpaperDots oldDelegate) => oldDelegate.color != color;
}
