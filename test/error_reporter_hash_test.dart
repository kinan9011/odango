// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:odango/utils/error_reporter.dart';

(Object, StackTrace) _thrownAt(int site) {
  try {
    switch (site) {
      case 0:
        throw StateError('boom');
      default:
        throw ArgumentError('boom');
    }
  } catch (e, s) {
    return (e, s);
  }
}

void main() {
  group('errorHash', () {
    test('the same error thrown twice has the same hash', () {
      final [first, second] = [for (var i = 0; i < 2; i++) _thrownAt(0)];
      expect(identical(first.$2, second.$2), isFalse);
      expect(
        ErrorReporter.errorHash(first.$1, first.$2),
        ErrorReporter.errorHash(second.$1, second.$2),
      );
    });

    test('a different error has a different hash', () {
      final a = _thrownAt(0);
      final b = _thrownAt(1);
      expect(
        ErrorReporter.errorHash(a.$1, a.$2),
        isNot(ErrorReporter.errorHash(b.$1, b.$2)),
      );
    });

    test('the same trace with another error type has another hash', () {
      final trace = _thrownAt(0).$2;
      expect(
        ErrorReporter.errorHash(StateError('x'), trace),
        isNot(ErrorReporter.errorHash(ArgumentError('x'), trace)),
      );
    });

    test('release traces that differ only in their addresses match', () {
      StackTrace release(String abs, String pc) => StackTrace.fromString('''
*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
pid: 1, tid: 2, name 1.ui
    pc 0x$pc fp 0x7ffc0 virt 0x1
#00 abs $abs virt 00000000003c1f3b _kDartIsolateSnapshotInstructions+0x1a2
#01 abs ${abs}ab virt 00000000003c2000 foo.dart:12
''');
      final error = StateError('x');
      expect(
        ErrorReporter.errorHash(
          error,
          release('000000723d8ebf3b', '723d8ebf3b'),
        ),
        ErrorReporter.errorHash(
          error,
          release('000000113a2c0f3b', '113a2c0f3b'),
        ),
      );
    });

    test('without a trace the error text is used', () {
      expect(
        ErrorReporter.errorHash(StateError('a'), null),
        ErrorReporter.errorHash(StateError('a'), null),
      );
      expect(
        ErrorReporter.errorHash(StateError('a'), null),
        isNot(ErrorReporter.errorHash(StateError('b'), null)),
      );
    });
  });

  group('withKnownHash', () {
    test('the list never exceeds the cap and drops the oldest', () {
      var known = <String>[];
      for (var i = 0; i < ErrorReporter.maxKnownErrorHashes + 10; i++) {
        known = ErrorReporter.withKnownHash(known, '$i');
        expect(known.length, lessThanOrEqualTo(50));
      }
      expect(known.length, ErrorReporter.maxKnownErrorHashes);
      expect(known.first, '10');
      expect(known.last, '59');
    });
  });
}
