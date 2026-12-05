// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui';

/// Narrowest pane a hinge may leave on either side before the split is
/// ignored and the regular layout is kept.
const double minHingePane = 280;

/// Where a vertical hinge or fold splits a [width] wide window, as the
/// distance of its two edges from the start edge for [direction]. Null when
/// no such feature exists: a cutout, a horizontal hinge, one touching the edge
/// or leaving a pane under [minHingePane].
({double start, double end})? hingeSplit({
  required double width,
  required TextDirection direction,
  required List<DisplayFeature> features,
}) {
  for (final feature in features) {
    final isHinge =
        feature.type == DisplayFeatureType.hinge ||
        feature.type == DisplayFeatureType.fold;
    final bounds = feature.bounds;
    if (!isHinge || bounds.height <= bounds.width) continue;
    final split = direction == TextDirection.ltr
        ? (start: bounds.left, end: bounds.right)
        : (start: width - bounds.right, end: width - bounds.left);
    if (split.start < minHingePane || width - split.end < minHingePane) {
      continue;
    }
    return split;
  }
  return null;
}
