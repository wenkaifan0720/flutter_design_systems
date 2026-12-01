// Brutal made another brand's with the public API alone: rounded corners,
// pill buttons, a teal signal, words as written and a hatched shadow in the
// pink block. Its everyday screens build with nothing thrown, and match
// their goldens (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/admit/admit.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : brutalRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Round Brutal: the brand.
BrutalThemeData roundBrutal(Brightness brightness) {
  final base = BrutalThemeData.from(
    signal: const Color(0xFF00897B),
    brightness: brightness,
  );
  const pill = BrutalStyle(shape: WidgetStatePropertyAll(StadiumBorder()));
  return base.copyWith(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: BrutalShadow(
      offset: const Offset(5, 5),
      color: base.colors.pink,
      fill: BrutalShadowFill.hatched,
    ),
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    textFieldStyle: BrutalStyle(
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

const _screens = <(String, AdmitPlace, AdmitScene?)>[
  ('events', AdmitPlace.events, null),
  ('event', AdmitPlace.events, AdmitScene.event),
  ('checkout', AdmitPlace.events, AdmitScene.checkout),
  ('settings', AdmitPlace.settings, null),
];

void main() {
  setUpAll(_loadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = roundBrutal(b);
      expect(theme.colors.signal, const Color(0xFF00897B));
      expect(theme.colors.onSignal, BrutalColors.wordsOn(theme.colors.signal));
      expect(theme.shape, isA<RoundedRectangleBorder>());
      expect(theme.shadow.fill, BrutalShadowFill.hatched);
      expect(theme.shadow.color, theme.colors.pink);
      expect(theme.lettering, BrutalLettering.asWritten);
    }
  });

  for (final (id, place, scene) in _screens) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${id}_${width.toInt()}_${brightness.name}';
        Future<void> pump(WidgetTester tester) async {
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            AdmitApp(
              initialPlace: place,
              initialScene: scene,
              initialAppearance: brightness == Brightness.dark
                  ? AdmitAppearance.dark
                  : AdmitAppearance.light,
              theme: roundBrutal,
            ),
          );
          await tester.pumpAndSettle();
        }

        testWidgets('$id at ${width.toInt()} by ${brightness.name} builds', (
          tester,
        ) async {
          await pump(tester);
          expect(tester.takeException(), isNull);
        });

        testWidgets(
          '$id at ${width.toInt()} by ${brightness.name} matches its golden',
          (tester) async {
            await pump(tester);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/rebrand/$name.png'),
            );
          },
          skip: !_recorded,
          tags: const ['goldens'],
        );
      }
    }
  }
}
