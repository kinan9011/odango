// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/utils/motion.dart';

class SlideOnChange extends StatefulWidget {
  final int serial;
  final int direction;
  final Duration duration;
  final Widget child;

  const SlideOnChange({
    required this.serial,
    required this.direction,
    required this.duration,
    required this.child,
    super.key,
  });

  @override
  State<SlideOnChange> createState() => _SlideOnChangeState();
}

class _SlideOnChangeState extends State<SlideOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(SlideOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serial == widget.serial) return;
    _controller.duration = motionDuration(context, widget.duration);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final sign = (rtl ? -1 : 1) * widget.direction;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = AppMotion.tabSwipeCurve.transform(_controller.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(
              sign * MediaQuery.sizeOf(context).width * (1 - t),
              0,
            ),
            child: child,
          ),
        );
      },
    );
  }
}
