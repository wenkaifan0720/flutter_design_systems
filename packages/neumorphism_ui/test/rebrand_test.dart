// Neumorphism made another brand's with the public API alone: a harbour blue on a sea-grey wall, capsule keys and
// chips, 14 px fields and controls, a softer and wider light, and the brand's own glyph for More. Its everyday screens
// build with nothing thrown at a phone's width and a desk's, by day and by night, and match their goldens
// (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../example/lib/gallery.dart';
import '../example/lib/kit_gallery/hearth.dart' show HearthStart;
import 'gallery_support.dart' show loadBundledFonts, settle;
import 'support.dart' show loadNeumorphicFonts;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Harbor: the brand.
NeumorphicThemeData harbor(Brightness brightness) {
  final base = NeumorphicThemeData.from(
    background: const Color(0xFFDCE3E8),
    pigment: const Color(0xFF1F4E79),
    brightness: brightness,
  );
  const capsule = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicStadiumBorder()),
  );
  return base.copyWith(
    shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
      corners: NeumorphicThemeData.defaultShapeScheme.corners.copyWith(
        medium: 14,
        large: 24,
        extraLarge: 24,
      ),
    ),
    relief: base.relief.copyWith(intensity: .9, blur: 1.25),
    glyphs: NeumorphicThemeData.lucide.merge(
      const RawGlyphs.icons({RawGlyph.more: NeumorphicGlyphs.ellipsisVertical}),
    ),
    buttonStyle: capsule,
    filledButtonStyle: capsule,
    chipStyle: capsule,
  );
}

const _screens = <(String, String, HearthStart)>[
  ('home', 'home', HearthStart()),
  ('devices', 'list', HearthStart(search: 'lamp')),
  ('checkout', 'checkout', HearthStart()),
  ('account', 'form', HearthStart(email: 'alex.morgan@hearth')),
  ('settings', 'settings', HearthStart()),
];

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = harbor(b);
      expect(theme.colors.dark, b == Brightness.dark);
      expect(theme.shapeScheme.corners.medium, 14);
      expect(theme.relief.intensity, .9);
      expect(theme.relief.light, AlignmentDirectional.topStart);
      expect(
        theme.buttonStyle?.shape?.resolve(const {}),
        const NeumorphicStadiumBorder(),
      );
      expect(
        theme.glyphs,
        NeumorphicThemeData.lucide.merge(
          const RawGlyphs.icons({
            RawGlyph.more: NeumorphicGlyphs.ellipsisVertical,
          }),
        ),
      );
    }
  });

  for (final (id, page, start) in _screens) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${id}_${width.toInt()}_${brightness.name}';
        Future<void> pump(WidgetTester tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            GalleryApp(
              initialPage: page,
              initialBrightness: brightness,
              initialStart: start,
              theme: harbor,
            ),
          );
          await settle(tester);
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
              find.byType(GalleryApp),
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
