// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat/sticker_picker_dialog.dart';
import 'package:odango/widgets/app_sheet.dart';

/// An emoji, or the mxc URI of a custom emote with its shortcode (MSC4027).
typedef PickedReaction = ({String key, String? shortcode});

/// The full emoji and sticker sheet.
Future<PickedReaction?> showCustomReactionSheet(
  BuildContext context,
  Room room,
) {
  final theme = Theme.of(context);
  return showAppSheet<PickedReaction>(
    context: context,
    dialogOnWide: true,
    maxHeight: AppDialog.sheetMaxHeight,
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(context).customReaction),
        leading: CloseButton(onPressed: () => Navigator.of(context).pop(null)),
      ),
      body: SizedBox(
        height: double.infinity,
        child: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: L10n.of(context).emojis),
                  Tab(text: L10n.of(context).stickers),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    EmojiPicker(
                      onEmojiSelected: (_, emoji) => Navigator.of(
                        context,
                      ).pop((key: emoji.emoji, shortcode: null)),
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
                          backspaceColor: theme.colorScheme.primary,
                          iconColor: theme.colorScheme.primary.withAlpha(128),
                          iconColorSelected: theme.colorScheme.primary,
                          indicatorColor: theme.colorScheme.primary,
                          backgroundColor: theme.colorScheme.surface,
                        ),
                        skinToneConfig: SkinToneConfig(
                          dialogBackgroundColor: Color.lerp(
                            theme.colorScheme.surface,
                            theme.colorScheme.primaryContainer,
                            0.75,
                          )!,
                          indicatorColor: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    StickerPickerDialog(
                      room: room,
                      usage: ImagePackUsage.emoticon,
                      onSelected: (sticker, shortcode) =>
                          Navigator.of(context).pop((
                            key: sticker.url.toString(),
                            shortcode: ':$shortcode:',
                          )),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
