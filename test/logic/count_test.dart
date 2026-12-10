// Instrumentele pentru teste: group, test, expect.
import 'package:flutter_test/flutter_test.dart';

import 'package:emojillion/logic/count.dart';

/// Teste pentru citirea și afișarea numărului de emoji-uri; rulează cu `flutter test`.
void main() {
  group('parseCount', () {
    test('accepts both limits', () {
      expect(parseCount('1'), 1);
      expect(parseCount('1000000'), 1000000);
    });

    test('accepts a value in range and ignores surrounding spaces', () {
      expect(parseCount(' 100 '), 100);
    });

    test('rejects empty text, zero and values over the limit', () {
      expect(parseCount(''), isNull);
      expect(parseCount('0'), isNull);
      expect(parseCount('1000001'), isNull);
    });

    test('rejects text that is not a whole number', () {
      expect(parseCount('abc'), isNull);
      expect(parseCount('-5'), isNull);
      expect(parseCount('1.5'), isNull);
      expect(parseCount('99999999999999999999999'), isNull);
    });
  });

  group('formatCount', () {
    test('leaves numbers under a thousand as they are', () {
      expect(formatCount(1), '1');
      expect(formatCount(999), '999');
    });

    test('separates groups of three digits with commas', () {
      expect(formatCount(1000), '1,000');
      expect(formatCount(12345), '12,345');
      expect(formatCount(1000000), '1,000,000');
    });
  });

  group('formatShortCount', () {
    test('shortens the quick-pick counts', () {
      expect(
        [for (final count in quickPickCounts) formatShortCount(count)],
        [
          '10',
          '100',
          '1K',
          '1M',
        ],
      );
    });

    test('keeps numbers that are not whole thousands', () {
      expect(formatShortCount(1500), '1500');
    });
  });
}
