// Minimal made another brand's with the public API alone, past the look's
// laws where a brand wants to go: Kiln, a pottery studio's, in a fired red
// on warm greys; continuous corners past shapeRanges, cards cut as a leaf
// (two corners round, two nearly square) and raised on the theme's shadow;
// pill buttons 44 high; 1.5 px rims; rows set apart by space; bold, tight
// headings over tracked labels; the heavier icon stroke; a chosen chip, tab
// and destination in the accent. Its everyday screens build with nothing
// thrown and match their goldens (goldens/rebrand), the rebrand sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import '../example/lib/kit_gallery/apps/habits_app.dart';
import '../example/lib/kit_gallery/apps/issues_app.dart';
import '../example/lib/kit_gallery/apps/orders_app.dart';
import 'manifest_fonts.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

WidgetStatePropertyAll<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

/// Kiln: the brand.
MinimalThemeData kiln(Brightness brightness) {
  final base = MinimalThemeData.from(
    primary: const Color(0xFFB0412E),
    neutral: const Color(0xFF7C6F64),
    brightness: brightness,
  );
  final ink = base.colors.primaryText;
  final chosen = MinimalStyle(
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? ink : null,
    ),
    sideColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? ink : null,
    ),
  );
  final pill = MinimalStyle(
    shape: _all(const StadiumBorder()),
    fixedSize: _all(const Size.fromHeight(44)),
  );
  final leaf = MinimalStyle(
    borderRadius: _all(
      const BorderRadiusDirectional.only(
        topStart: Radius.circular(20),
        topEnd: Radius.circular(4),
        bottomStart: Radius.circular(4),
        bottomEnd: Radius.circular(20),
      ),
    ),
  );
  final text = base.text;
  TextStyle heading(TextStyle s) =>
      s.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.6);
  return base.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.continuous,
        extraSmall: 4,
        small: 14,
        medium: 18,
        large: 24,
        extraLarge: 28,
      ),
    ),
    borderWidth: 1.5,
    iconStroke: 2,
    cardTreatment: MinimalCardTreatment.raised,
    dividers: const MinimalDividers.none(gap: 6),
    text: text.copyWith(
      hero: heading(text.hero),
      display: heading(text.display),
      h1: heading(text.h1),
      h2: heading(text.h2),
      h3: heading(text.h3),
      label: text.label.copyWith(letterSpacing: 1.2),
    ),
    components: base.components.copyWith(
      primaryButton: pill,
      secondaryButton: pill,
      ghostButton: pill,
      card: leaf,
      chip: chosen,
      tabBar: chosen,
      navigationBar: chosen,
    ),
  );
}

final _screens = <(String, Widget)>[
  ('today', const KitHabitsApp(gallery: null)),
  ('habits', const KitHabitsApp(gallery: null, screen: 'habits')),
  ('settings', const KitHabitsApp(gallery: null, screen: 'settings')),
  ('issues', const KitIssuesApp(gallery: null)),
  ('orders', const KitOrdersApp(gallery: null)),
];

void main() {
  setUpAll(loadManifestFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = kiln(b);
      expect(theme.brightness, b);
      expect(theme.shapeScheme.corners.style, RawCornerStyle.continuous);
      // Past the look's ranges, drawn as given.
      expect(MinimalThemeData.shapeRanges.contains(theme.shapeScheme), isFalse);
      expect(theme.borderWidth, 1.5);
      expect(theme.iconStroke, 2);
      expect(theme.cardTreatment, MinimalCardTreatment.raised);
      expect(theme.dividers.ruled, isFalse);
      expect(theme.text.h1.fontWeight, FontWeight.w700);
      expect(
        theme.components.primaryButton?.shape?.resolve({}),
        const StadiumBorder(),
      );
    }
  });

  for (final (id, app) in _screens) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          '$id at ${width.toInt()} by ${brightness.name} builds',
          (tester) async {
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            final theme = kiln(brightness);
            await tester.pumpWidget(
              MinimalApp(
                debugShowCheckedModeBanner: false,
                light: theme,
                dark: theme,
                brightness: brightness,
                home: app,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(MinimalApp),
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
