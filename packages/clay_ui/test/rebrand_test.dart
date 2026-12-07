// Clay made another brand's with the public API alone: a teal key, square
// corners on its keys, a glaze, shadows in a deep teal, light from the top
// and a hairline round every piece. Its everyday screens build with nothing
// thrown, and match their goldens (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/steady/steady.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : clayRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const _teal = Color(0xFF00897B);

/// Tide: the brand.
ClayThemeData tide(Brightness brightness) {
  final base = ClayThemeData.from(accent: _teal, brightness: brightness);
  final square = WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  );
  return base.copyWith(
    sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 0.5),
    shadowTint: const ClayShadowTint.color(Color(0xFF004D44)),
    light: ClayLight.top,
    edge: BorderSide(color: base.colors.backgroundShade.withValues(alpha: 0.3)),
    filledButtonStyle: ClayStyle(shape: square),
    buttonStyle: ClayStyle(shape: square),
  );
}

const _screens = <(String, SteadyPlace, SteadyScene?)>[
  ('overview', SteadyPlace.overview, null),
  ('today', SteadyPlace.today, null),
  ('habit', SteadyPlace.habits, SteadyScene.habit),
  ('settings', SteadyPlace.settings, null),
];

void main() {
  setUpAll(_loadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = tide(b);
      expect(theme.colors.accent, _teal);
      expect(theme.sheen.kind, ClaySheenKind.gloss);
      expect(theme.shadowTint, const ClayShadowTint.color(Color(0xFF004D44)));
      expect(theme.light, ClayLight.top);
      expect(theme.edge.width, 1);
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
            SteadyApp(
              initialPlace: place,
              initialScene: scene,
              initialAppearance: brightness == Brightness.dark
                  ? SteadyAppearance.dark
                  : SteadyAppearance.light,
              theme: tide,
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
