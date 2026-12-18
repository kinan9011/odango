// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

extension UserIdName on UserId {
  /// SDK 20 returns an empty localpart for an id like `@:server`.
  String get localpartOrId => localpart.isEmpty ? value : localpart;
}
