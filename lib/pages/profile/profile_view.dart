// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_tokens.dart';
import 'package:odango/config/design_constants.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/profile/profile_page.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:odango/utils/extended_profile.dart';
import 'package:odango/utils/matrix_sdk_extensions/user_id_extension.dart';
import 'package:odango/widgets/avatar.dart';

class ProfileView extends StatelessWidget {
  final ProfileController controller;

  const ProfileView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final tokens = AppTokens.of(context);
    final theme = Theme.of(context);
    final client = controller.client;
    final userId = client.userID!;
    final pronouns = controller.extended?.pronouns;
    final timezone = controller.extended?.timezone;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.profile),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          FutureBuilder<Profile>(
            future: controller.profileFuture,
            builder: (context, snapshot) {
              final displayName =
                  snapshot.data?.displayName ?? userId.localpartOrId;
              return Column(
                children: [
                  Avatar(
                    mxContent: snapshot.data?.avatarUrl,
                    name: displayName,
                    colorSeed: userId,
                    size: 96,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Text(
                    displayName,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.huge),
          _Group(
            children: [
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: Text(l10n.matrixId),
                subtitle: Text(AppTypography.ltr(userId)),
                onTap: controller.copyMatrixId,
              ),
              ListTile(
                leading: const Icon(Icons.qr_code_2_rounded),
                title: Text(l10n.myQrCode),
                onTap: controller.showQrCode,
              ),
            ],
          ),
          if (controller.canEditExtended) ...[
            const SizedBox(height: AppSpacing.huge),
            _Group(
              children: [
                ListTile(
                  key: const ValueKey('profile_pronouns'),
                  leading: const Icon(Icons.record_voice_over_outlined),
                  title: Text(l10n.pronouns),
                  subtitle: Text(
                    pronouns == null
                        ? l10n.profileFieldNotSet
                        : isolatedDisplayText(
                            pronouns,
                            maxGraphemes: maxPronounsLength,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: controller.setPronounsAction,
                ),
                ListTile(
                  key: const ValueKey('profile_timezone'),
                  leading: const Icon(Icons.schedule_outlined),
                  title: Text(l10n.timeZone),
                  subtitle: Text(
                    timezone == null
                        ? l10n.profileFieldNotSet
                        : AppTypography.ltr(timezone),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: controller.setTimezoneAction,
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.huge),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.s,
            ),
            child: Text(
              l10n.accounts,
              style: theme.textTheme.labelLarge?.copyWith(color: tokens.acc),
            ),
          ),
          _Group(
            children: [
              for (final account in controller.accounts)
                _AccountTile(
                  key: ObjectKey(account),
                  client: account,
                  selected: account == client,
                  onTap: () => controller.switchAccount(account),
                ),
              ListTile(
                leading: const Icon(Icons.person_add_outlined),
                title: Text(l10n.addAccount),
                onTap: controller.addAccount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;

  const _Group({required this.children});

  @override
  Widget build(BuildContext context) => Material(
    color: AppTokens.of(context).surf2,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _AccountTile extends StatefulWidget {
  final Client client;
  final bool selected;
  final VoidCallback onTap;

  const _AccountTile({
    required this.client,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  State<_AccountTile> createState() => _AccountTileState();
}

class _AccountTileState extends State<_AccountTile> {
  late final Future<Profile> _profile = widget.client.fetchOwnProfile();

  @override
  Widget build(BuildContext context) {
    final userId = widget.client.userID!;
    return FutureBuilder<Profile>(
      future: _profile,
      builder: (context, snapshot) {
        final displayName = snapshot.data?.displayName ?? userId.localpartOrId;
        return ListTile(
          selected: widget.selected,
          leading: Avatar(
            mxContent: snapshot.data?.avatarUrl,
            name: displayName,
            colorSeed: userId,
            size: 40,
          ),
          title: Text(displayName, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            AppTypography.ltr(userId),
            overflow: TextOverflow.ellipsis,
          ),
          trailing: widget.selected ? const Icon(Icons.check_rounded) : null,
          onTap: widget.onTap,
        );
      },
    );
  }
}
