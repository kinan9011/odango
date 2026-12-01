// SPDX-FileCopyrightText: 2026 Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:io';
import 'dart:ui';

import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/utils/platform_infos.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

const _hiddenArg = '--hidden';

// Native handles are freed when these objects are collected.
final _keepAlive = <Object>[];

/// Desktop apps have no remote push, so closing the window hides it to the
/// tray and the running process keeps delivering notifications.
Future<void> initDesktopTray(List<String> args) async {
  if (!PlatformInfos.isLinux && !PlatformInfos.isWindows) return;
  await windowManager.ensureInitialized();
  await windowManager.setPreventClose(true);
  windowManager.addListener(_CloseToTray());

  final l10n = await lookupL10n(PlatformDispatcher.instance.locale);
  final trayIcon = TrayIcon.create()!;
  trayIcon.icon = ImageAsset.fromAsset(
    PlatformInfos.isWindows
        ? 'assets/logo/mini/app_icon.ico'
        : 'assets/logo/mini/logo_mini.png',
  );
  trayIcon.setTooltip(AppSettings.applicationName.value);

  final show = MenuItem.createWithLabelAndType(
    l10n.trayShow,
    MenuItemType.normal,
  )!;
  show.addListener((event) {
    if (event is MenuItemClickedEvent) showDesktopWindow();
  });
  final quit = MenuItem.createWithLabelAndType(
    l10n.trayQuit,
    MenuItemType.normal,
  )!;
  quit.addListener((event) async {
    if (event is! MenuItemClickedEvent) return;
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
  });
  final menu = Menu.create()!;
  menu.addItem(show);
  menu.addItem(quit);
  trayIcon.setContextMenu(menu);
  // nativeapi on Linux ignores the StatusNotifierItem Activate call and only
  // exports the menu to the shell for the clicked trigger.
  trayIcon.setContextMenuTrigger(
    PlatformInfos.isLinux
        ? ContextMenuTrigger.clicked
        : ContextMenuTrigger.rightClicked,
  );
  trayIcon.addListener((event) {
    if (event is TrayIconClickedEvent) showDesktopWindow();
  });
  trayIcon.setVisible(true);
  _keepAlive.addAll([trayIcon, menu, show, quit]);

  if (args.contains(_hiddenArg)) await windowManager.hide();
}

Future<void> showDesktopWindow() async {
  if (!PlatformInfos.isLinux && !PlatformInfos.isWindows) return;
  await windowManager.show();
  await windowManager.focus();
  if (!PlatformInfos.isLinux) return;
  // Workaround: after a GTK hide and show Flutter paints nothing until the
  // window size changes.
  final size = await windowManager.getSize();
  await windowManager.setSize(Size(size.width + 1, size.height));
  await windowManager.setSize(size);
}

class _CloseToTray with WindowListener {
  @override
  void onWindowClose() => windowManager.hide();
}

File get _autostartFile {
  final env = Platform.environment;
  final config = env['XDG_CONFIG_HOME'] ?? '${env['HOME']}/.config';
  return File('$config/autostart/odango.desktop');
}

Future<void> setStartAtLogin(bool enabled) async {
  final file = _autostartFile;
  if (!enabled) {
    if (file.existsSync()) await file.delete();
    return;
  }
  final snap = Platform.environment['SNAP_NAME'];
  final exec = snap != null ? 'snap run $snap' : Platform.resolvedExecutable;
  await file.create(recursive: true);
  await file.writeAsString(
    '[Desktop Entry]\n'
    'Type=Application\n'
    'Name=${AppSettings.applicationName.value}\n'
    'Exec=$exec $_hiddenArg\n',
  );
}
