// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:odango/config/design_constants.dart';

final _rawSize = RegExp(r'fontSize:[ \t]*\d');

Map<String, int> rawFontSizeCounts(Map<String, String> sources) => {
  for (final entry in sources.entries)
    if (_rawSize.hasMatch(entry.value))
      entry.key: _rawSize.allMatches(entry.value).length,
};

List<String> allowlistViolations(
  Map<String, int> counts,
  Map<String, int> allowlist,
) => [
  for (final path in {...counts.keys, ...allowlist.keys})
    if ((counts[path] ?? 0) != (allowlist[path] ?? 0))
      '$path: ${counts[path] ?? 0} raw fontSize literals, allowlist ${allowlist[path] ?? 0}',
];

Map<String, String> _libSources() {
  final sources = <String, String>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (path.startsWith('lib/config/')) continue;
    sources[path] = entity.readAsStringSync();
  }
  return sources;
}

const _allowlist = <String, int>{
  'lib/pages/app_lock_unavailable/app_lock_unavailable_page.dart': 2,
  'lib/pages/bootstrap/widgets/new_passphrase_view.dart': 2,
  'lib/pages/bootstrap/widgets/restore_bootstrap_view.dart': 4,
  'lib/pages/bootstrap/widgets/store_recovery_key_view.dart': 2,
  'lib/pages/call/call_page.dart': 3,
  'lib/pages/call/call_tile.dart': 1,
  'lib/pages/call/start_time.dart': 1,
  'lib/pages/chat/chat_app_bar_list_tile.dart': 2,
  'lib/pages/chat/chat_app_bar_title.dart': 3,
  'lib/pages/chat/chat_emoji_picker.dart': 1,
  'lib/pages/chat/chat_event_list.dart': 1,
  'lib/pages/chat/chat_header.dart': 2,
  'lib/pages/chat/chat_input_row.dart': 1,
  'lib/pages/chat/chat_jump_buttons.dart': 1,
  'lib/pages/chat/composer/attachment_type_bar.dart': 1,
  'lib/pages/chat/composer/format_panel.dart': 1,
  'lib/pages/chat/edit_history_sheet.dart': 6,
  'lib/pages/chat/encryption_info.dart': 1,
  'lib/pages/chat/event_info_dialog.dart': 5,
  'lib/pages/chat/events/audio_player.dart': 1,
  'lib/pages/chat/events/cute_events.dart': 2,
  'lib/pages/chat/events/deleted_bubble_content.dart': 1,
  'lib/pages/chat/events/file_bubble_view.dart': 2,
  'lib/pages/chat/events/link_preview_card.dart': 3,
  'lib/pages/chat/events/live_location_bubble.dart': 2,
  'lib/pages/chat/events/map_bubble.dart': 2,
  'lib/pages/chat/events/message.dart': 4,
  'lib/pages/chat/events/message_footer.dart': 3,
  'lib/pages/chat/events/poll.dart': 6,
  'lib/pages/chat/events/reaction_bar.dart': 1,
  'lib/pages/chat/events/reaction_pills.dart': 3,
  'lib/pages/chat/events/reply_content.dart': 2,
  'lib/pages/chat/events/round_video_bubble.dart': 1,
  'lib/pages/chat/events/state_message.dart': 1,
  'lib/pages/chat/events/utd_bubble_content.dart': 2,
  'lib/pages/chat/events/view_once.dart': 2,
  'lib/pages/chat/events/voice_bubble_view.dart': 1,
  'lib/pages/chat/input_bar.dart': 2,
  'lib/pages/chat/live_location/live_location_panel.dart': 6,
  'lib/pages/chat/live_location/live_location_view.dart': 2,
  'lib/pages/chat/new_device_banner.dart': 3,
  'lib/pages/chat/pinned_events.dart': 2,
  'lib/pages/chat/poll_composer/poll_composer_view.dart': 11,
  'lib/pages/chat/recording_input_row.dart': 1,
  'lib/pages/chat/reply_display.dart': 2,
  'lib/pages/chat/retention_sheet.dart': 5,
  'lib/pages/chat/scheduling/scheduled_messages_view.dart': 10,
  'lib/pages/chat/scheduling/send_options_menu.dart': 1,
  'lib/pages/chat/seen_by_row.dart': 1,
  'lib/pages/chat/send_file_dialog.dart': 4,
  'lib/pages/chat/sticker_picker_dialog.dart': 1,
  'lib/pages/chat/suggestion_list.dart': 2,
  'lib/pages/chat/trust_user_key_dialog.dart': 1,
  'lib/pages/chat/utd_why_sheet.dart': 5,
  'lib/pages/chat_details/details_actions.dart': 1,
  'lib/pages/chat_details/details_info.dart': 1,
  'lib/pages/chat_details/details_tabs.dart': 1,
  'lib/pages/chat_details/shared_media_pages.dart': 5,
  'lib/pages/chat_encryption_settings/user_devices_section.dart': 6,
  'lib/pages/chat_list/active_call_indicator.dart': 1,
  'lib/pages/chat_list/archived_chats_row.dart': 2,
  'lib/pages/chat_list/chat_list_body.dart': 2,
  'lib/pages/chat_list/chat_list_item.dart': 5,
  'lib/pages/chat_list/chat_list_tabs.dart': 2,
  'lib/pages/chat_list/chat_list_top_bar.dart': 2,
  'lib/pages/chat_list/client_chooser_button.dart': 1,
  'lib/pages/chat_list/key_backup_banner.dart': 3,
  'lib/pages/chat_list/peek_sheet.dart': 6,
  'lib/pages/chat_list/space_switcher.dart': 5,
  'lib/pages/chat_list/start_chat_fab.dart': 1,
  'lib/pages/chat_list/swipe_action_row.dart': 1,
  'lib/pages/chat_list/unread_bubble.dart': 1,
  'lib/pages/chat_members/member_row.dart': 3,
  'lib/pages/chat_permissions_settings/permission_row.dart': 1,
  'lib/pages/chat_search/message_result_row.dart': 3,
  'lib/pages/database_key_error/database_key_error_page.dart': 2,
  'lib/pages/device_settings/device_settings_view.dart': 2,
  'lib/pages/device_settings/link_device_card.dart': 4,
  'lib/pages/export/export_page_view.dart': 4,
  'lib/pages/global_search/global_search_view.dart': 5,
  'lib/pages/global_search/search_filter_sheet.dart': 4,
  'lib/pages/image_viewer/image_viewer_view.dart': 4,
  'lib/pages/intro/intro_page.dart': 2,
  'lib/pages/invitation_selection/invite_row.dart': 3,
  'lib/pages/invitation_selection/selection_chips.dart': 1,
  'lib/pages/key_verification/key_verification_dialog.dart': 9,
  'lib/pages/media_editor/media_editor_view.dart': 2,
  'lib/pages/new_private_chat/new_private_chat_view.dart': 9,
  'lib/pages/new_private_chat/scan_confirm_sheet.dart': 6,
  'lib/pages/settings/settings_view.dart': 3,
  'lib/pages/settings_appearance/glass_mode_row.dart': 1,
  'lib/pages/settings_appearance/settings_appearance_view.dart': 5,
  'lib/pages/settings_chat/settings_chat_view.dart': 1,
  'lib/pages/settings_emotes/emote_row.dart': 1,
  'lib/pages/settings_emotes/import_archive_dialog.dart': 3,
  'lib/pages/settings_emotes/settings_emotes_view.dart': 1,
  'lib/pages/settings_folders/folder_chat_picker.dart': 1,
  'lib/pages/settings_homeserver/homeserver_details_view.dart': 4,
  'lib/pages/settings_homeserver/settings_homeserver_view.dart': 5,
  'lib/pages/settings_security/default_retention_sheet.dart': 1,
  'lib/pages/settings_security/settings_security_view.dart': 2,
  'lib/pages/sign_in/sign_in_page.dart': 3,
  'lib/pages/space_overview/community_widgets.dart': 4,
  'lib/pages/space_overview/space_overview_view.dart': 5,
  'lib/pages/space_overview/space_overview_widgets.dart': 8,
  'lib/pages/topics/sending_to_bar.dart': 1,
  'lib/pages/topics/topic_chip_bar.dart': 2,
  'lib/pages/topics/topic_create_sheet.dart': 4,
  'lib/pages/topics/topic_hide_menu.dart': 1,
  'lib/pages/topics/topic_row.dart': 4,
  'lib/pages/topics/topics_view.dart': 5,
  'lib/utils/error_reporter.dart': 1,
  'lib/widgets/adaptive_dialogs/adaptive_dialog_action.dart': 4,
  'lib/widgets/adaptive_dialogs/dialog_message.dart': 1,
  'lib/widgets/adaptive_dialogs/profile_sheet_parts.dart': 4,
  'lib/widgets/adaptive_dialogs/show_modal_action_popup.dart': 2,
  'lib/widgets/adaptive_dialogs/user_dialog.dart': 2,
  'lib/widgets/app_search_field.dart': 1,
  'lib/widgets/app_sheet.dart': 1,
  'lib/widgets/glass_menu.dart': 1,
  'lib/widgets/layouts/app_bottom_bar.dart': 1,
  'lib/widgets/layouts/chats_badge.dart': 1,
  'lib/widgets/layouts/empty_page.dart': 1,
  'lib/widgets/layouts/login_scaffold.dart': 1,
  'lib/widgets/lock_screen.dart': 3,
  'lib/widgets/pill_tab_bar.dart': 1,
  'lib/widgets/qr_code_viewer.dart': 1,
  'lib/widgets/settings/mono_value_row.dart': 2,
  'lib/widgets/settings/settings_check_row.dart': 1,
  'lib/widgets/settings/settings_group.dart': 2,
  'lib/widgets/settings/settings_notice.dart': 1,
  'lib/widgets/settings/settings_pill_button.dart': 1,
  'lib/widgets/settings/settings_radio_row.dart': 2,
  'lib/widgets/settings/settings_row.dart': 3,
  'lib/widgets/settings/settings_scaffold.dart': 1,
  'lib/widgets/settings/settings_segmented.dart': 1,
  'lib/widgets/settings/settings_toggle_row.dart': 2,
  'lib/widgets/share_scaffold_dialog.dart': 4,
  'lib/widgets/shell_banner.dart': 3,
  'lib/widgets/underline_tab_strip.dart': 1,
};

void main() {
  test('the text roles shrink from headline to micro, in a sane range', () {
    final roles = [
      AppTypography.headline,
      AppTypography.title,
      AppTypography.subtitle,
      AppTypography.text,
      AppTypography.label,
      AppTypography.caption,
      AppTypography.footnote,
      AppTypography.micro,
    ];
    for (var i = 1; i < roles.length; i++) {
      expect(roles[i], lessThan(roles[i - 1]));
    }
    expect(roles.first, lessThanOrEqualTo(32));
    expect(roles.last, greaterThanOrEqualTo(11));
  });

  group('the scanner', () {
    test('counts only numeric literals', () {
      final counts = rawFontSizeCounts({
        'a.dart':
            'TextStyle(fontSize: 14), TextStyle(fontSize:12.5), '
            'TextStyle(fontSize: AppTypography.text), '
            'TextStyle(fontSize: size)',
        'b.dart': 'TextStyle(fontSize: AppTypography.text)',
      });
      expect(counts, {'a.dart': 2});
    });

    test('a literal in a file the allowlist does not know fails', () {
      final counts = rawFontSizeCounts({'new.dart': 'x(fontSize: 13)'});
      expect(allowlistViolations(counts, {'old.dart': 1}), hasLength(2));
      expect(allowlistViolations(counts, {'new.dart': 1}), isEmpty);
    });

    test('a count that goes up fails', () {
      final counts = rawFontSizeCounts({
        'a.dart': 'x(fontSize: 13), y(fontSize: 14)',
      });
      expect(allowlistViolations(counts, {'a.dart': 1}), hasLength(1));
    });

    test('a count that goes down fails until the allowlist is lowered', () {
      final counts = rawFontSizeCounts({'a.dart': 'x(fontSize: 13)'});
      expect(allowlistViolations(counts, {'a.dart': 2}), hasLength(1));
      expect(allowlistViolations(const {}, {'a.dart': 1}), hasLength(1));
    });
  });

  test('lib/ has no new raw fontSize literals', () {
    expect(
      allowlistViolations(rawFontSizeCounts(_libSources()), _allowlist),
      isEmpty,
    );
  });

  test('the converted hotspots are off the allowlist', () {
    for (final path in [
      'lib/pages/global_search/search_result_widgets.dart',
      'lib/pages/status/status_sheet_view.dart',
      'lib/pages/chat/scheduling/schedule_sheet.dart',
    ]) {
      expect(_allowlist, isNot(contains(path)));
    }
  });
}
