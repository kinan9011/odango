#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Odango Contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""Export Telegram's bundled doodle wallpapers. Requires numpy, Pillow, magick.

Usage: python3 scripts/export_telegram_wallpapers.py /path/to/TelegramAndroid
The gradient calculation follows TMessagesProj/jni/image.cpp generateGradient.
"""

import io
from pathlib import Path
import re
import subprocess
import sys

import numpy as np
from PIL import Image


def gradient(colors):
    # Telegram renders at 60x80 and scales the bitmap to the chat viewport.
    y, x = np.mgrid[:80, :60].astype(np.float32)
    x, y = x / 60 - 0.5, y / 80 - 0.5
    theta = (0.35 * np.sqrt(x * x + y * y)) ** 2 * 6.4
    px = np.clip(0.5 + x * np.cos(theta) - y * np.sin(theta), 0, 1)
    py = np.clip(0.5 + x * np.sin(theta) + y * np.cos(theta), 0, 1)
    positions = [(0.80, 0.90), (0.35, 0.75), (0.20, 0.10), (0.65, 0.25)]
    weights = np.stack([
        np.maximum(0, 0.9 - np.sqrt((px - cx) ** 2 + (py - cy) ** 2)) ** 4
        for cx, cy in positions
    ], axis=-1)
    rgb = np.array([
        [(color >> shift) & 255 for shift in (16, 8, 0)] for color in colors
    ])
    pixels = (weights @ rgb) / weights.sum(axis=-1, keepdims=True)
    assert np.isfinite(pixels).all()
    return Image.fromarray(pixels.astype(np.uint8)).resize(
        (720, 1480), Image.Resampling.BILINEAR
    )


def export(source, output):
    main = source / 'TMessagesProj/src/main'
    java = (main / 'java/org/telegram/ui/WallpapersListActivity.java').read_text()
    svg = main / 'res/raw/default_pattern.svg'
    png = subprocess.check_output([
        'magick', '-background', 'none', str(svg), '-resize', '720x1480', 'png:-'
    ])
    pattern = Image.open(io.BytesIO(png)).convert('RGBA')
    assert pattern.size == (720, 1480)
    alpha = np.asarray(pattern, dtype=np.float32)[..., 3:4] / 255 * 0.34
    output.mkdir(parents=True, exist_ok=True)
    for theme in ('light', 'dark'):
        block = java.split('int[][] defaultColors' + theme.title() + ' =', 1)[1]
        block = block.split('};', 1)[0]
        palettes = [
            [int(c, 16) for c in re.findall(r'0x[0-9a-fA-F]+', row)]
            for row in re.findall(r'new int\[\]\{([^}]+)\}', block)
        ][:9]
        assert len(palettes) == 9 and all(len(p) == 4 for p in palettes)
        for number, colors in enumerate(palettes, 1):
            bg = np.asarray(gradient(colors), dtype=np.float32) / 255
            # Telegram's modern renderer uses black/white soft-light doodles.
            blend = bg * bg if theme == 'light' else np.where(
                bg <= 0.25, ((16 * bg - 12) * bg + 4) * bg, np.sqrt(bg)
            )
            pixels = np.clip((bg * (1 - alpha) + blend * alpha) * 255, 0, 255)
            image = Image.fromarray(pixels.astype(np.uint8))
            path = output / f'{number}_{theme}.webp'
            image.save(path, quality=90, method=6)
            with Image.open(path) as check:
                check.load()
                assert check.size == (720, 1480)
            print(path.name)


if __name__ == '__main__':
    export(
        Path(sys.argv[1]),
        Path(__file__).resolve().parents[1] / 'assets/wallpapers/telegram',
    )
