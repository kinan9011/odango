// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';
import 'package:odango/utils/chat/display_text.dart';
import 'package:odango/utils/server_capabilities/server_capabilities.dart';
import 'package:odango/utils/server_capabilities/server_capabilities_service.dart';

const pronounsKey = 'io.fsky.nyx.pronouns';
const timezoneKey = 'm.tz';
const maxPronounsLength = 32;
const maxTimezoneLength = 64;

final _timezone = RegExp(r'^(?:UTC|GMT|[A-Za-z]+(?:/[A-Za-z0-9_+\-]+){1,2})$');

/// An IANA name such as `Europe/Berlin` or `America/Argentina/Buenos_Aires`,
/// or `UTC` / `GMT`. The app has no time zone database, so the shape is all
/// that can be checked.
bool isValidTimezone(String value) =>
    value.length <= maxTimezoneLength && _timezone.hasMatch(value);

/// Pronouns and time zone of one account, as other people published them:
/// every value is untrusted, so it is cleaned to one short line here.
class ExtendedProfile {
  final String? pronouns;
  final String? timezone;

  const ExtendedProfile({this.pronouns, this.timezone});

  static const empty = ExtendedProfile();

  bool get isEmpty => pronouns == null && timezone == null;

  factory ExtendedProfile.fromJson(Map<String, Object?> json) {
    final tz = json[timezoneKey];
    return ExtendedProfile(
      pronouns: _pronouns(json[pronounsKey]),
      timezone: tz is String && isValidTimezone(tz) ? tz : null,
    );
  }

  /// The summaries of an MSC4247 list, or a plain string from clients that
  /// wrote one.
  static String? _pronouns(Object? value) {
    final summaries = switch (value) {
      final String text => [text],
      final List<Object?> list => [
        for (final entry in list.take(4))
          if (entry is Map && entry['summary'] is String)
            entry['summary']! as String,
      ],
      _ => const <String>[],
    };
    final text = safeDisplayText(
      summaries.join(', '),
      maxGraphemes: maxPronounsLength,
    );
    return text.isEmpty ? null : text;
  }
}

final _cache = Expando<Map<String, Future<ExtendedProfile>>>('extendedProfile');

extension ExtendedProfileClient on Client {
  /// One request for the whole profile, kept for the session. A failed read
  /// is not kept, so opening the profile again asks again.
  Future<ExtendedProfile> extendedProfile(String userId) {
    final cache = _cache[this] ??= {};
    return cache[userId] ??= _fetchExtendedProfile(userId);
  }

  Future<ExtendedProfile> _fetchExtendedProfile(String userId) async {
    try {
      final json = await request(
        .GET,
        '/client/v3/profile/${Uri.encodeComponent(userId)}',
      );
      return ExtendedProfile.fromJson(json);
    } catch (e) {
      Logs().d('[ExtendedProfile] read failed (${e.runtimeType})');
      _cache[this]?.remove(userId);
      return ExtendedProfile.empty;
    }
  }

  Future<void> setPronouns(String? pronouns, {required String language}) =>
      _setField(
        pronounsKey,
        pronouns == null || pronouns.isEmpty
            ? null
            : [
                {'summary': pronouns, 'language': language},
              ],
      );

  Future<void> setTimezone(String? timezone) => _setField(
    timezoneKey,
    timezone == null || timezone.isEmpty ? null : timezone,
  );

  Future<void> _setField(String key, Object? value) async {
    final id = userID!;
    if (value == null) {
      await deleteProfileField(id, key);
    } else {
      await setProfileField(id, key, {key: value});
    }
    _cache[this]?.remove(id);
  }
}

/// The profile fields of [userId], or null without a single request when the
/// server of [client] does not offer extended profiles.
Future<ExtendedProfile?> loadExtendedProfile(
  ServerCapabilitiesService capabilities,
  Client client,
  String userId,
) async {
  final support = (await capabilities.load(
    client,
  ))[ServerFeature.extendedProfiles];
  if (support != FeatureSupport.supported &&
      support != FeatureSupport.partial) {
    return null;
  }
  return client.extendedProfile(userId);
}
