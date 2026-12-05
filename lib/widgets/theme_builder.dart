// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/config/themes.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, ThemeMode themeMode) builder;

  final String themeModeSettingsKey;

  const ThemeBuilder({
    required this.builder,
    this.themeModeSettingsKey = 'theme_mode',
    super.key,
  });

  @override
  State<ThemeBuilder> createState() => ThemeController();
}

class ThemeController extends State<ThemeBuilder> with WidgetsBindingObserver {
  SharedPreferences? _sharedPreferences;
  ThemeMode? _themeMode;

  static final _rebuildOn = [
    AppSettings.pureBlackDark,
    AppSettings.followSystemAccent,
  ];

  ThemeMode get themeMode => _themeMode ?? ThemeMode.system;

  static ThemeController of(BuildContext context) =>
      Provider.of<ThemeController>(context, listen: false);

  Future<void> _loadData(_) async {
    final preferences = _sharedPreferences ??=
        await SharedPreferences.getInstance();

    final rawThemeMode = preferences.getString(widget.themeModeSettingsKey);

    setState(() {
      _themeMode = ThemeMode.values.singleWhereOrNull(
        (value) => value.name == rawThemeMode,
      );
    });
  }

  Future<void> setThemeMode(ThemeMode newThemeMode) async {
    final preferences = _sharedPreferences ??=
        await SharedPreferences.getInstance();
    await preferences.setString(widget.themeModeSettingsKey, newThemeMode.name);
    setState(() {
      _themeMode = newThemeMode;
    });
  }

  Future<void> setAccentHue(int? hue) async {
    if (hue == null) {
      await AppSettings.store.remove(AppSettings.accentHue.key);
      AppSettings.accentHue.notifyRemoved();
      setState(() {});
      return;
    }
    await AppSettings.accentHue.setItem(hue % 360);
    setState(() {});
  }

  Future<Color?> _readSystemAccent() async {
    try {
      final palette = await DynamicColorPlugin.getCorePalette();
      if (palette != null) return palette.toColorScheme().primary;
      return await DynamicColorPlugin.getAccentColor();
    } on PlatformException {
      return null;
    }
  }

  Future<void> _refreshSystemAccent() async {
    final accent = await _readSystemAccent();
    if (!mounted || accent == FluffyThemes.systemAccent) return;
    setState(() => FluffyThemes.systemAccent = accent);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refreshSystemAccent());
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback(_loadData);
    WidgetsBinding.instance.addObserver(this);
    for (final setting in _rebuildOn) {
      setting.listenable.addListener(_rebuild);
    }
    unawaited(_refreshSystemAccent());
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final setting in _rebuildOn) {
      setting.listenable.removeListener(_rebuild);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (_) => this,
      child: widget.builder(context, themeMode),
    );
  }
}
