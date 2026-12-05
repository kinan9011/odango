// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/chat_list/folder_ref.dart';
import 'package:odango/utils/chat_list/swipe_actions.dart';
import 'package:odango/utils/platform_infos.dart';
import 'package:odango/widgets/settings/settings_group.dart';
import 'package:odango/widgets/settings/settings_row.dart';
import 'package:odango/widgets/settings/settings_scaffold.dart';
import 'package:odango/widgets/settings/settings_segmented.dart';
import 'package:odango/widgets/settings/settings_toggle_row.dart';

import 'map_server_sheet.dart';
import 'settings_chat.dart';

class SettingsChatView extends StatelessWidget {
  final SettingsChatController controller;
  const SettingsChatView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ValueListenableBuilder(
      valueListenable: AppSettings.doubleTapToReact.listenable,
      builder: (context, _, _) => SettingsScaffold(
        title: l10n.chat,
        children: [
          SettingsGroup(
            header: l10n.chatSettingsSectionChatList,
            footer: l10n.chatSettingsFooterChatList,
            rows: [
              _SegmentedRow<SpaceNavigationMode>(
                icon: Icons.dashboard_customize_outlined,
                title: l10n.spaceNavigation,
                setting: AppSettings.spaceNavigation,
                items: [
                  (SpaceNavigationMode.tabs, l10n.spaceNavigationTabs),
                  (SpaceNavigationMode.switcher, l10n.spaceNavigationSwitcher),
                ],
                parse: SpaceNavigationMode.fromSetting,
              ),
              _SegmentedRow<ChatListSwipe>(
                icon: Icons.swipe_rounded,
                title: l10n.chatListSwipe,
                setting: AppSettings.chatListSwipe,
                items: [
                  (ChatListSwipe.topTabs, l10n.chatListSwipeTopTabs),
                  (ChatListSwipe.bottomTabs, l10n.chatListSwipeBottomTabs),
                  (ChatListSwipe.actions, l10n.chatListSwipeActions),
                ],
                parse: ChatListSwipe.fromSetting,
              ),
              ValueListenableBuilder(
                valueListenable: AppSettings.chatListSwipe.listenable,
                builder: (context, _, _) =>
                    ChatListSwipe.fromSetting(
                          AppSettings.chatListSwipe.value,
                        ) !=
                        ChatListSwipe.actions
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          _SwipeActionRow(
                            controller,
                            icon: Icons.swipe_right_rounded,
                            title: l10n.swipeRight,
                            setting: AppSettings.chatSwipeRightAction,
                          ),
                          _SwipeActionRow(
                            controller,
                            icon: Icons.swipe_left_rounded,
                            title: l10n.swipeLeft,
                            setting: AppSettings.chatSwipeLeftAction,
                          ),
                        ],
                      ),
              ),
              SettingsRow(
                key: const ValueKey('settings_folders'),
                icon: Icons.folder_outlined,
                title: l10n.folders,
                onTap: () => context.go('/settings/chat/folders'),
              ),
              AppSettingToggleRow(
                icon: Icons.folder_special_outlined,
                title: l10n.showFoldersAfterSpaces,
                setting: AppSettings.showFoldersAfterSpaces,
              ),
              AppSettingToggleRow(
                icon: Icons.mark_chat_unread_outlined,
                title: l10n.showUnreadCountsOnTabs,
                setting: AppSettings.showTabUnreadCounts,
              ),
              AppSettingToggleRow(
                icon: Icons.visibility_off_outlined,
                title: l10n.hideRoomsInSpaces,
                setting: AppSettings.hideRoomsInSpaces,
              ),
              AppSettingToggleRow(
                icon: Icons.unarchive_outlined,
                title: l10n.unarchiveOnMention,
                subtitle: l10n.unarchiveOnMentionDescription,
                setting: AppSettings.unarchiveOnMention,
              ),
            ],
          ),
          SettingsGroup(
            header: l10n.chatSettingsSectionMessages,
            footer: l10n.chatSettingsFooterMessages,
            rows: [
              AppSettingToggleRow(
                icon: Icons.format_bold_rounded,
                title: l10n.formattedMessages,
                subtitle: l10n.formattedMessagesDescription,
                setting: AppSettings.renderHtml,
              ),
              AppSettingToggleRow(
                icon: Icons.link_rounded,
                title: l10n.showLinkPreviews,
                subtitle: l10n.showLinkPreviewsDescription,
                setting: AppSettings.showLinkPreviews,
              ),
              AppSettingToggleRow(
                icon: Icons.delete_sweep_outlined,
                title: l10n.hideRedactedMessages,
                subtitle: l10n.hideRedactedMessagesBody,
                setting: AppSettings.hideRedactedEvents,
              ),
              AppSettingToggleRow(
                icon: Icons.view_carousel_outlined,
                title: l10n.showTopicBarInThread,
                subtitle: l10n.showTopicBarInThreadDescription,
                setting: AppSettings.showTopicBarInThread,
              ),
              AppSettingToggleRow(
                icon: Icons.report_gmailerrorred_rounded,
                title: l10n.hideInvalidOrUnknownMessageFormats,
                setting: AppSettings.hideUnknownEvents,
              ),
              AppSettingToggleRow(
                icon: Icons.image_outlined,
                title: l10n.showThumbnailsInTimeline,
                setting: AppSettings.showThumbnailsInTimeline,
              ),
              if (PlatformInfos.isMobile)
                AppSettingToggleRow(
                  icon: Icons.animation_rounded,
                  title: l10n.autoplayImages,
                  setting: AppSettings.autoplayImages,
                ),
            ],
          ),
          SettingsGroup(
            header: l10n.mediaSettingsGroup,
            rows: [
              AppSettingToggleRow(
                icon: Icons.location_off_outlined,
                title: l10n.removeMediaMetadata,
                subtitle: l10n.removeMediaMetadataDescription,
                setting: AppSettings.stripMediaMetadata,
              ),
              ValueListenableBuilder(
                valueListenable: AppSettings.mapTileServer.listenable,
                builder: (context, _, _) => SettingsRow(
                  key: const ValueKey('settings_map_tiles'),
                  icon: Icons.map_outlined,
                  title: l10n.mapTilesTitle,
                  value: switch (MapServerChoice.of(
                    AppSettings.mapTileServer.value,
                  )) {
                    MapServerChoice.off => l10n.mapTilesOff,
                    MapServerChoice.osm => l10n.mapTilesOsm,
                    MapServerChoice.custom => l10n.mapTilesCustom,
                  },
                  onTap: controller.pickMapServer,
                ),
              ),
            ],
          ),
          if (PlatformInfos.platformCanRecord)
            SettingsGroup(
              header: l10n.voiceVideoGroup,
              rows: [
                AppSettingToggleRow(
                  icon: Icons.mic_none_rounded,
                  title: l10n.voiceMessagesTitle,
                  subtitle: l10n.voiceMessagesDescription,
                  setting: AppSettings.voiceMessagesEnabled,
                ),
                if (PlatformInfos.isMobile)
                  AppSettingToggleRow(
                    icon: Icons.videocam_outlined,
                    title: l10n.videoMessagesTitle,
                    subtitle: l10n.videoMessagesDescription,
                    setting: AppSettings.videoMessagesEnabled,
                  ),
              ],
            ),
          SettingsGroup(
            header: l10n.chatSettingsSectionWriting,
            footer: l10n.chatSettingsFooterWriting,
            rows: [
              AppSettingToggleRow(
                icon: Icons.keyboard_return_rounded,
                title: l10n.sendOnEnter,
                setting: AppSettings.sendOnEnter,
              ),
              AppSettingToggleRow(
                icon: Icons.swipe_left_rounded,
                title: l10n.swipeRightToLeftToReply,
                setting: AppSettings.swipeRightToLeftToReply,
              ),
              AppSettingToggleRow(
                icon: Icons.touch_app_outlined,
                title: l10n.doubleTapToReact,
                subtitle: l10n.doubleTapToReactDescription,
                setting: AppSettings.doubleTapToReact,
              ),
              if (AppSettings.doubleTapToReact.value)
                SettingsRow(
                  key: const ValueKey('settings_double_tap_reaction'),
                  icon: Icons.add_reaction_outlined,
                  title: l10n.doubleTapReaction,
                  value: AppSettings.doubleTapReaction.value,
                  onTap: controller.pickDoubleTapReaction,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentedRow<T extends Enum> extends StatelessWidget {
  final IconData icon;
  final String title;
  final AppSettings<String> setting;
  final List<(T, String)> items;
  final T Function(String) parse;

  const _SegmentedRow({
    required this.icon,
    required this.title,
    required this.setting,
    required this.items,
    required this.parse,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 12, end: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: AppSpacing.l,
            children: [
              SettingsIconTile(icon),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: tokens.fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder(
            valueListenable: setting.listenable,
            builder: (context, _, _) => SettingsSegmented<T>(
              items: items,
              value: parse(setting.value),
              onChanged: (value) => setting.setItem(value.name),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeActionRow extends StatelessWidget {
  final SettingsChatController controller;
  final IconData icon;
  final String title;
  final AppSettings<String> setting;

  const _SwipeActionRow(
    this.controller, {
    required this.icon,
    required this.title,
    required this.setting,
  });

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: setting.listenable,
    builder: (context, _, _) => SettingsRow(
      key: ValueKey('settings_${setting.name}'),
      icon: icon,
      title: title,
      value: swipeActionLabel(
        L10n.of(context),
        swipeActionFromSetting(setting.value),
      ),
      onTap: () => controller.pickSwipeAction(setting),
    ),
  );
}
