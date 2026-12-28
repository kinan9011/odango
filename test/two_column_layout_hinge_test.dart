// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/themes.dart';
import 'package:odango/widgets/layouts/two_column_layout.dart';

const railKey = Key('rail');
const mainKey = Key('main');
const sideKey = Key('side');

ui.DisplayFeature feature(
  Rect bounds, {
  ui.DisplayFeatureType type = ui.DisplayFeatureType.hinge,
}) => ui.DisplayFeature(
  bounds: bounds,
  type: type,
  state: type == ui.DisplayFeatureType.cutout
      ? ui.DisplayFeatureState.unknown
      : ui.DisplayFeatureState.postureFlat,
);

Future<void> pumpLayout(
  WidgetTester tester, {
  List<ui.DisplayFeature> features = const [],
  TextDirection direction = TextDirection.ltr,
  bool withRail = true,
}) async {
  tester.view.physicalSize = const Size(860, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQueryData(
            size: const Size(860, 800),
            displayFeatures: features,
          ),
          child: TwoColumnLayout(
            rail: withRail ? const SizedBox(key: railKey, width: 76) : null,
            mainView: const SizedBox.expand(key: mainKey),
            sideView: const SizedBox.expand(key: sideKey),
          ),
        ),
      ),
    ),
  );
}

Rect rectOf(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

void main() {
  final vertical = feature(const Rect.fromLTRB(420, 0, 440, 800));

  testWidgets('LTR: panes end and start at the hinge', (tester) async {
    await pumpLayout(tester, features: [vertical]);
    final rail = rectOf(tester, railKey);
    final main = rectOf(tester, mainKey);
    expect(rail.left, 0);
    expect(main.right, 420);
    expect(main.left, rail.right + 1);
    expect(rectOf(tester, sideKey).left, 440);
    expect(rectOf(tester, sideKey).right, 860);
  });

  testWidgets('LTR without a rail: the main pane is exactly the left half', (
    tester,
  ) async {
    await pumpLayout(tester, features: [vertical], withRail: false);
    final main = rectOf(tester, mainKey);
    expect(main.left, 0);
    expect(main.width, 420);
  });

  testWidgets('RTL: panes swap sides around the hinge', (tester) async {
    await pumpLayout(
      tester,
      features: [vertical],
      direction: TextDirection.rtl,
    );
    expect(rectOf(tester, railKey).right, 860);
    expect(rectOf(tester, mainKey).left, 440);
    expect(rectOf(tester, sideKey).left, 0);
    expect(rectOf(tester, sideKey).right, 420);
  });

  for (final direction in TextDirection.values) {
    for (final withRail in [true, false]) {
      testWidgets('each column pads only the screen edges it touches '
          '(${direction.name}, rail: $withRail)', (tester) async {
        final padding = <Key, EdgeInsetsDirectional>{};
        Widget column(Key key) => Builder(
          key: key,
          builder: (context) {
            final p = MediaQuery.paddingOf(context);
            final ltr = direction == TextDirection.ltr;
            padding[key] = EdgeInsetsDirectional.only(
              start: ltr ? p.left : p.right,
              end: ltr ? p.right : p.left,
            );
            return const SizedBox(width: 76);
          },
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: direction,
              child: MediaQuery(
                data: const MediaQueryData(
                  size: Size(800, 600),
                  padding: EdgeInsets.symmetric(horizontal: 30),
                ),
                child: TwoColumnLayout(
                  rail: withRail ? column(railKey) : null,
                  mainView: column(mainKey),
                  sideView: column(sideKey),
                ),
              ),
            ),
          ),
        );
        expect(padding, {
          if (withRail) railKey: const EdgeInsetsDirectional.only(start: 30),
          mainKey: EdgeInsetsDirectional.only(start: withRail ? 0 : 30),
          sideKey: const EdgeInsetsDirectional.only(end: 30),
        });
      });
    }
  }

  group('the old layout is kept', () {
    void expectOldLayout(WidgetTester tester) {
      final rail = rectOf(tester, railKey);
      final main = rectOf(tester, mainKey);
      expect(main.width, FluffyThemes.listColumnWidth);
      expect(main.left, rail.right + 1);
      expect(rectOf(tester, sideKey).left, main.right + 1);
    }

    testWidgets('without a display feature', (tester) async {
      await pumpLayout(tester);
      expectOldLayout(tester);
    });

    testWidgets('with a horizontal hinge', (tester) async {
      await pumpLayout(
        tester,
        features: [feature(const Rect.fromLTRB(0, 390, 860, 410))],
      );
      expectOldLayout(tester);
    });

    testWidgets('with a cutout', (tester) async {
      await pumpLayout(
        tester,
        features: [
          feature(
            const Rect.fromLTRB(420, 0, 440, 40),
            type: ui.DisplayFeatureType.cutout,
          ),
        ],
      );
      expectOldLayout(tester);
    });

    testWidgets('with a hinge that leaves a pane under 280', (tester) async {
      await pumpLayout(
        tester,
        features: [feature(const Rect.fromLTRB(200, 0, 220, 800))],
      );
      expectOldLayout(tester);
    });
  });
}
