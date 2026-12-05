// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:odango/utils/hinge_split.dart';

DisplayFeature feature(
  Rect bounds, {
  DisplayFeatureType type = DisplayFeatureType.hinge,
}) => DisplayFeature(
  bounds: bounds,
  type: type,
  state: type == DisplayFeatureType.cutout
      ? DisplayFeatureState.unknown
      : DisplayFeatureState.postureFlat,
);

({double start, double end})? split(
  List<DisplayFeature> features, {
  TextDirection direction = TextDirection.ltr,
  double width = 860,
}) => hingeSplit(width: width, direction: direction, features: features);

void main() {
  const vertical = Rect.fromLTRB(420, 0, 440, 800);

  test('a vertical hinge gives its physical x-range in LTR', () {
    expect(split([feature(vertical)]), (start: 420.0, end: 440.0));
  });

  test('RTL mirrors the range from the start edge', () {
    expect(split([feature(vertical)], direction: TextDirection.rtl), (
      start: 420.0,
      end: 440.0,
    ));
    expect(
      split([
        feature(const Rect.fromLTRB(300, 0, 320, 800)),
      ], direction: TextDirection.rtl),
      (start: 540.0, end: 560.0),
    );
  });

  test('a fold of zero width counts', () {
    expect(
      split([
        feature(
          const Rect.fromLTRB(430, 0, 430, 800),
          type: DisplayFeatureType.fold,
        ),
      ]),
      (start: 430.0, end: 430.0),
    );
  });

  test('a horizontal hinge (table-top) is ignored', () {
    expect(split([feature(const Rect.fromLTRB(0, 390, 860, 410))]), isNull);
  });

  test('a cutout is ignored', () {
    expect(split([feature(vertical, type: DisplayFeatureType.cutout)]), isNull);
  });

  test('no features gives null', () {
    expect(split([]), isNull);
  });

  test('a hinge at either screen edge is ignored', () {
    expect(split([feature(const Rect.fromLTRB(0, 0, 20, 800))]), isNull);
    expect(split([feature(const Rect.fromLTRB(840, 0, 860, 800))]), isNull);
  });

  test('a hinge outside the window is ignored', () {
    expect(split([feature(const Rect.fromLTRB(900, 0, 920, 800))]), isNull);
    expect(split([feature(const Rect.fromLTRB(-40, 0, -20, 800))]), isNull);
  });

  group('minimum pane width', () {
    test('a left pane of exactly the minimum is kept, one less is not', () {
      expect(split([feature(const Rect.fromLTRB(280, 0, 300, 800))]), (
        start: 280.0,
        end: 300.0,
      ));
      expect(split([feature(const Rect.fromLTRB(279, 0, 299, 800))]), isNull);
    });

    test('a right pane of exactly the minimum is kept, one less is not', () {
      expect(split([feature(const Rect.fromLTRB(560, 0, 580, 800))]), (
        start: 560.0,
        end: 580.0,
      ));
      expect(split([feature(const Rect.fromLTRB(561, 0, 581, 800))]), isNull);
    });

    test('the rule is the same in RTL', () {
      expect(
        split([
          feature(const Rect.fromLTRB(279, 0, 299, 800)),
        ], direction: TextDirection.rtl),
        isNull,
      );
      expect(
        split([
          feature(const Rect.fromLTRB(561, 0, 581, 800)),
        ], direction: TextDirection.rtl),
        isNull,
      );
    });
  });

  test('the first qualifying feature wins', () {
    expect(
      split([
        feature(vertical, type: DisplayFeatureType.cutout),
        feature(const Rect.fromLTRB(0, 390, 860, 410)),
        feature(const Rect.fromLTRB(400, 0, 410, 800)),
        feature(const Rect.fromLTRB(450, 0, 460, 800)),
      ]),
      (start: 400.0, end: 410.0),
    );
  });
}
