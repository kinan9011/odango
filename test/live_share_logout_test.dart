// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/location/live_share_controller.dart';
import 'package:odango/widgets/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'utils/recording_api.dart';
import 'utils/test_client.dart';

const _room = '!room:example.org';

class _Store implements ShareStore {
  ShareRecord? record;

  @override
  ShareRecord? load() => record;

  @override
  Future<void> save(ShareRecord r) async => record = r;

  @override
  Future<void> clear() async => record = null;
}

class _Ports implements LiveSharePorts {
  final events = <String>[];
  bool failStop = false;
  final position = StreamController<GeoFix>.broadcast();

  @override
  final _Store store = _Store();

  @override
  DateTime now() => DateTime.utc(2026, 11, 24, 12);

  @override
  Stream<GeoFix> positions() => position.stream;

  @override
  Timer timer(Duration after, void Function() callback) => Timer(after, () {});

  @override
  Future<String> sendInfo(
    String owner,
    String roomId, {
    required bool live,
    required Duration timeout,
    required DateTime start,
  }) async {
    if (!live && failStop) throw Exception('offline');
    events.add(live ? 'info-live' : 'info-stopped');
    return r'$info';
  }

  @override
  Future<void> sendBeacon(
    String owner,
    String roomId,
    String infoEventId,
    GeoFix fix,
  ) async => events.add('beacon');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (_) async => null,
        );
  });

  Future<(MatrixState, Client, _Ports, RecordingApi)> mount(
    WidgetTester tester,
    String name, {
    void Function(Client)? beforeMount,
  }) async {
    final api = RecordingApi();
    final ports = _Ports();
    late Client client;
    await tester.runAsync(() async {
      client = await prepareTestClient(
        clientName: name,
        httpClient: api,
        loggedIn: true,
      );
      client.backgroundSync = false;
    });
    beforeMount?.call(client);
    final prefs = await SharedPreferences.getInstance();
    late MatrixState state;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(
          body: Matrix(
            clients: [client],
            store: prefs,
            liveSharePorts: ports,
            child: Builder(
              builder: (context) {
                state = Matrix.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(
      () => client
          .dispose(closeDatabase: true)
          .timeout(const Duration(seconds: 20), onTimeout: () {}),
    );
    return (state, client, ports, api);
  }

  testWidgets('S-3 sign-out ends the share while the account can still send', (
    tester,
  ) async {
    final (state, client, ports, api) = await mount(tester, 'ShareLogoutA');
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    await tester.runAsync(() => state.logoutClient(client));
    await tester.pump(const Duration(milliseconds: 500));
    expect(ports.events, ['info-live', 'info-stopped']);
    expect(api.requests('/logout', method: 'POST'), hasLength(1));
    expect(state.liveShare.active, isFalse);
    expect(ports.store.record, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets('I-1 an offline sign-out leaves no share record behind', (
    tester,
  ) async {
    final (state, client, ports, api) = await mount(tester, 'ShareOffline');
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    ports.failStop = true;
    await tester.runAsync(() => state.logoutClient(client));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    expect(ports.events, ['info-live']);
    expect(api.requests('/logout', method: 'POST'), hasLength(1));
    expect(state.liveShare.active, isFalse);
    expect(ports.store.record, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets('R-3 the /logout chat command ends the share first', (
    tester,
  ) async {
    final (state, client, ports, api) = await mount(tester, 'ShareCmdLogout');
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    await tester.runAsync(() => client.parseAndRunCommand(null, '/logout'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(ports.events, ['info-live', 'info-stopped']);
    expect(api.requests('/logout', method: 'POST'), hasLength(1));
    expect(state.liveShare.active, isFalse);
    expect(ports.store.record, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets('R-3 the /logoutAll chat command ends the share first', (
    tester,
  ) async {
    final (state, client, ports, api) = await mount(tester, 'ShareCmdAll');
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    await tester.runAsync(() => client.parseAndRunCommand(null, '/logoutAll'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(ports.events, ['info-live', 'info-stopped']);
    expect(api.requests('/logout/all', method: 'POST'), hasLength(1));
    expect(state.liveShare.active, isFalse);
    expect(ports.store.record, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets('R-3 no other chat command is replaced', (tester) async {
    late Map<String, CommandExecutionCallback> before;
    final (state, client, ports, _) = await mount(
      tester,
      'ShareCmdOthers',
      beforeMount: (c) => before = Map.of(c.commands),
    );
    expect(client.commands.keys.toSet(), before.keys.toSet());
    expect(before.length, greaterThan(10));
    for (final key in before.keys.where(
      (k) => k != 'logout' && k != 'logoutall',
    )) {
      expect(identical(client.commands[key], before[key]), isTrue, reason: key);
    }
    expect(identical(client.commands['logout'], before['logout']), isFalse);
    expect(
      identical(client.commands['logoutall'], before['logoutall']),
      isFalse,
    );
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    expect(state.liveShare.active, isTrue);
    expect(ports.events, ['info-live']);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets('a share that cannot be stopped tells the user once', (
    tester,
  ) async {
    final (state, client, ports, _) = await mount(tester, 'ShareStopFails');
    await tester.runAsync(
      () => state.liveShare.start(
        _room,
        const Duration(hours: 1),
        owner: client.userID!,
      ),
    );
    ports.failStop = true;
    await tester.runAsync(state.liveShare.stop);
    await tester.pump();
    expect(
      find.text('Your location could not be sent, so sharing stopped.'),
      findsOneWidget,
    );
    expect(state.liveShare.error, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 35));
  });

  testWidgets(
    'S-3 a logout the app did not start still drops the share locally',
    (tester) async {
      final (state, client, ports, _) = await mount(tester, 'ShareLogoutB');
      await tester.runAsync(
        () => state.liveShare.start(
          _room,
          const Duration(hours: 1),
          owner: client.userID!,
        ),
      );
      await tester.runAsync(client.logout);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      expect(state.liveShare.active, isFalse);
      expect(ports.position.hasListener, isFalse);
      expect(ports.store.record, isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 35));
    },
  );
}
