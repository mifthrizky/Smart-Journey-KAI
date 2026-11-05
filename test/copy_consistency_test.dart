import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('operational copy does not regress to unintended English labels', () {
    const bannedOperationalCopy = <String>[
      "'On Schedule'",
      "'Close achievement'",
      "'Close station guide'",
      "'Back to Jelajah Nusantara'",
      "'Game Paused'",
      "'Run Complete'",
      "'Send message'",
      "'Arrival reminder is on'",
    ];

    final dartSources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in dartSources) {
      final source = file.readAsStringSync();
      for (final phrase in bannedOperationalCopy) {
        expect(
          source,
          isNot(contains(phrase)),
          reason: '${file.path} masih memakai copy operasional $phrase',
        );
      }
    }
  });
}
