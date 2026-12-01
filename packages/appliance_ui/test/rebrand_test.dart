// Appliance made another brand's with the public API alone: a navy signal
// on a sea-grey plastic, bevelled corners on every moulded part, a ribbed
// housing, square lamps, a hairline round every plain key, a flatter filled
// key casting its own shadow. Its everyday screens build with nothing
// thrown, and match their goldens (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/larder/larder.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : applianceRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const _navy = Color(0xFF1D4E89);

/// Harbour: the brand.
ApplianceThemeData harbour(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final base = ApplianceThemeData.from(
    brightness: brightness,
    finish: const Color(0xFFD8E2EC),
    signal: night ? const Color(0xFF5B8FD6) : _navy,
  );
  final scheme = base.shapeScheme;
  return base.copyWith(
    shapeScheme: scheme.copyWith(
      corners: scheme.corners.copyWith(style: RawCornerStyle.bevel),
    ),
    texture: const ApplianceTexture(
      kind: ApplianceTextureKind.ribbed,
      strength: 0.6,
    ),
    lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
    buttonStyle: ApplianceButton.styleFrom(
      side: BorderSide(color: base.colors.print.withValues(alpha: 0.3)),
    ),
    filledButtonStyle: ApplianceButton.styleFrom(
      depth: 0.4,
      shadows: [
        BoxShadow(
          color: base.colors.shade.withValues(alpha: night ? 0.5 : 0.25),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
      ],
    ),
  );
}

const _screens = <(String, LarderPlace, LarderScene?)>[
  ('overview', LarderPlace.overview, null),
  ('shop', LarderPlace.shop, null),
  ('checkout', LarderPlace.basket, LarderScene.checkout),
  ('settings', LarderPlace.settings, null),
];

void main() {
  setUpAll(_loadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = harbour(b);
      expect(
        theme.colors.signal,
        b == Brightness.dark ? const Color(0xFF5B8FD6) : _navy,
      );
      expect(theme.shapeScheme.corners.style, RawCornerStyle.bevel);
      expect(theme.texture.kind, ApplianceTextureKind.ribbed);
      expect(theme.lamp.form, ApplianceLampForm.square);
      expect(theme.copyWith(), theme);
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
            LarderApp(
              initialPlace: place,
              initialScene: scene,
              initialAppearance: brightness == Brightness.dark
                  ? LarderAppearance.dark
                  : LarderAppearance.light,
              theme: harbour,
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
