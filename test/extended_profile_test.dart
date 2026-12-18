// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/extended_profile.dart';
import 'package:odango/utils/server_capabilities/server_capabilities.dart';
import 'package:odango/utils/server_capabilities/server_capabilities_service.dart';
import 'package:odango/widgets/adaptive_dialogs/user_dialog.dart';

import 'utils/chat_page_harness.dart';
import 'utils/recording_api.dart';

const _me = '@test:fakeServer.notExisting';
var _peerCount = 0;
final rlo = String.fromCharCode(0x202E);

class _Source implements ServerCapabilitySource {
  final Object versions;
  final Object? capabilities;
  _Source(this.versions, {this.capabilities});

  @override
  Future<ServerCapabilityInputs> fetch() async => ServerCapabilityInputs(
    versionsJson: versions,
    wellKnownJson: const <String, Object?>{},
    capabilitiesJson: capabilities,
    hasAuthMetadata: false,
  );
}

const _supported = {
  'versions': ['v1.1'],
  'unstable_features': {'uk.tcpip.msc4133': true},
};

const _unsupported = {
  'versions': ['v1.1'],
};

void main() {
  final api = RecordingApi();
  final harness = ChatPageHarness(httpClient: api);
  Object? peerProfile;
  // The profile cache lives as long as the client, so every test asks about a
  // user nobody asked about before.
  late String peer;
  String encoded() => Uri.encodeComponent(peer);

  setUpAll(harness.setUpAll);
  setUp(() async {
    peer = '@peer${_peerCount++}:example.com';
    harness.setUp();
    await AppSettings.store.clear();
    api.clear();
    api.getOverrides.clear();
    api.acceptWrites.add('/profile/');
    peerProfile = {
      'displayname': 'Alice',
      'm.tz': 'Europe/Berlin',
      'io.fsky.nyx.pronouns': [
        {'summary': 'she/her', 'language': 'en'},
      ],
    };
    api.getResponder = (url) {
      final path = Uri.decodeFull(url.path);
      if (path.endsWith('/profile/$peer')) return peerProfile;
      if (path.endsWith('/profile/$_me')) return {'displayname': 'Me'};
      return null;
    };
  });
  tearDown(() async {
    api.getResponder = null;
    await harness.tearDown();
  });

  Iterable<RecordedRequest> profileGets() =>
      api.requests('/profile/', method: 'GET');

  group('the profile field values', () {
    test('a valid profile is read', () {
      final profile = ExtendedProfile.fromJson({
        'm.tz': 'America/Argentina/Buenos_Aires',
        'io.fsky.nyx.pronouns': [
          {'summary': 'they/them', 'language': 'en'},
        ],
      });
      expect(profile.timezone, 'America/Argentina/Buenos_Aires');
      expect(profile.pronouns, 'they/them');
    });

    test('a plain string is accepted as pronouns', () {
      expect(
        ExtendedProfile.fromJson({'io.fsky.nyx.pronouns': 'he/him'}).pronouns,
        'he/him',
      );
    });

    test('override characters and line breaks are removed', () {
      final profile = ExtendedProfile.fromJson({
        'io.fsky.nyx.pronouns': [
          {'summary': 'he$rlo/him\nsecond line', 'language': 'en'},
        ],
      });
      expect(profile.pronouns, 'he /him second line');
      expect(profile.pronouns!.contains(rlo), isFalse);
    });

    test('pronouns are cut to the length cap', () {
      final profile = ExtendedProfile.fromJson({
        'io.fsky.nyx.pronouns': [
          {'summary': 'x' * 500, 'language': 'en'},
        ],
      });
      expect(profile.pronouns!.characters.length, 32);
    });

    test('values of the wrong type are dropped', () {
      final profile = ExtendedProfile.fromJson({
        'm.tz': 5,
        'io.fsky.nyx.pronouns': {'summary': 'x'},
      });
      expect(profile.isEmpty, isTrue);
    });

    test('time zone names: IANA shapes pass, everything else is dropped', () {
      for (final good in [
        'Europe/Berlin',
        'America/Argentina/Buenos_Aires',
        'Etc/GMT+5',
        'UTC',
        'GMT',
      ]) {
        expect(isValidTimezone(good), isTrue, reason: good);
      }
      for (final bad in [
        '',
        'Europe',
        'Europe/',
        '/Berlin',
        '../etc/passwd',
        'Europe/Ber lin',
        'Europe/Berlin\n',
        'Europe/${rlo}Berlin',
        'A/B/C/D',
        'utc offset',
        'Europe/${'a' * 70}',
      ]) {
        expect(isValidTimezone(bad), isFalse, reason: bad);
      }
      expect(ExtendedProfile.fromJson({'m.tz': 'Not a zone'}).timezone, isNull);
    });
  });

  group('writing', () {
    test('setting a time zone is one PUT with the key as body', () async {
      await harness.client.setTimezone('Europe/Berlin');
      final puts = api.requests('/profile/', method: 'PUT');
      expect(puts, hasLength(1));
      expect(
        puts.single.url.path,
        endsWith('/profile/%40test%3AfakeServer.notExisting/m.tz'),
      );
      expect(puts.single.json, {'m.tz': 'Europe/Berlin'});
    });

    test('pronouns are written as an MSC4247 list', () async {
      await harness.client.setPronouns('she/her', language: 'de');
      final put = api.requests('/profile/', method: 'PUT').single;
      expect(
        put.url.path,
        endsWith(
          '/profile/%40test%3AfakeServer.notExisting/io.fsky.nyx.pronouns',
        ),
      );
      expect(put.json, {
        'io.fsky.nyx.pronouns': [
          {'summary': 'she/her', 'language': 'de'},
        ],
      });
    });

    test('an empty value deletes the field', () async {
      await harness.client.setTimezone('');
      await harness.client.setPronouns(null, language: 'en');
      expect(api.requests('/profile/', method: 'PUT'), isEmpty);
      final deletes = api.requests('/profile/', method: 'DELETE');
      expect(deletes, hasLength(2));
      expect(deletes.map((r) => r.url.path.split('/').last), [
        'm.tz',
        'io.fsky.nyx.pronouns',
      ]);
    });

    test('writing refreshes the cached own profile', () async {
      await harness.client.extendedProfile(_me);
      await harness.client.setTimezone('UTC');
      await harness.client.extendedProfile(_me);
      expect(profileGets(), hasLength(2));
    });
  });

  group('reading', () {
    test('one request per user, then the cache', () async {
      final first = await harness.client.extendedProfile(peer);
      final second = await harness.client.extendedProfile(peer);
      expect(first.timezone, 'Europe/Berlin');
      expect(second.pronouns, 'she/her');
      expect(profileGets(), hasLength(1));
      expect(profileGets().single.url.path, endsWith('/profile/${encoded()}'));
    });

    test('a failed read shows nothing and is asked again next time', () async {
      api.forbidden.add('/profile/${encoded()}');
      final failed = await harness.client.extendedProfile(peer);
      expect(failed.isEmpty, isTrue);
      api.forbidden.clear();
      final again = await harness.client.extendedProfile(peer);
      expect(again.timezone, 'Europe/Berlin');
    });

    test(
      'a server without extended profiles gets no profile request',
      () async {
        final service = ServerCapabilitiesService(
          sourceFor: (_) => _Source(_unsupported),
        );
        final profile = await loadExtendedProfile(
          service,
          harness.client,
          peer,
        );
        expect(profile, isNull);
        expect(profileGets(), isEmpty);
      },
    );

    test('a supporting server is asked', () async {
      final service = ServerCapabilitiesService(
        sourceFor: (_) => _Source(_supported),
      );
      final profile = await loadExtendedProfile(service, harness.client, peer);
      expect(profile!.pronouns, 'she/her');
      expect(profileGets(), hasLength(1));
    });

    test('read-only (profile changes disabled) still reads', () async {
      final service = ServerCapabilitiesService(
        sourceFor: (_) => _Source(
          _supported,
          capabilities: {
            'm.profile_fields': {'enabled': false},
          },
        ),
      );
      final caps = await service.load(harness.client);
      expect(caps[ServerFeature.extendedProfiles], FeatureSupport.partial);
      expect(
        await loadExtendedProfile(service, harness.client, peer),
        isNotNull,
      );
    });
  });

  group('screens', () {
    Future<void> openProfile(WidgetTester tester, Object versions) async {
      api.getOverrides['/client/versions'] = versions;
      await harness.open(tester, path: '/profile');
    }

    testWidgets('own profile: supported server shows both edit rows', (
      tester,
    ) async {
      await openProfile(tester, _supported);
      expect(find.byKey(const ValueKey('profile_pronouns')), findsOneWidget);
      expect(find.byKey(const ValueKey('profile_timezone')), findsOneWidget);
      await harness.finish(tester);
    });

    testWidgets('own profile: unsupported server hides them and asks nothing', (
      tester,
    ) async {
      await openProfile(tester, _unsupported);
      expect(find.byKey(const ValueKey('profile_pronouns')), findsNothing);
      expect(find.byKey(const ValueKey('profile_timezone')), findsNothing);
      await harness.finish(tester);
    });

    testWidgets('editing the time zone sends it and a bad name is refused', (
      tester,
    ) async {
      await openProfile(tester, _supported);
      await tester.tap(find.byKey(const ValueKey('profile_timezone')));
      await harness.settle(tester, rounds: 3);
      await tester.enterText(find.byType(TextField), 'not a zone');
      final l10n = L10n.of(tester.element(find.byType(TextField)));
      await tester.tap(find.text(l10n.ok));
      await harness.settle(tester, rounds: 3);
      expect(find.text(l10n.invalidTimeZone), findsOneWidget);
      expect(api.requests('/profile/', method: 'PUT'), isEmpty);
      await tester.enterText(find.byType(TextField), 'Europe/Paris');
      await tester.tap(find.text(l10n.ok));
      await harness.settle(tester, rounds: 6);
      final put = api.requests('/profile/', method: 'PUT').single;
      expect(put.json, {'m.tz': 'Europe/Paris'});
      await harness.finish(tester);
    });

    Future<BuildContext> openDialog(
      WidgetTester tester,
      Object versions,
    ) async {
      api.getOverrides['/client/versions'] = versions;
      await harness.open(tester, path: '/settings');
      final context = tester.element(find.byType(Scaffold).first);
      unawaited(
        UserDialog.show(
          context: context,
          profile: Profile(userId: UserId(peer), displayName: 'Alice'),
        ),
      );
      await harness.settle(tester, rounds: 6);
      return context;
    }

    testWidgets("another user's pronouns and time zone are shown", (
      tester,
    ) async {
      await openDialog(tester, _supported);
      expect(
        find.byKey(const ValueKey('profile_other_pronouns')),
        findsOneWidget,
      );
      expect(find.textContaining('she/her'), findsOneWidget);
      expect(find.textContaining('Europe/Berlin'), findsOneWidget);
      await harness.finish(tester);
    });

    testWidgets('hostile values are cleaned before they are drawn', (
      tester,
    ) async {
      peerProfile = {
        'm.tz': 'Europe/Berlin',
        'io.fsky.nyx.pronouns': [
          {'summary': 'she$rlo/her', 'language': 'en'},
        ],
      };
      await openDialog(tester, _supported);
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .join('|');
      expect(shown.contains(rlo), isFalse);
      expect(shown, contains('she /her'));
      await harness.finish(tester);
    });

    testWidgets('an unsupported server: no rows and no profile read', (
      tester,
    ) async {
      await openDialog(tester, _unsupported);
      expect(
        find.byKey(const ValueKey('profile_other_pronouns')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('profile_other_timezone')),
        findsNothing,
      );
      expect(
        profileGets().where((r) => r.url.path.contains(encoded())),
        isEmpty,
      );
      await harness.finish(tester);
    });
  });
}
