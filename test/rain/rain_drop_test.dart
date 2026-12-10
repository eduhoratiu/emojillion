// Biblioteca de matematică din Dart; de aici folosim Random.
import 'dart:math';

// Size, dimensiunea suprafeței pe care plouă.
import 'package:flutter/painting.dart';

// Instrumentele pentru teste: group, test, expect.
import 'package:flutter_test/flutter_test.dart';

import 'package:emojillion/rain/rain_drop.dart';

/// Teste pentru mișcarea unei picături; rulează cu `flutter test`.
void main() {
  const area = Size(400, 800);

  test('advance moves and rotates the drop by speed times time', () {
    final drop = RainDrop(x: 10, y: 0, angle: 0, size: 32, speed: 200, spin: 1);

    drop.advance(0.5);

    expect(drop.x, 10);
    expect(drop.y, 100);
    expect(drop.angle, 0.5);
  });

  test('isBelow is true only once the whole drop has left the bottom', () {
    final drop = RainDrop(x: 0, y: 800, angle: 0, size: 32, speed: 0, spin: 0);
    expect(drop.isBelow(area.height), isFalse);

    drop.y = 817;
    expect(drop.isBelow(area.height), isTrue);
  });

  test('a random drop starts above the screen, inside its width', () {
    // Un Random cu seed dă mereu aceleași numere, ca testul să fie la fel la fiecare rulare.
    final random = Random(1);

    for (var i = 0; i < 100; i++) {
      final drop = RainDrop.random(random, area, spread: 1);

      expect(drop.y, lessThan(0));
      expect(drop.y, greaterThanOrEqualTo(-area.height - drop.size));
      expect(drop.x, inInclusiveRange(0, area.width));
      expect(dropSizes, contains(drop.size));
      expect(drop.speed, greaterThan(0));
    }
  });
}
