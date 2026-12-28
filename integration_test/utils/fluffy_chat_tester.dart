// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:odango/main.dart' as app;
import 'package:odango/utils/custom_http_client.dart';
import 'package:odango/widgets/fluffy_chat_app.dart';
import 'package:odango/widgets/matrix.dart';

extension type FluffyChatTester(WidgetTester tester) {
  static int _printCounter = 1;

  void _print(String message) {
    debugPrint(
      '[INTEGRATION TEST] ${DateTime.now().toIso8601String()} | Step ${_printCounter++} -  $message',
    );
  }

  /// A finder describes itself by walking the tree, which throws while an
  /// element is leaving it.
  String _describe(Object object) {
    try {
      return '$object';
    } catch (_) {
      return object.runtimeType.toString();
    }
  }

  Future<bool> isVisible(
    Object object, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        return false;
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    return true;
  }

  Future<void> waitFor(
    Object object, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    _print('👀 Waiting for "${_describe(object)}" (${timeout.inSeconds}s)');
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        throw Exception('⏱️ Timed out waiting for "${object.describe()}"!');
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> waitUntilGone(
    Object object, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    _print(
      '👻 Waiting until "${object.describe()}" is gone (${timeout.inSeconds}s)',
    );
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isNotEmpty) {
      if (DateTime.now().isAfter(end)) {
        throw Exception(
          '⏱️ Timed out waiting for "${object.describe()}" to disappear!',
        );
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> waitForGone(
    Object object, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    _print(
      '👀 Waiting for "${_describe(object)}" to disappear (${timeout.inSeconds}s)',
    );
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isNotEmpty) {
      if (DateTime.now().isAfter(end)) {
        throw Exception(
          '⏱️ "$object" is still there after ${timeout.inSeconds}s!',
        );
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<Finder> _ensureVisible(Object object, {int? index}) async {
    var finder = object.toFinder();
    if (finder.evaluate().isEmpty) await waitFor(object);

    if (index == null && finder.evaluate().length > 1) {
      // A page that is leaving is still under the new one for a moment.
      final end = DateTime.now().add(const Duration(seconds: 5));
      while (finder.evaluate().length > 1 && DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    if (finder.evaluate().length > 1) {
      if (index == null) {
        throw Exception(
          '⚠️ Found ${finder.evaluate().length} "${object.describe()}" objects. Please specify an index!',
        );
      }
      if (finder.evaluate().length <= index) {
        throw Exception(
          '⚠️ Found ${finder.evaluate().length} "${object.describe()}" objects. So index $index does not exist!',
        );
      }
      finder = finder.at(index);
    }

    // Page transitions and dialog barriers swallow gestures until they are
    // gone. A row in a list is scrolled clear of the bars by _clearOfOverlays.
    if (finder.hitTestable().evaluate().isEmpty &&
        Scrollable.maybeOf(finder.evaluate().first) == null) {
      await waitFor(finder.hitTestable());
    }
    return finder;
  }

  Future<void> wait([Duration duration = const Duration(seconds: 1)]) =>
      Future.delayed(duration);

  /// The list scrolls under the floating bottom bar and the glass header: a
  /// row near an edge would take the tap on the bar. Scroll it to the middle.
  Future<void> _clearOfOverlays(Finder finder) async {
    if (finder.hitTestable().evaluate().isNotEmpty) return;
    final element = finder.evaluate().first;
    if (Scrollable.maybeOf(element) == null) return;
    await Scrollable.ensureVisible(element, alignment: 0.5);
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(
    Object object, {
    int? index,
    bool pumpAndSettle = true,
  }) async {
    final finder = await _ensureVisible(object, index: index);
    await _clearOfOverlays(finder);

    _print('👆 Tapping on "${_describe(object)}"');
    await tester.tap(finder);
    if (pumpAndSettle) await tester.pumpAndSettle();
  }

  /// Opening a menu or sheet on a long press makes the Navigator cancel the
  /// pressed pointer. The live binding drops that cancel unless device events
  /// propagate, which leaves the pressed widget's recognizers stuck on the old
  /// pointer (every later tap or long press on it is dead). A phone delivers
  /// the cancel, so let it through here.
  Future<void> longPressOn(Object object, {int? index}) async {
    final finder = await _ensureVisible(object, index: index);

    _print('👆 Long pressing on "${_describe(object)}"');
    final binding = tester.binding;
    binding.shouldPropagateDevicePointerEvents = true;
    try {
      await tester.longPress(finder);
      await tester.pumpAndSettle();
    } finally {
      binding.shouldPropagateDevicePointerEvents = false;
    }
  }

  Future<void> goBack() => tapOn(find.byTooltip('Back'));

  Future<void> enterText(
    Object object,
    String text, {
    int? index,
    bool pumpAndSettle = true,
  }) async {
    final finder = await _ensureVisible(object, index: index);

    _print('⌨️ Enter "$text" into "${_describe(object)}"');
    await tester.enterText(finder, text);
    FocusManager.instance.primaryFocus?.unfocus();
    // Otherwise the next enterText into the same field won't reconnect the keyboard:
    tester.binding.focusedEditable = null;
    if (pumpAndSettle) await tester.pumpAndSettle();
  }

  Future<void> scrollUntilVisible(
    Object object, {
    int? index,
    Object? scrollable,
  }) async {
    _print('📜 Scrolling to "${_describe(object)}"');
    await tester.scrollUntilVisible(
      object.toFinder(),
      500.0,
      scrollable: scrollable?.toFinder() ?? find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }
}

extension on Object {
  String describe() => switch (this) {
    final Finder finder => finder.describeMatch(Plurality.one),
    _ => toString(),
  };

  Finder toFinder() => switch (this) {
    final Finder finder => finder,
    final String string => find.text(string),
    final Key key => find.byKey(key),
    final IconData icon => find.byIcon(icon),
    final Type type => find.byType(type),
    final Widget widget => find.byWidget(widget),
    _ => throw Exception('Unsupported finder type: $runtimeType'),
  };
}

extension StartTest on WidgetTester {
  Future<FluffyChatTester> startFluffyChatTest() async {
    // The test binding resets the lifecycle state for every test, but the app
    // only sends read markers while it is resumed.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    // The router is static and keeps the page the flow before ended on.
    FluffyChatApp.router.go('/');
    final flutterTestOnError = FlutterError.onError;
    app.main(['integration_test']);
    // The app forwards Flutter errors to its zone, which makes flutter_test
    // hang after a failed test instead of reporting it:
    FlutterError.onError = flutterTestOnError;
    final tester = FluffyChatTester(this);
    await tester.waitFor(Matrix);
    final clients = state<MatrixState>(find.byType(Matrix)).widget.clients;
    // Every flow starts a new app with new clients. A client that outlives its
    // flow keeps syncing, and sqflite shares one database handle per path, so
    // the next flow's clients lose their database when it is closed. A passing
    // test unmounts the tree before the tear-down runs: the clients are kept
    // from here, not looked up in the tree.
    addTearDown(() async {
      for (final client in clients.toList()) {
        unawaited(CustomHttpClient.close(client));
        try {
          await client.dispose().timeout(const Duration(seconds: 30));
        } catch (_) {}
      }
    });

    return tester;
  }
}
