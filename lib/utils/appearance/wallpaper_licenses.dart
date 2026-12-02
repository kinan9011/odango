// SPDX-FileCopyrightText: 2026 Odango Contributors
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerWallpaperLicenses() => LicenseRegistry.addLicense(() async* {
  final notice = await rootBundle.loadString(
    'assets/wallpapers/telegram/NOTICE.txt',
  );
  final license = await rootBundle.loadString(
    'assets/wallpapers/telegram/LICENSE.txt',
  );
  yield LicenseEntryWithLineBreaks([
    'Telegram wallpapers',
  ], '$notice\n$license');
});
