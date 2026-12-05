// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
// SPDX-FileCopyrightText: 2026-Present Odango contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

/// A memo table that forgets the entry used longest ago once it holds more
/// than [maxEntries].
class LruCache<K extends Object, V extends Object> {
  LruCache(this.maxEntries) : assert(maxEntries > 0);

  final int maxEntries;
  final _entries = <K, V>{};

  int get length => _entries.length;

  V putIfAbsent(K key, V Function() create) {
    final cached = _entries.remove(key);
    if (cached != null) return _entries[key] = cached;
    final created = create();
    _entries[key] = created;
    if (_entries.length > maxEntries) _entries.remove(_entries.keys.first);
    return created;
  }
}
