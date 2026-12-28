// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_vodozemac/flutter_vodozemac.dart' as vod;
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/app_config.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/client_manager.dart';
import 'package:odango/utils/custom_http_client.dart';
import 'package:odango/utils/notifications/push_helper.dart';
import 'package:odango/utils/privacy/read_markers.dart';

bool _vodInitialized = false;

extension NotificationResponseJson on NotificationResponse {
  String toJsonString() => jsonEncode({
    'type': notificationResponseType.name,
    'id': id,
    'actionId': actionId,
    'input': input,
    'payload': payload,
    'data': data,
  });

  static NotificationResponse fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, Object?>;
    return NotificationResponse(
      notificationResponseType: NotificationResponseType.values.singleWhere(
        (t) => t.name == json['type'],
      ),
      id: json['id'] as int?,
      actionId: json['actionId'] as String?,
      input: json['input'] as String?,
      payload: json['payload'] as String?,
      data: json['data'] as Map<String, dynamic>,
    );
  }
}

/// Waits until a background notification action has released the database.
Future<void> waitForPushIsolateDone() async {
  if (IsolateNameServer.lookupPortByName(AppConfig.pushIsolatePortName) ==
      null) {
    return;
  }
  Logs().i('Wait for Push Isolate to be done...');
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (IsolateNameServer.lookupPortByName(AppConfig.pushIsolatePortName) !=
          null &&
      DateTime.now().isBefore(deadline)) {
    await Future.delayed(const Duration(milliseconds: 100));
  }
  // Tells a task that still runs to leave the shared database open.
  IsolateNameServer.removePortNameMapping(AppConfig.pushIsolatePortName);
}

@pragma('vm:entry-point')
Future<void> notificationTapBackground(
  NotificationResponse notificationResponse,
) async {
  final sendPort = IsolateNameServer.lookupPortByName(
    AppConfig.mainIsolatePortName,
  );
  if (sendPort != null) {
    sendPort.send(notificationResponse.toJsonString());
    Logs().i('Notification tap sent to main isolate!');
    return;
  }
  Logs().i(
    'Main isolate no up - Create temporary client for notification tap intend!',
  );

  final pushIsolateReceivePort = ReceivePort();
  await runBackgroundClientTask(pushIsolateReceivePort, () async {
    if (!_vodInitialized) {
      await vod.init();
      _vodInitialized = true;
    }
    final store = await AppSettings.init();

    final payload = FluffyChatPushPayload.fromString(
      notificationResponse.payload ?? '',
    );
    final clientName = payload.clientName;
    return clientName == null
        ? (await ClientManager.getClients(
            store: store,
            initialize: false,
            background: true,
          )).first
        : await ClientManager.createClient(clientName, store, background: true);
  }, (client) => notificationTap(notificationResponse, clients: [client]));
}

Future<void> _lastBackgroundTask = Future.value();
int _openBackgroundTasks = 0;

/// Runs one task after the other: every client of an account shares one
/// database handle, so a task that ends would close it for the next one. The
/// port name stays registered until the last task has ended.
///
/// A failure of the setup, the client creation or the init releases the port,
/// disposes the client and lets the main isolate go on (see
/// [waitForPushIsolateDone]).
@visibleForTesting
Future<void> runBackgroundClientTask(
  ReceivePort pushIsolateReceivePort,
  Future<Client> Function() create,
  Future<void> Function(Client client) use,
) {
  _openBackgroundTasks++;
  IsolateNameServer.registerPortWithName(
    pushIsolateReceivePort.sendPort,
    AppConfig.pushIsolatePortName,
  );
  final task = _lastBackgroundTask
      .then((_) => _runClientTask(create, use))
      .whenComplete(() {
        pushIsolateReceivePort.close();
        if (--_openBackgroundTasks > 0) return;
        IsolateNameServer.removePortNameMapping(AppConfig.pushIsolatePortName);
      });
  _lastBackgroundTask = task.catchError((_) {});
  return task;
}

Future<void> _runClientTask(
  Future<Client> Function() create,
  Future<void> Function(Client client) use,
) async {
  Client? client;
  try {
    final created = client = await create();
    await Future(() async {
      await initBackgroundClient(created);
      if (!created.isLogged()) {
        throw Exception('Notification tab in background but not logged in!');
      }
      await use(created);
      // A request that hangs must not hold back the actions behind it.
    }).timeout(const Duration(minutes: 1));
  } finally {
    if (client != null) {
      try {
        // Close the database so the main isolate can safely open it
        // afterwards, unless it gave up waiting and uses the same handle.
        await client.dispose(
          closeDatabase:
              IsolateNameServer.lookupPortByName(
                AppConfig.pushIsolatePortName,
              ) !=
              null,
        );
      } finally {
        unawaited(CustomHttpClient.close(client));
      }
    }
  }
}

/// One attempt, no retry: a storage error leaves the database and the
/// session as they are (see SafeInitClient) and ends this isolate's work.
@visibleForTesting
Future<void> initBackgroundClient(Client client) async {
  await client.abortSync();
  await client.init(
    waitForFirstSync: false,
    waitUntilLoadCompletedLoaded: false,
  );
}

Future<void> notificationTap(
  NotificationResponse notificationResponse, {
  GoRouter? router,
  required List<Client> clients,
  L10n? l10n,
}) async {
  Logs().d(
    'Notification action handler started',
    notificationResponse.notificationResponseType.name,
  );
  final payload = FluffyChatPushPayload.fromString(
    notificationResponse.payload ?? '',
  );
  final client =
      clients.firstWhereOrNull(
        (client) => client.clientName == payload.clientName,
      ) ??
      clients.first;

  updateSummaryNotification(
    flutterLocalNotificationsPlugin: FlutterLocalNotificationsPlugin(),
    clientName: client.clientName,
    l10n: await lookupL10n(PlatformDispatcher.instance.locale),
  );

  switch (notificationResponse.notificationResponseType) {
    case NotificationResponseType.selectedNotification:
      final roomId = payload.roomId;
      if (roomId == null) return;

      if (router == null) {
        Logs().v('Ignore select notification action in background mode');
        return;
      }
      Logs().v('Open room from notification tap', roomId);
      await client.roomsLoading;
      await client.accountDataLoading;
      if (client.getRoomById(RoomId(roomId)) == null) {
        await client
            .waitForRoomInSync(RoomId(roomId))
            .timeout(const Duration(seconds: 30));
      }
      router.go('/rooms/$roomId?client=${client.clientName}');
    case NotificationResponseType.selectedNotificationAction:
      final actionType = FluffyChatNotificationActions.values.singleWhereOrNull(
        (action) => action.name == notificationResponse.actionId,
      );
      if (actionType == null) {
        throw Exception('Selected notification with action but no action ID');
      }
      final roomId = payload.roomId;
      if (roomId == null) {
        throw Exception('Selected notification with action but no payload');
      }
      await client.roomsLoading;
      await client.accountDataLoading;
      await client.userDeviceKeysLoading;
      final room = client.getRoomById(RoomId(roomId));
      if (room == null) {
        throw Exception(
          'Selected notification with action but unknown room $roomId',
        );
      }
      switch (actionType) {
        case FluffyChatNotificationActions.markAsRead:
          await sendReadMarker(
            room,
            payload.eventId ?? room.lastEvent!.eventId,
          );
        case FluffyChatNotificationActions.reply:
          final input = notificationResponse.input;
          if (input == null || input.isEmpty) {
            throw Exception(
              'Selected notification with reply action but without input',
            );
          }

          await room.sendTextEvent(
            input,
            parseCommands: false,
            displayPendingEvent: false,
          );
        case FluffyChatNotificationActions.mute:
          await room.setPushRuleState(PushRuleState.mentionsOnly);
        case FluffyChatNotificationActions.open:
          router?.go('/rooms/$roomId?client=${client.clientName}');
        case FluffyChatNotificationActions.enterCall:
          router?.go('/rooms/$roomId?client=${client.clientName}&action=call');
      }
    case NotificationResponseType.notificationDismissed:
      return;
  }
}

enum FluffyChatNotificationActions { markAsRead, reply, mute, open, enterCall }

/// iOS needs [foreground] because it suspends the app before the action ran.
DarwinNotificationCategory messageNotificationCategory(
  L10n l10n, {
  bool foreground = false,
}) {
  final options = {if (foreground) DarwinNotificationActionOption.foreground};
  return DarwinNotificationCategory(
    'message',
    options: {DarwinNotificationCategoryOption.hiddenPreviewShowTitle},
    actions: [
      DarwinNotificationAction.text(
        FluffyChatNotificationActions.reply.name,
        l10n.reply,
        buttonTitle: l10n.reply,
        placeholder: l10n.writeAMessage,
        options: options,
      ),
      DarwinNotificationAction.plain(
        FluffyChatNotificationActions.markAsRead.name,
        l10n.markAsRead,
        options: options,
      ),
      DarwinNotificationAction.plain(
        FluffyChatNotificationActions.mute.name,
        l10n.mute,
        options: options,
      ),
    ],
  );
}
