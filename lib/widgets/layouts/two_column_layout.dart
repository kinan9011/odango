// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:odango/config/themes.dart';
import 'package:odango/utils/hinge_split.dart';

class TwoColumnLayout extends StatelessWidget {
  final Widget? rail;
  final Widget mainView;
  final Widget sideView;

  const TwoColumnLayout({
    super.key,
    required this.mainView,
    required this.sideView,
    this.rail,
  });

  @override
  Widget build(BuildContext context) {
    final divider = Container(
      width: 1.0,
      color: Theme.of(context).dividerColor,
    );
    final hinge = hingeSplit(
      width: MediaQuery.sizeOf(context).width,
      direction: Directionality.of(context),
      features: MediaQuery.displayFeaturesOf(context),
    );
    if (hinge != null) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: hinge.start,
              child: Row(
                children: [
                  if (rail != null) ...[
                    _ReadingOrderColumn(rail!, start: true),
                    divider,
                  ],
                  Expanded(
                    child: ClipRect(
                      child: _ReadingOrderColumn(mainView, start: rail == null),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: hinge.end - hinge.start),
            Expanded(
              child: ClipRRect(child: _ReadingOrderColumn(sideView, end: true)),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          if (rail != null) ...[
            _ReadingOrderColumn(rail!, start: true),
            divider,
          ],
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(),
            width: FluffyThemes.listColumnWidth,
            child: _ReadingOrderColumn(mainView, start: rail == null),
          ),
          divider,
          Expanded(
            child: ClipRRect(child: _ReadingOrderColumn(sideView, end: true)),
          ),
        ],
      ),
    );
  }
}

/// Tab walks one column completely before it enters the next one. Only a column
/// at the [start] or [end] edge of the screen keeps the safe area of that edge.
class _ReadingOrderColumn extends StatelessWidget {
  final Widget child;
  final bool start;
  final bool end;

  const _ReadingOrderColumn(this.child, {this.start = false, this.end = false});

  @override
  Widget build(BuildContext context) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return MediaQuery.removePadding(
      context: context,
      removeLeft: ltr ? !start : !end,
      removeRight: ltr ? !end : !start,
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(),
        child: child,
      ),
    );
  }
}
