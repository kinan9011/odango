// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/chat_list/swipe_actions.dart';
import 'package:odango/widgets/adaptive_dialogs/show_modal_action_popup.dart';
import 'package:odango/widgets/app_sheet.dart';

import 'map_server_sheet.dart';
import 'settings_chat_view.dart';

String swipeActionLabel(L10n l10n, SwipeAction? action) => switch (action) {
  null => l10n.swipeActionNone,
  SwipeAction.toggleRead => l10n.swipeActionReadUnread,
  SwipeAction.mute => l10n.mute,
  SwipeAction.pin => l10n.pin,
  SwipeAction.archive => l10n.archive,
};

class SettingsChat extends StatefulWidget {
  const SettingsChat({super.key});

  @override
  SettingsChatController createState() => SettingsChatController();
}

class SettingsChatController extends State<SettingsChat> {
  Future<void> pickMapServer() => showAppSheet<void>(
    context: context,
    builder: (_) => const MapServerSheet(),
  );

  Future<void> pickSwipeAction(AppSettings<String> setting) async {
    final l10n = L10n.of(context);
    final value = await showModalActionPopup<String>(
      context: context,
      title: setting == AppSettings.chatSwipeRightAction
          ? l10n.swipeRight
          : l10n.swipeLeft,
      actions: [
        for (final action in SwipeAction.values)
          AdaptiveModalAction(
            value: action.name,
            label: swipeActionLabel(l10n, action),
          ),
        AdaptiveModalAction(value: 'none', label: l10n.swipeActionNone),
      ],
    );
    if (value != null) await setting.setItem(value);
  }

  Future<void> pickDoubleTapReaction() async {
    final emoji = await showAppSheet<String>(
      context: context,
      builder: (context) {
        final tokens = AppTokens.of(context);
        return AppSheet(
          title: L10n.of(context).doubleTapReaction,
          child: SizedBox(
            height: math.min(420, MediaQuery.sizeOf(context).height * 0.6),
            child: EmojiPicker(
              onEmojiSelected: (_, emoji) =>
                  Navigator.of(context).pop(emoji.emoji),
              config: Config(
                locale: Localizations.localeOf(context),
                emojiSet: getEmojiSetFromAllLocales,
                emojiViewConfig: const EmojiViewConfig(
                  backgroundColor: Colors.transparent,
                ),
                bottomActionBarConfig: const BottomActionBarConfig(
                  enabled: false,
                ),
                categoryViewConfig: CategoryViewConfig(
                  initCategory: Category.SMILEYS,
                  backspaceColor: tokens.acc,
                  iconColor: tokens.mut,
                  iconColorSelected: tokens.acc,
                  indicatorColor: tokens.acc,
                  backgroundColor: tokens.surf,
                ),
                skinToneConfig: SkinToneConfig(
                  dialogBackgroundColor: tokens.surf2,
                  indicatorColor: tokens.fg,
                ),
              ),
            ),
          ),
        );
      },
    );
    if (emoji == null) return;
    await AppSettings.doubleTapReaction.setItem(emoji);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => SettingsChatView(this);
}
