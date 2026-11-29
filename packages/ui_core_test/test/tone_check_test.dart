// The check a package's tests run on its colours: status tones apart in each
// palette, by day and by night.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  group('DesignToneCheck', () {
    List<String> tones(
      String palette,
      Brightness brightness,
      Map<String, Color> tones,
    ) => const DesignToneCheck(look: 'Appliance').check([
      DesignToneSet(palette: palette, brightness: brightness, tones: tones),
    ]).problems;

    test(
      "appliance's Mint by day: its signal and its ready lamp both green",
      () {
        expect(
          tones('Mint', Brightness.light, const {
            'signal': Color(0xFF1F8A70),
            'ready': Color(0xFF2E8540),
            'danger': Color(0xFFB3261E),
          }),
          [
            'Mint by day: signal (#1F8A70) and ready (#2E8540) are 23 apart (at least 24)',
          ],
        );
      },
    );

    test('a brown success beside an amber warning, and two greys', () {
      expect(
        tones('Copper', Brightness.dark, const {
          'success': Color(0xFF8B5A2B),
          'warning': Color(0xFFB7791F),
          'info': Color(0xFF64748B),
          'neutral': Color(0xFF6B7280),
        }),
        [
          'Copper by night: success (#8B5A2B) and warning (#B7791F) are 19 apart (at least 24)',
          'Copper by night: info (#64748B) and neutral (#6B7280) are 7 apart (at least 24)',
        ],
      );
    });

    test("an error red beside an orange, and a lamp's day and night, pass", () {
      expect(
        tones('Warm', Brightness.light, const {
          'danger': Color(0xFFB3261E),
          'warning': Color(0xFFE8590C),
          'success': Color(0xFF2E8540),
          'info': Color(0xFF2563EB),
          'neutral': Color(0xFF6B7280),
        }),
        isEmpty,
      );
      expect(
        tones('Mint', Brightness.dark, const {
          'signal': Color(0xFF1F8A70),
          'ready': Color(0xFF63C77A),
        }),
        isEmpty,
      );
    });

    test('distance reads tone and chroma along the hue as one line', () {
      const white = Color(0xFFFFFFFF);
      const black = Color(0xFF000000);
      expect(
        DesignToneCheck.distance(white, black),
        moreOrLessEquals(100, epsilon: 0.5),
      );
      expect(DesignToneCheck.distance(white, white), 0);
    });
  });

  // ui_core_test 0.7.0: the packaging checks (docs, README, example
  // dependencies) are the family's policy, not what is wrong in any design,
  // and live in the review package. Read from the source tree this library is
  // built from: in drip's design kit the review's files sit under
  // checks/review/, which ui_core_test's export leaves out.
  test('the packaging checks are not among the checks', () {
    final declared = <String>[
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.uri.pathSegments.contains('review'))
          for (final m in RegExp(
            r'^class (Design(?:Docs|Readme|ExampleDeps)Check)\b',
            multiLine: true,
          ).allMatches(f.readAsStringSync()))
            '${f.uri.pathSegments.last}: ${m[1]}',
    ];
    expect(declared, isEmpty);
  });
}
