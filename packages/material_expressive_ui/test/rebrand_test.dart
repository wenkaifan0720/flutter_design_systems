// Material Expressive made another brand's with the public API alone: a
// harbour-teal seed in the rainbow variant, notched (ticket-stub) corners
// with pills capped at a 12 px round, Jost lettering with semibold titles, outlines
// half as heavy again and lighter shadows. Its everyday screens build with
// nothing thrown and match their goldens (goldens/rebrand), the rebrand
// sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../example/lib/gallery.dart';
import '../example/lib/kit_gallery/trip.dart';
import 'gallery_support.dart' show loadExpressiveFonts, settle;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Harbour: the brand.
ExpressiveThemeData harbour(Brightness brightness) {
  final base = ExpressiveThemeData.from(
    seed: const Color(0xFF006A6A),
    brightness: brightness,
    variant: ExpressiveSchemeVariant.rainbow,
  );
  return base.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.notch,
        extraSmall: 4,
        small: 6,
        medium: 10,
        large: 14,
        extraLarge: 20,
        fullMaxRadius: 12,
      ),
      stroke: 1.5,
      depth: .6,
    ),
    type: base.type.copyWith(
      display: ExpressiveTextTheme.jost,
      text: ExpressiveTextTheme.jost,
      overrides: const {
        ExpressiveTextRole.title: TextStyle(fontWeight: FontWeight.w600),
      },
    ),
  );
}

const _screens = <(String, String)>[
  ('home', TripScreens.home),
  ('plan', TripScreens.plan),
  ('tabs', 'everyday-tabs'),
  ('preferences', TripScreens.preferences),
];

void main() {
  setUpAll(loadExpressiveFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = harbour(b);
      expect(theme.brightness, b);
      expect(theme.shapes.medium.style, RawCornerStyle.notch);
      // An inward cut leaves pills and circles round.
      expect(theme.shapes.full.style, RawCornerStyle.round);
      expect(theme.lineWidth(1), 1.5);
      expect(theme.elevation.depth, .6);
      expect(theme.type.display, ExpressiveTextTheme.jost);
      expect(theme.type.titleMedium.fontWeight, FontWeight.w600);
    }
  });

  for (final (id, page) in _screens) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          '$id at ${width.toInt()} by ${brightness.name} builds',
          (tester) async {
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              GalleryApp(
                initialPage: page,
                initialBrightness: brightness,
                theme: harbour,
              ),
            );
            await settle(tester);
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/rebrand/$name.png'),
            );
          },
          tags: const ['goldens'],
          skip: !_recorded,
        );
      }
    }
  }
}
