// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:odango/utils/extended_profile.dart';
import 'package:odango/widgets/matrix.dart';
import 'package:odango/widgets/settings/settings_group.dart';

/// Pronouns and time zone of someone else, above the Matrix ID. Nothing is
/// shown while loading, on servers without extended profiles, on a failed
/// read or when the person set neither. No local time: the app has no time
/// zone database, so only the IANA name is shown.
class ProfileExtendedRows extends StatefulWidget {
  final Client client;
  final String userId;

  const ProfileExtendedRows({
    required this.client,
    required this.userId,
    super.key,
  });

  @override
  State<ProfileExtendedRows> createState() => _ProfileExtendedRowsState();
}

class _ProfileExtendedRowsState extends State<ProfileExtendedRows> {
  late final Future<ExtendedProfile?> _profile = loadExtendedProfile(
    Matrix.of(context).serverCapabilities,
    widget.client,
    widget.userId,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<ExtendedProfile?>(
    future: _profile,
    builder: (context, snapshot) {
      final l10n = L10n.of(context);
      final profile = snapshot.data;
      final pronouns = profile?.pronouns;
      final timezone = profile?.timezone;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pronouns != null)
            _Field(
              key: const ValueKey('profile_other_pronouns'),
              value: isolatedDisplayText(
                pronouns,
                maxGraphemes: maxPronounsLength,
              ),
              label: l10n.pronouns,
            ),
          if (timezone != null)
            _Field(
              key: const ValueKey('profile_other_timezone'),
              value: AppTypography.ltr(timezone),
              label: l10n.timeZone,
            ),
        ],
      );
    },
  );
}

class _Field extends StatelessWidget {
  final String value;
  final String label;

  const _Field({required this.value, required this.label, super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSettingsLayout.rowPadding,
            vertical: AppSpacing.l,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: tokens.fg,
                  fontSize: AppTypography.label,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: tokens.mut,
                  fontSize: AppTypography.footnote,
                ),
              ),
            ],
          ),
        ),
        const SettingsDivider(inset: AppSettingsLayout.rowPadding),
      ],
    );
  }
}
