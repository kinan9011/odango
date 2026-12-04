// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:odango/utils/tab_swipe.dart';

class TabSwipeArea extends StatefulWidget {
  final int index;
  final int count;
  final bool enabled;
  final void Function(int target, Duration duration) onSelect;
  final Widget child;

  const TabSwipeArea({
    required this.index,
    required this.count,
    this.enabled = true,
    required this.onSelect,
    required this.child,
    super.key,
  });

  @override
  State<TabSwipeArea> createState() => _TabSwipeAreaState();
}

class _TabSwipeAreaState extends State<TabSwipeArea> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: widget.enabled ? (_) => _dx = 0 : null,
    onHorizontalDragUpdate: widget.enabled
        ? (details) => _dx += details.primaryDelta ?? 0
        : null,
    onHorizontalDragEnd: widget.enabled ? _end : null,
    child: widget.child,
  );

  void _end(DragEndDetails details) {
    final width = context.size?.width ?? 0;
    final velocity = details.primaryVelocity ?? 0;
    final target = swipeTarget(
      index: widget.index.clamp(0, widget.count - 1),
      count: widget.count,
      dx: _dx,
      vx: velocity,
      width: width,
      rtl: Directionality.of(context) == TextDirection.rtl,
    );
    if (target == null) return;
    widget.onSelect(
      target,
      tabSwipeDuration(dx: width - _dx.abs(), width: width, velocity: velocity),
    );
  }
}
