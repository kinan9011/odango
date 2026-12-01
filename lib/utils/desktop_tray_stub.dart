// SPDX-FileCopyrightText: 2026 Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// tray_manager needs dart:ffi, which the web build does not have.
Future<void> initDesktopTray(List<String> args) => Future.value();

Future<void> setStartAtLogin(bool enabled) => Future.value();

Future<void> showDesktopWindow() => Future.value();
