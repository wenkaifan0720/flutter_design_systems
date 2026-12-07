// Keycap made another brand's with the public API and Flutter's own types
// alone: round keys and chips (StadiumBorder), a squarer scale of corners
// (RawShapeScheme), a 2 px field edge (BorderSide), the keys' words tracked
// wider (TextStyle), roomier padding (EdgeInsets) and a deep green key.
// Jotter's places build with nothing thrown and match their goldens
// (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/kit_gallery/jotter/jotter.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Fern: the brand.
KeycapThemeData fern(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final base = KeycapThemeData.from(
    brightness: brightness,
    accent: night ? const Color(0xFF7FD6A4) : const Color(0xFF1E6B47),
    alpha: const Color(0xFFEFF3EC),
  );
  const round = KeycapStyle(
    shape: WidgetStatePropertyAll(StadiumBorder()),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 22)),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  );
  return base.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 3,
        small: 4,
        medium: 6,
        large: 8,
        extraLarge: 8,
      ),
    ),
    buttonStyle: round,
    accentButtonStyle: round,
    modifierButtonStyle: round,
    tagStyle: const KeycapStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
    textFieldStyle: KeycapStyle(
      side: WidgetStatePropertyAll(
        BorderSide(color: base.colors.accentText, width: 2),
      ),
    ),
  );
}

void main() {
  setUpAll(keycapLoadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = fern(b);
      expect(theme.buttonStyle?.shape?.resolve(const {}), isA<StadiumBorder>());
      expect(theme.textFieldStyle?.side?.resolve(const {})?.width, 2);
      expect(theme.shapeScheme.corners.small, 4);
    }
  });

  testWidgets('a round key draws round, a 2 px field edge 2 px', (
    tester,
  ) async {
    await tester.pumpWidget(
      KeycapApp(
        debugShowCheckedModeBanner: false,
        theme: fern(Brightness.light),
        darkTheme: fern(Brightness.dark),
        home: KeycapScreen(
          body: Column(
            children: [
              KeycapButton.accent(onPressed: () {}, child: const Text('Add')),
              const KeycapTextField(labelText: 'Name'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final faces = tester
        .widgetList<KeycapCap>(
          find.descendant(
            of: find.byType(KeycapButton),
            matching: find.byType(KeycapCap),
          ),
        )
        .map((c) => c.decoration.shape);
    expect(faces.whereType<StadiumBorder>(), isNotEmpty);
  });

  for (final place in JotterPlace.values) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${place.name}_${width.toInt()}_${brightness.name}';
        testWidgets('$name builds', (tester) async {
          // Shot at twice the pixels, for a sharp sheet on a Retina screen.
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            JotterApp(
              initialPlace: place,
              initialAppearance: brightness == Brightness.dark
                  ? JotterAppearance.dark
                  : JotterAppearance.light,
              theme: fern,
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
