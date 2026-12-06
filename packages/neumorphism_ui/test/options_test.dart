// Neumorphism's signature options, each alone over an untouched Porcelain, on the parts board with the Save key
// holding keyboard focus: the face's form, the relief's distance, intensity, blur and focus lift, where the light
// stands, the theme's depth and corners, density, high contrast, and capsule keys and fields. By day and by night at
// twice the pixels (goldens/options), the options sheet.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'gallery_support.dart' show loadBundledFonts;
import 'parts_board.dart';
import 'support.dart' show loadNeumorphicFonts;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

NeumorphicThemeData _relief(NeumorphicThemeData t, NeumorphicReliefStyle r) =>
    t.copyWith(relief: t.relief.merge(r));

NeumorphicThemeData _corners(
  NeumorphicThemeData t,
  double medium,
  double large,
) => t.copyWith(
  shapeScheme: t.shapeScheme.copyWith(
    corners: t.shapeScheme.corners.copyWith(
      small: medium * 2 / 3,
      medium: medium,
      large: large,
      extraLarge: large,
    ),
  ),
);

const _capsule = NeumorphicStyle(
  shape: WidgetStatePropertyAll(NeumorphicStadiumBorder()),
);

/// Each option, named for the sheet, as a change to the theme.
final options = <String, NeumorphicThemeData Function(NeumorphicThemeData)>{
  'default': (t) => t,
  'form_flat': (t) =>
      _relief(t, const NeumorphicReliefStyle(form: NeumorphicForm.flat)),
  'form_concave': (t) =>
      _relief(t, const NeumorphicReliefStyle(form: NeumorphicForm.concave)),
  'form_convex': (t) =>
      _relief(t, const NeumorphicReliefStyle(form: NeumorphicForm.convex)),
  'form_dome': (t) =>
      _relief(t, const NeumorphicReliefStyle(form: NeumorphicForm.dome)),
  'distance_0.5': (t) => _relief(t, const NeumorphicReliefStyle(distance: .5)),
  'distance_1.5': (t) => _relief(t, const NeumorphicReliefStyle(distance: 1.5)),
  'intensity_0.6': (t) =>
      _relief(t, const NeumorphicReliefStyle(intensity: .6)),
  'intensity_1.4': (t) =>
      _relief(t, const NeumorphicReliefStyle(intensity: 1.4)),
  'blur_0.6': (t) => _relief(t, const NeumorphicReliefStyle(blur: .6)),
  'blur_1.6': (t) => _relief(t, const NeumorphicReliefStyle(blur: 1.6)),
  'focus_lift_0': (t) => _relief(t, const NeumorphicReliefStyle(focusLift: 0)),
  'focus_lift_1.6': (t) =>
      _relief(t, const NeumorphicReliefStyle(focusLift: 1.6)),
  'light_top_end': (t) => _relief(
    t,
    const NeumorphicReliefStyle(light: AlignmentDirectional.topEnd),
  ),
  'depth_0.6': (t) =>
      t.copyWith(shapeScheme: t.shapeScheme.copyWith(depth: .6)),
  'depth_1.4': (t) =>
      t.copyWith(shapeScheme: t.shapeScheme.copyWith(depth: 1.4)),
  'corners_8': (t) => _corners(t, 8, 14),
  'corners_18': (t) => _corners(t, 18, 28),
  'density_compact': (t) => t.copyWith(density: NeumorphicDensity.compact),
  'density_comfortable': (t) =>
      t.copyWith(density: NeumorphicDensity.comfortable),
  'high_contrast': (t) => t.copyWith(highContrast: true),
  'capsule_keys_fields': (t) => t.copyWith(
    buttonStyle: _capsule,
    filledButtonStyle: _capsule,
    iconButtonStyle: _capsule,
    textFieldStyle: _capsule,
  ),
};

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  for (final MapEntry(key: name, value: make) in options.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$name by ${brightness.name} matches its golden',
        (tester) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          await pumpBoard(
            tester,
            make(NeumorphicThemeData.porcelain(brightness)),
            brightness,
            neumorphicPartsBoard(focus: focus),
            focus: focus,
          );
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/options/${name}_${brightness.name}.png'),
          );
        },
        tags: const ['goldens'],
        skip: !_recorded,
      );
    }
  }
}
