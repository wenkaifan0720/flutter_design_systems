// The tests' CIEDE2000 (ciede2000.dart) gives the reference differences of
// Sharma, Wu and Dalal's test data, and sRGB's red and white their CIELAB.
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ciede2000.dart';

void main() {
  test('CIEDE2000 matches the reference pairs', () {
    const pairs = [
      ((50.0, 2.6772, -79.7751), (50.0, 0.0, -82.7485), 2.0425),
      ((50.0, 3.1571, -77.2803), (50.0, 0.0, -82.7485), 2.8615),
      ((50.0, 0.0, 0.0), (50.0, -1.0, 2.0), 2.3669),
      ((50.0, 2.49, -0.001), (50.0, -2.49, 0.0009), 7.1792),
      ((50.0, 2.5, 0.0), (73.0, 25.0, -18.0), 27.1492),
      ((50.0, 2.5, 0.0), (61.0, -5.0, 29.0), 22.8977),
      ((50.0, 2.5, 0.0), (56.0, -27.0, -3.0), 31.9030),
      ((50.0, 2.5, 0.0), (58.0, 24.0, 15.0), 19.4535),
      ((60.2574, -34.0099, 36.2677), (60.4626, -34.1751, 39.4387), 1.2644),
      ((22.7233, 20.0904, -46.694), (23.0331, 14.973, -42.5619), 2.0373),
    ];
    for (final (p, q, expected) in pairs) {
      expect(deltaE2000Lab(p, q), moreOrLessEquals(expected, epsilon: 1e-4));
      expect(deltaE2000Lab(q, p), moreOrLessEquals(expected, epsilon: 1e-4));
    }
  });

  test('sRGB red and white in CIELAB', () {
    final (l, a, b) = labOf(const Color(0xFFFF0000));
    expect(l, moreOrLessEquals(53.2408, epsilon: 1e-3));
    expect(a, moreOrLessEquals(80.0925, epsilon: 1e-3));
    expect(b, moreOrLessEquals(67.2032, epsilon: 1e-3));
    expect(
      labOf(const Color(0xFFFFFFFF)).$1,
      moreOrLessEquals(100, epsilon: 1e-3),
    );
  });
}
