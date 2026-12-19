// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_config.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/matrix_sdk_extensions/room_notification_sound_extension.dart';
import 'package:odango/utils/notifications/notification_channel.dart';
import 'package:odango/widgets/settings/settings_toggle_row.dart';

import 'utils/chat_page_harness.dart';
import 'utils/details_fixtures.dart';
import 'utils/recording_api.dart';

const _sound = {'set_tweak': 'sound', 'value': 'default'};

void main() {
  final api = RecordingApi();
  final h = ChatPageHarness(httpClient: api);
  var counter = 0;

  setUpAll(h.setUpAll);
  setUp(() {
    h.setUp();
    h.resetRooms();
    api.clear();
    api.acceptWrites.add('/pushrules/');
  });
  tearDown(() async {
    h.client.accountData.remove('m.push_rules');
    await h.tearDown();
  });

  void setRules(
    Room room, {
    List<Object?>? roomRule,
    List<Object?>? overrideRule,
  }) {
    h.client.accountData['m.push_rules'] = BasicEvent(
      type: 'm.push_rules',
      content: {
        'global': {
          'room': [
            if (roomRule != null)
              {
                'rule_id': room.id,
                'default': false,
                'enabled': true,
                'actions': roomRule,
              },
          ],
          'override': [
            if (overrideRule != null)
              {
                'rule_id': room.id,
                'default': false,
                'enabled': true,
                'conditions': [
                  {'kind': 'event_match', 'key': 'room_id', 'pattern': room.id},
                ],
                'actions': overrideRule,
              },
          ],
        },
      },
    );
  }

  Room newRoom() =>
      Room(id: RoomId('!sound${counter++}:example.org'), client: h.client);

  String rulePath(Room room) =>
      '/pushrules/global/room/${Uri.encodeComponent(room.id)}';

  group('reading the rule', () {
    test('only an explicit notify rule without a sound tweak is silent', () {
      expect(soundOfRoomRule(null), RoomNotificationSound.system);
      expect(soundOfRoomRule(const []), RoomNotificationSound.system);
      expect(soundOfRoomRule(['notify']), RoomNotificationSound.silent);
      expect(soundOfRoomRule(['notify', _sound]), RoomNotificationSound.system);
      expect(
        soundOfRoomRule([
          'notify',
          {'set_tweak': 'highlight'},
        ]),
        RoomNotificationSound.silent,
      );
    });

    test('a chat without a rule keeps the system sound', () {
      final room = newRoom();
      expect(room.notificationSound, RoomNotificationSound.system);
      setRules(room, roomRule: ['notify']);
      expect(room.notificationSound, RoomNotificationSound.silent);
    });
  });

  group('writing the rule', () {
    test('Silent writes notify without a sound tweak', () async {
      final room = newRoom();
      await room.setNotificationSound(RoomNotificationSound.silent);
      final put = api.requests('/pushrules/', method: 'PUT').single;
      expect(put.url.path, endsWith(rulePath(room)));
      expect((put.json! as Map)['actions'], ['notify']);
      expect(put.body.contains('sound'), isFalse);
    });

    test('Default removes the rule that was written', () async {
      final room = newRoom();
      setRules(room, roomRule: ['notify']);
      await room.setNotificationSound(RoomNotificationSound.system);
      final delete = api.requests('/pushrules/', method: 'DELETE').single;
      expect(delete.url.path, endsWith(rulePath(room)));
      expect(api.requests('/pushrules/', method: 'PUT'), isEmpty);
    });

    test('Default with no rule sends nothing', () async {
      final room = newRoom();
      await room.setNotificationSound(RoomNotificationSound.system);
      expect(api.requests('/pushrules/'), isEmpty);
    });

    test('Silent twice sends once', () async {
      final room = newRoom();
      setRules(room, roomRule: ['notify']);
      await room.setNotificationSound(RoomNotificationSound.silent);
      expect(api.requests('/pushrules/'), isEmpty);
    });

    test('a mentions-only chat keeps its rule', () async {
      final room = newRoom();
      setRules(room, roomRule: const []);
      expect(room.pushRuleState, PushRuleState.mentionsOnly);
      await room.setNotificationSound(RoomNotificationSound.silent);
      expect(api.requests('/pushrules/'), isEmpty);
      expect(room.pushRuleState, PushRuleState.mentionsOnly);
    });

    test('a muted chat keeps its rule', () async {
      final room = newRoom();
      setRules(room, overrideRule: const []);
      expect(room.pushRuleState, PushRuleState.dontNotify);
      await room.setNotificationSound(RoomNotificationSound.silent);
      await room.setNotificationSound(RoomNotificationSound.system);
      expect(api.requests('/pushrules/'), isEmpty);
      expect(room.pushRuleState, PushRuleState.dontNotify);
    });

    test('Silent keeps a chat on the notify level', () async {
      final room = newRoom();
      setRules(room, roomRule: ['notify']);
      expect(room.pushRuleState, PushRuleState.notify);
    });
  });

  group('the Android channel', () {
    test('a silent room gets a channel of its own, others the global one', () {
      expect(
        notificationChannelId('!a:x', RoomNotificationSound.system),
        AppConfig.pushNotificationsChannelId,
      );
      final silent = notificationChannelId(
        '!a:x',
        RoomNotificationSound.silent,
      );
      expect(silent, isNot(AppConfig.pushNotificationsChannelId));
      expect(silent, contains('!a:x'));
      expect(
        notificationChannelId('!b:x', RoomNotificationSound.silent),
        isNot(silent),
      );
    });

    test('the push handler posts on it without a sound and can fall back', () {
      final source = File(
        'lib/utils/notifications/push_helper.dart',
      ).readAsStringSync();
      expect(source, contains('notificationChannelId('));
      expect(source, contains('playSound: false'));
      expect(
        source,
        contains('playSound: sound != RoomNotificationSound.silent'),
      );
      expect(source, contains('channelId = silentChannel.id'));
      expect(source, contains('catch (e, s)'));
    });

    test('the desktop and web path is silent for a silent room', () {
      final source = File(
        'lib/utils/notifications/show_local_notification.dart',
      ).readAsStringSync();
      expect(source, contains('RoomNotificationSound.silent'));
    });
  });

  group('the chat details row', () {
    Future<Room> open(
      WidgetTester tester, {
      List<Object?>? roomRule,
      List<Object?>? overrideRule,
    }) async {
      final room = detailsRoom(h, '!silent${counter++}:example.org');
      setRules(room, roomRule: roomRule, overrideRule: overrideRule);
      await h.open(tester, path: '/rooms/${room.id}/details');
      await h.settle(tester, rounds: 6);
      return room;
    }

    Finder row() => find.byKey(const ValueKey('details_silent'));

    Finder toggle() => find.descendant(
      of: row(),
      matching: find.byKey(SettingsToggleRow.switchKey),
    );

    testWidgets('turning it on writes the silent rule', (tester) async {
      final room = await open(tester);
      await tester.ensureVisible(row());
      await tester.pump();
      final l10n = L10n.of(tester.element(row()));
      expect(find.text(l10n.silentNotifications), findsOneWidget);
      await tester.tap(toggle());
      await h.settle(tester, rounds: 4);
      final put = api.requests('/pushrules/', method: 'PUT').single;
      expect(put.url.path, endsWith(rulePath(room)));
      expect((put.json! as Map)['actions'], ['notify']);
      await h.finish(tester);
    });

    testWidgets('turning it off removes the rule', (tester) async {
      final room = await open(tester, roomRule: ['notify']);
      await tester.ensureVisible(row());
      await tester.pump();
      await tester.tap(toggle());
      await h.settle(tester, rounds: 4);
      expect(
        api.requests('/pushrules/', method: 'DELETE').single.url.path,
        endsWith(rulePath(room)),
      );
      await h.finish(tester);
    });

    testWidgets('a muted chat shows the hint and cannot be toggled', (
      tester,
    ) async {
      await open(tester, overrideRule: const []);
      await tester.ensureVisible(row());
      await tester.pump();
      final l10n = L10n.of(tester.element(row()));
      expect(find.text(l10n.silentNotificationsMutedHint), findsOneWidget);
      await tester.tap(toggle(), warnIfMissed: false);
      await h.settle(tester, rounds: 3);
      expect(api.requests('/pushrules/'), isEmpty);
      await h.finish(tester);
    });
  });
}
