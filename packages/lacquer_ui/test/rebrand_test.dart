// Lacquer made another brand's with the public API and Flutter's own types
// alone: round buttons and chips (StadiumBorder), rounder corners at every
// scale (RawShapeScheme) and rounded cards, dialogs, sheets and panels
// where Lacquer cuts (RoundedRectangleBorder), their strings inside them
// concentric, a 2 px field edge (BorderSide), the buttons' words
// tracked wider (TextStyle), roomier padding (EdgeInsets), a harbour's teal
// lacquer and a steel inlay. Folio's places build with nothing thrown and
// match their goldens (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Harbour: the brand.
LacquerThemeData harbour(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final base = LacquerThemeData.from(
    brightness: brightness,
    background: night ? const Color(0xFF0E1A1F) : const Color(0xFFF3F1EC),
    metal: night ? const Color(0xFF9DBFC9) : const Color(0xFF2F5966),
    lacquer: night ? const Color(0xFF1F7A8C) : const Color(0xFF155E6E),
    ornament: const LacquerOrnament(frame: LacquerFrame.plain),
  );
  LacquerStyle rounded(BorderRadius radius) => LacquerStyle(
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius)),
  );
  const round = LacquerStyle(
    shape: WidgetStatePropertyAll(StadiumBorder()),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.4)),
  );
  return base.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 8,
        medium: 16,
        large: 20,
        extraLarge: 24,
      ),
    ),
    buttonStyle: round,
    primaryButtonStyle: round,
    chipStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(StadiumBorder()),
    ),
    cardStyle: rounded(BorderRadius.circular(16)),
    panelStyle: rounded(BorderRadius.circular(16)),
    dialogStyle: rounded(BorderRadius.circular(20)),
    sheetStyle: rounded(const BorderRadius.vertical(top: Radius.circular(20))),
    textFieldStyle: LacquerStyle(
      side: WidgetStatePropertyAll(
        BorderSide(color: base.colors.accent, width: 2),
      ),
    ),
  );
}

void main() {
  setUpAll(loadLacquerFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = harbour(b);
      expect(
        theme.primaryButtonStyle?.shape?.resolve(const {}),
        isA<StadiumBorder>(),
      );
      expect(theme.textFieldStyle?.side?.resolve(const {})?.width, 2);
      expect(theme.shapeScheme.corners.small, 8);
      expect(
        theme.cardStyle?.shape?.resolve(const {}),
        isA<RoundedRectangleBorder>(),
      );
      // Outside Lacquer's own ranges, drawn as given.
      expect(
        LacquerThemeData.shapeRanges.describe(theme.shapeScheme),
        isNotEmpty,
      );
    }
  });

  testWidgets('a round button draws round', (tester) async {
    window(tester, 480, 360);
    await tester.pumpWidget(
      LacquerApp(
        debugShowCheckedModeBanner: false,
        theme: harbour(Brightness.light),
        darkTheme: harbour(Brightness.dark),
        home: LacquerScreen(
          body: Column(
            children: [
              LacquerButton.primary(onPressed: () {}, child: const Text('Add')),
              const LacquerTextField(labelText: 'Name'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final plates = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(LacquerButton),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((c) => c.painter)
        .whereType<LacquerPlatePainter>()
        .map((p) => p.plate.shape);
    expect(plates.whereType<StadiumBorder>(), isNotEmpty);
  });

  for (final place in FolioPlace.values) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${place.name}_${width.toInt()}_${brightness.name}';
        testWidgets('$name builds', (tester) async {
          // Shot at twice the pixels, for a sharp sheet on a Retina screen.
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            FolioApp(
              initialPlace: place,
              initialAppearance: brightness == Brightness.dark
                  ? FolioAppearance.dark
                  : FolioAppearance.light,
              theme: harbour,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull);
          if (_recorded) {
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/rebrand/$name.png'),
            );
          }
        });
      }
    }
  }
}
