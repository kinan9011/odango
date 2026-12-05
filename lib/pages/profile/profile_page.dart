// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/profile/profile_view.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:odango/utils/extended_profile.dart';
import 'package:odango/utils/fluffy_share.dart';
import 'package:odango/utils/server_capabilities/server_capabilities.dart';
import 'package:odango/widgets/adaptive_dialogs/show_text_input_dialog.dart';
import 'package:odango/widgets/future_loading_dialog.dart';
import 'package:odango/widgets/matrix.dart';
import 'package:odango/widgets/qr_code_viewer.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  ProfileController createState() => ProfileController();
}

class ProfileController extends State<ProfilePage> {
  final List<StreamSubscription<Client>> _subscriptions = [];
  late Future<Profile> profileFuture;

  Client get client => Matrix.of(context).client;

  bool get hasAccount => Matrix.of(context).activeClientOrNull != null;

  ExtendedProfile? extended;
  bool canEditExtended = false;

  void _reload() {
    profileFuture = client.getProfileFromUserId(
      client.userID!,
      maxCacheAge: Duration.zero,
    );
  }

  Future<void> _loadExtended() async {
    final loaded = client;
    final capabilities = Matrix.of(context).serverCapabilities;
    final fields = await loadExtendedProfile(
      capabilities,
      loaded,
      loaded.userID!,
    );
    if (!mounted || loaded != client) return;
    setState(() {
      extended = fields;
      canEditExtended = capabilities
          .cached(loaded)
          .supports(ServerFeature.extendedProfiles);
    });
  }

  @override
  void initState() {
    super.initState();
    final matrix = Matrix.of(context);
    profileFuture = client.fetchOwnProfile();
    _subscriptions.addAll([
      matrix.onActiveClientChanged.listen((_) {
        setState(_reload);
        _loadExtended();
      }),
      matrix.onOwnProfileChanged.listen((_) => setState(_reload)),
    ]);
    _loadExtended();
  }

  Future<void> setPronounsAction() async {
    final l10n = L10n.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final input = await showTextInputDialog(
      context: context,
      title: l10n.pronouns,
      okLabel: l10n.ok,
      cancelLabel: l10n.cancel,
      initialText: extended?.pronouns,
      maxLength: maxPronounsLength,
    );
    if (input == null || !mounted) return;
    final result = await showFutureLoadingDialog(
      context: context,
      future: () => client.setPronouns(
        safeDisplayText(input, maxGraphemes: maxPronounsLength),
        language: language,
      ),
    );
    if (result.error == null) await _loadExtended();
  }

  Future<void> setTimezoneAction() async {
    final l10n = L10n.of(context);
    final input = await showTextInputDialog(
      context: context,
      title: l10n.timeZone,
      okLabel: l10n.ok,
      cancelLabel: l10n.cancel,
      hintText: l10n.timeZoneHint,
      initialText: extended?.timezone,
      maxLength: maxTimezoneLength,
      autocorrect: false,
      validator: (value) {
        final name = value.trim();
        return name.isEmpty || isValidTimezone(name)
            ? null
            : l10n.invalidTimeZone;
      },
    );
    if (input == null || !mounted) return;
    final result = await showFutureLoadingDialog(
      context: context,
      future: () => client.setTimezone(input.trim()),
    );
    if (result.error == null) await _loadExtended();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  List<Client> get accounts => Matrix.of(
    context,
  ).widget.clients.where((client) => client.isLogged()).toList();

  void copyMatrixId() =>
      FluffyShare.share(client.userID!, context, copyOnly: true);

  void showQrCode() => showQrCodeViewer(context, client.userID!);

  void addAccount() => context.go('/settings/addaccount');

  void switchAccount(Client other) {
    if (other == client) return;
    Matrix.of(context).setActiveClient(other);
  }

  @override
  Widget build(BuildContext context) =>
      hasAccount ? ProfileView(this) : const SizedBox.shrink();
}
