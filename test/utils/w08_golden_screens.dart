// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/pages/chat/events/live_location_bubble.dart';
import 'package:odango/pages/chat/live_location/share_location_sheet.dart';
import 'package:odango/pages/settings_chat/map_server_sheet.dart';
import 'package:odango/utils/location/beacon_names.dart';
import 'package:odango/utils/location/live_share_controller.dart';
import 'package:odango/utils/location/location_access.dart';

import 'golden.dart';

class _Store implements ShareStore {
  @override
  ShareRecord? load() => null;
  @override
  Future<void> save(ShareRecord r) async {}
  @override
  Future<void> clear() async {}
}

class _NoTimer implements Timer {
  @override
  void cancel() {}
  @override
  bool get isActive => false;
  @override
  int get tick => 0;
}

class _IdlePorts implements LiveSharePorts {
  @override
  final store = _Store();
  @override
  DateTime now() => DateTime.utc(2026, 11, 24, 12);
  @override
  Stream<GeoFix> positions() => const Stream.empty();
  @override
  Future<String> sendInfo(
    String owner,
    String roomId, {
    required bool live,
    required Duration timeout,
    required DateTime start,
  }) async => r'$e';
  @override
  Future<void> sendBeacon(String o, String r, String e, GeoFix f) async {}
  @override
  Timer timer(Duration after, void Function() cb) => _NoTimer();
}

final _shareStart = DateTime.utc(2026, 11, 24, 12);

/// The screens of W08 (item 18) that had no golden: the share sheet, the live
/// location bubble and the map server sheet. [room] is a room of a test
/// client that carries the share state event of the bubble.
Future<void> expectW08Goldens(
  WidgetTester tester,
  Room room,
  Iterable<GoldenVariant> variants,
) async {
  final info = Event(
    type: BeaconNames.infoUnstable,
    content: {
      'live': true,
      'timeout': const Duration(minutes: 15).inMilliseconds,
      BeaconNames.sendTs: _shareStart.millisecondsSinceEpoch,
    },
    room: room,
    eventId: EventId(r'$info'),
    senderId: UserId('@alice:example.org'),
    stateKey: '@alice:example.org',
    originServerTs: _shareStart,
  );
  room.setState(info);
  final share = LiveShareController(_IdlePorts());
  addTearDown(share.dispose);
  final screens = <({String name, Size size, Widget Function(Color) child})>[
    (
      name: 'share_location_sheet',
      size: const Size(400, 640),
      child: (_) => ShareLocationSheet(
        roomId: '!r:example.org',
        owner: '@alice:example.org',
        share: share,
        canShare: true,
        access: () async => LocationAccess.granted,
      ),
    ),
    (
      name: 'live_location_bubble',
      size: const Size(400, 80),
      child: (ink) => Align(
        alignment: AlignmentDirectional.topStart,
        child: LiveLocationBubble(
          event: info,
          textColor: ink,
          now: _shareStart.add(const Duration(minutes: 1)),
        ),
      ),
    ),
    (
      name: 'map_server_sheet',
      size: const Size(400, 720),
      child: (_) => const MapServerSheet(),
    ),
  ];
  for (final screen in screens) {
    for (final variant in variants) {
      await pumpGoldenWidget(
        tester,
        screen.child(
          variant.brightness == Brightness.dark
              ? const Color(0xFFFFFFFF)
              : const Color(0xFF000000),
        ),
        brightness: variant.brightness,
        rtl: variant.rtl,
        locale: variant.locale,
        size: screen.size,
        settle: false,
        afterAssets: const Duration(seconds: 1),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${screen.name}_${variant.suffix}.png'),
      );
    }
  }
}
