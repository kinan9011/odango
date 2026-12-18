// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat_list/peek_sheet.dart';
import 'package:odango/utils/chat_list/peek_menu.dart';
import 'package:odango/utils/chat_list/swipe_actions.dart';
import 'package:odango/utils/matrix_sdk_extensions/chat_list_room_extension.dart';
import 'package:odango/widgets/future_loading_dialog.dart';
import 'package:odango/widgets/matrix.dart';

class ChatRowActions {
  final Future<void> Function(String roomId, SwipeAction action) run;
  final void Function(String roomId, BuildContext context) more;
  final void Function(String roomId, BuildContext context) peek;

  const ChatRowActions({
    required this.run,
    required this.more,
    required this.peek,
  });

  factory ChatRowActions.forChatList(
    BuildContext context,
    void Function(Room room, BuildContext rowContext) more,
    void Function(Room room) leave,
  ) => ChatRowActions(
    run: (roomId, action) =>
        _runRowAction(context, Matrix.of(context).client, roomId, action),
    more: (roomId, rowContext) {
      final room = Matrix.of(context).client.getRoomById(RoomId(roomId));
      if (room != null && rowContext.mounted) more(room, rowContext);
    },
    peek: (roomId, rowContext) {
      final room = Matrix.of(context).client.getRoomById(RoomId(roomId));
      if (room == null || !room.canSwipe) return;
      showPeek(
        rowContext,
        room,
        onOpenChat: () {
          if (context.mounted) context.go('/rooms/${room.id}');
        },
        onSelect: (item, shown) {
          if (!context.mounted || !peekStillShown(room, item, shown)) return;
          switch (item) {
            case PeekMenuItem.toggleRead:
              _runRowAction(
                context,
                room.client,
                room.id,
                SwipeAction.toggleRead,
              );
            case PeekMenuItem.pin:
              _runRowAction(context, room.client, room.id, SwipeAction.pin);
            case PeekMenuItem.mute:
              _runRowAction(context, room.client, room.id, SwipeAction.mute);
            case PeekMenuItem.archive:
              _runRowAction(context, room.client, room.id, SwipeAction.archive);
            case PeekMenuItem.leave:
              leave(room);
            case PeekMenuItem.more:
              if (rowContext.mounted) more(room, rowContext);
          }
        },
      );
    },
  );
}

Future<void> _runRowAction(
  BuildContext context,
  Client client,
  String roomId,
  SwipeAction action,
) async {
  await showFutureLoadingDialog(
    context: context,
    future: () => runSwipeAction(
      client,
      roomId,
      action,
      publicReceipts: AppSettings.sendPublicReadReceipts.value,
    ),
  );
}

class SwipeActionRow extends StatefulWidget {
  static const buttonWidth = 72.0;
  static const _supportedDevices = {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
  };

  final String roomId;
  final ChatRowActions actions;
  final SwipeAction? right;
  final SwipeAction? left;
  final bool unread;
  final bool muted;
  final bool pinned;
  final bool archived;
  final Widget child;

  const SwipeActionRow({
    required this.roomId,
    required this.actions,
    required this.right,
    required this.left,
    required this.unread,
    required this.muted,
    required this.pinned,
    required this.archived,
    required this.child,
    super.key,
  });

  @override
  State<SwipeActionRow> createState() => _SwipeActionRowState();
}

class _SwipeActionRowState extends State<SwipeActionRow>
    with SingleTickerProviderStateMixin {
  static const _threshold = SwipeActionRow.buttonWidth * 0.78;

  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  );
  var _dragged = false;

  double get _offset => _controller.value;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void didUpdateWidget(SwipeActionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) _controller.value = 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateToClosed() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0;
      return;
    }
    _controller.animateTo(
      0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
  }

  void _update(DragUpdateDetails details) {
    _dragged = true;
    final logical = details.delta.dx * (_rtl ? -1 : 1);
    _controller.value = (_offset + logical).clamp(
      widget.left == null ? 0.0 : -SwipeActionRow.buttonWidth,
      widget.right == null ? 0.0 : SwipeActionRow.buttonWidth,
    );
  }

  void _end(DragEndDetails details) {
    if (!_dragged) return;
    _dragged = false;
    final action = _offset >= _threshold
        ? widget.right
        : _offset <= -_threshold
        ? widget.left
        : null;
    if (action != null) widget.actions.run(widget.roomId, action);
    _animateToClosed();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final l10n = L10n.of(context);
    final sign = _rtl ? -1.0 : 1.0;
    final (action, side) = _offset > 0
        ? (widget.right, true)
        : (widget.left, false);
    final tile = switch (action) {
      null => null,
      SwipeAction.toggleRead => (
        tokens.acc,
        tokens.onacc,
        widget.unread
            ? Icons.mark_chat_read_rounded
            : Icons.mark_chat_unread_rounded,
        widget.unread ? l10n.markAsRead : l10n.markAsUnread,
      ),
      SwipeAction.mute => (
        tokens.mbad,
        Colors.white,
        Icons.notifications_off_rounded,
        widget.muted ? l10n.unmute : l10n.mute,
      ),
      SwipeAction.pin => (
        tokens.okS,
        tokens.onOkS,
        Icons.push_pin_rounded,
        widget.pinned ? l10n.unpin : l10n.pin,
      ),
      SwipeAction.archive => (
        tokens.acc,
        tokens.onacc,
        Icons.inventory_2_rounded,
        widget.archived ? l10n.unarchive : l10n.archive,
      ),
    };
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      supportedDevices: SwipeActionRow._supportedDevices,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: () => _dragged = false,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Stack(
            children: [
              if (_offset != 0 && tile != null)
                PositionedDirectional(
                  start: side ? 0 : null,
                  end: side ? null : 0,
                  top: 0,
                  bottom: 0,
                  width: SwipeActionRow.buttonWidth,
                  child: ExcludeSemantics(
                    child: _ActionTile(
                      key: ValueKey('swipe_${action!.name}'),
                      color: tile.$1,
                      foreground: tile.$2,
                      icon: tile.$3,
                      label: tile.$4,
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(_offset * sign, 0),
                child: child,
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final Color color;
  final Color foreground;
  final IconData icon;
  final String label;

  const _ActionTile({
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 3,
      children: [
        Icon(icon, size: 22, color: foreground),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: foreground,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
