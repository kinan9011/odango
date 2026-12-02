# Telegram wallpapers

The 18 WebP files in `assets/wallpapers/telegram/` are static exports of the nine
bundled four-color palettes in Telegram's wallpaper picker, paired by their
original light/dark ordering, with its default doodle artwork. Odango uses
`1_light.webp` or `1_dark.webp` as its default wallpaper to match the app theme;
the nine optional presets adapt the same way. No Telegram service is used.

Source: <https://github.com/forkgram/TelegramAndroid>, commit
`26dbf897e92ed64b5b6033df6484e05e427fa4d7`.

Original Telegram contributors' files:

- `TMessagesProj/src/main/res/raw/default_pattern.svg` (copied here verbatim)
- `TMessagesProj/src/main/java/org/telegram/ui/WallpapersListActivity.java`
  (`defaultColorsLight` and `defaultColorsDark`, first nine entries)
- `TMessagesProj/jni/image.cpp` (`generateGradient`, resting phase 0)
- `TMessagesProj/src/main/java/org/telegram/ui/Components/MotionBackgroundDrawable.java`
  (soft-light pattern blending)
- `TMessagesProj/src/main/java/org/telegram/ui/ActionBar/Theme.java`
  (`createDefaultWallpaper`, pattern intensity 34%)

These derivative assets and the export calculation retain Telegram's GPL
license; the upstream license is included as `LICENSE`. Telegram is a trademark
of its respective owner. Odango is independent of Telegram.
The app also bundles `LICENSE.txt` and `NOTICE.txt` beside the exported images
and registers them in Flutter's license registry.

Regenerate from that source checkout with Python 3, numpy, Pillow and ImageMagick:

```sh
python3 scripts/export_telegram_wallpapers.py /path/to/TelegramAndroid
```

The export uses Telegram's 60x80 gradient raster, bilinearly scales it, and
composites the original SVG at 720x1480. WebP quality is 90. The wallpapers
cover the viewport. Telegram's animation, parallax,
server-downloaded photos, and additional online patterns are not included.
