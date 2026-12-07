// Each signature option of Minimal on the parts board (support/parts_board),
// by day and by night: the options sheet (goldens/options). An untouched
// theme is first, so each option reads against the look as it ships. The
// options past the look's laws (corners past shapeRanges or uneven;
// lines heavier than a hairline; raised or tinted cards; a chosen
// state in the accent) are drawn here and taken by rebrand_test; presets
// keep to the laws (presets_test). Motion and focus are not drawn in a
// still.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'manifest_fonts.dart';
import 'support/parts_board.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String id,
  MinimalThemeData Function(MinimalThemeData theme) apply,
});

WidgetStatePropertyAll<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

MinimalThemeData _scale(MinimalThemeData t, RawCornerStyle style) {
  final c = t.shapeScheme.corners;
  return t.copyWith(
    shapeScheme: RawShapeScheme(
      corners: RawCornerScale(
        style: style,
        extraSmall: c.extraSmall,
        small: c.small,
        medium: c.medium,
        large: c.large,
        extraLarge: c.extraLarge,
      ),
    ),
  );
}

MinimalThemeData _headings(
  MinimalThemeData t,
  TextStyle Function(TextStyle s) f,
) {
  final x = t.text;
  return t.copyWith(
    text: x.copyWith(
      hero: f(x.hero),
      display: f(x.display),
      h1: f(x.h1),
      h2: f(x.h2),
      h3: f(x.h3),
    ),
  );
}

MinimalStyle _chosenIn(Color ink) => MinimalStyle(
  foregroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.selected) ? ink : null,
  ),
  sideColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.selected) ? ink : null,
  ),
);

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  for (final r in const [0, 4, 12, 16])
    (
      id: 'radius_$r',
      apply: (t) =>
          t.copyWith(shapeScheme: MinimalShapes(radius: r.toDouble()).scheme),
    ),
  (id: 'corner_continuous', apply: (t) => _scale(t, RawCornerStyle.continuous)),
  (
    id: 'corners_uneven',
    apply: (t) {
      final leaf = MinimalStyle(
        borderRadius: _all(
          const BorderRadiusDirectional.only(
            topStart: Radius.circular(14),
            topEnd: Radius.circular(2),
            bottomStart: Radius.circular(2),
            bottomEnd: Radius.circular(14),
          ),
        ),
      );
      return t.copyWith(
        components: t.components.copyWith(
          primaryButton: leaf,
          secondaryButton: leaf,
          textField: leaf,
          card: leaf,
          listSection: leaf,
        ),
      );
    },
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: MinimalDensity.compact),
  ),
  (
    id: 'density_comfortable',
    apply: (t) => t.copyWith(density: MinimalDensity.comfortable),
  ),
  (
    id: 'density_plus_2',
    apply: (t) =>
        t.copyWith(density: const MinimalDensity(horizontal: 1, vertical: 2)),
  ),
  (
    id: 'hairline_half',
    apply: (t) => t.copyWith(hairline: .5, borderWidth: .5),
  ),
  (id: 'hairline_2', apply: (t) => t.copyWith(hairline: 2)),
  (id: 'rim_2', apply: (t) => t.copyWith(borderWidth: 2)),
  (id: 'icon_stroke_2', apply: (t) => t.copyWith(iconStroke: 2)),
  for (final c in const [
    MinimalCardTreatment.flat,
    MinimalCardTreatment.inset,
    MinimalCardTreatment.raised,
    MinimalCardTreatment.tinted,
  ])
    (id: 'cards_${c.name}', apply: (t) => t.copyWith(cardTreatment: c)),
  (
    id: 'cards_raised_no_elevation',
    apply: (t) => t.copyWith(
      cardTreatment: MinimalCardTreatment.raised,
      elevation: MinimalElevation.none,
    ),
  ),
  (
    id: 'dividers_none',
    apply: (t) => t.copyWith(dividers: const MinimalDividers.none(gap: 8)),
  ),
  (
    id: 'dividers_indent',
    apply: (t) => t.copyWith(
      dividers: const MinimalDividers.rules(
        indent: EdgeInsetsDirectional.only(start: 52),
      ),
    ),
  ),
  (
    id: 'typeface_mono',
    apply: (t) => t.copyWith(
      typeface: const MinimalTypeface(sans: MinimalTypeface.geistMono),
    ),
  ),
  (
    id: 'headings_medium',
    apply: (t) => _headings(t, (s) => s.copyWith(fontWeight: FontWeight.w500)),
  ),
  (
    id: 'headings_bold',
    apply: (t) => _headings(t, (s) => s.copyWith(fontWeight: FontWeight.w700)),
  ),
  (
    id: 'headings_light_large',
    apply: (t) {
      final light = _headings(
        t,
        (s) => s.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: s.fontSize! + 3,
          letterSpacing: -.5,
        ),
      );
      return light.copyWith(
        text: light.text.copyWith(
          body: light.text.body.copyWith(height: 22 / 14),
        ),
      );
    },
  ),
  (
    id: 'controls_40',
    apply: (t) {
      final control = MinimalStyle(fixedSize: _all(const Size.fromHeight(40)));
      return t.copyWith(
        components: t.components.copyWith(
          primaryButton: control,
          secondaryButton: control,
          iconButton: MinimalStyle(fixedSize: _all(const Size.square(40))),
          textField: control,
          segmentedButton: control,
        ),
      );
    },
  ),
  (
    id: 'choices_20',
    apply: (t) => t.copyWith(
      components: t.components.copyWith(
        checkbox: MinimalStyle(fixedSize: _all(const Size.square(20))),
        switchTheme: MinimalStyle(fixedSize: _all(const Size(44, 24))),
      ),
    ),
  ),
  (
    id: 'chosen_accent',
    apply: (t) {
      final chosen = _chosenIn(t.colors.primaryText);
      return t.copyWith(
        components: t.components.copyWith(
          chip: chosen,
          tabBar: chosen,
          segmentedButton: chosen,
          navigationBar: chosen,
        ),
      );
    },
  ),
];

void main() {
  setUpAll(loadManifestFonts);

  test('every option changes the theme, and the ids are apart', () {
    final own = MinimalThemeData.standard();
    expect(_options.map((o) => o.id).toSet(), hasLength(_options.length));
    for (final o in _options.skip(1)) {
      expect(o.apply(own), isNot(own), reason: o.id);
    }
  });

  for (final o in _options) {
    for (final brightness in Brightness.values) {
      final b = brightness.name;
      testWidgets(
        '${o.id} by $b matches its golden',
        (tester) async {
          tester.view.physicalSize = partsBoardSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = o.apply(MinimalThemeData.standard(brightness));
          await tester.pumpWidget(
            MinimalApp(
              debugShowCheckedModeBanner: false,
              light: theme,
              dark: theme,
              brightness: brightness,
              home: partsBoard(),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/options/${o.id}_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
