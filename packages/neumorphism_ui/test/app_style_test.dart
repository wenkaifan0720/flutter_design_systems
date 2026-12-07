// One app style on every part, through the theme alone, as an app makes Neumorphism its own (12-01): keys, fields,
// selectors, chips, tabs and segments 40 high, choices 28 (their targets stay 40), every face cornered 12 with a plain
// 2 px side, a field in error keeping its failure ink on that side; by day and by night at twice the pixels
// (goldens/app_style), beside Neumorphism's own.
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

/// The app's one style: 12 corners, a plain 2 px side, and a size where given.
NeumorphicStyle _app(NeumorphicColors c, {Size? size}) => NeumorphicStyle(
  shape: const WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 12)),
  side: WidgetStatePropertyAll(BorderSide(color: c.textTertiary, width: 2)),
  fixedSize: size == null ? null : WidgetStatePropertyAll(size),
);

/// [t] with the app's style on every part the board shows.
NeumorphicThemeData appStyled(NeumorphicThemeData t) {
  final control = _app(t.colors, size: const Size.fromHeight(40));
  final choice = _app(t.colors, size: const Size.square(28));
  final face = _app(t.colors);
  return t.copyWith(
    buttonStyle: control,
    filledButtonStyle: control,
    textButtonStyle: control,
    iconButtonStyle: _app(t.colors, size: const Size.square(40)),
    textFieldStyle: control,
    chipStyle: control,
    segmentedButtonStyle: control,
    checkboxStyle: choice,
    radioStyle: choice,
    switchStyle: _app(t.colors, size: const Size(48, 28)),
    sliderStyle: face,
    badgeStyle: face,
    avatarStyle: face,
    stepperStyle: face,
    ratingStyle: face,
  );
}

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  for (final (name, make) in [
    ('own', (NeumorphicThemeData t) => t),
    ('app', appStyled),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$name style by ${brightness.name} matches its golden',
        (tester) async {
          await pumpBoard(
            tester,
            make(NeumorphicThemeData.porcelain(brightness)),
            brightness,
            neumorphicPartsBoard(error: true),
          );
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile(
              'goldens/app_style/${name}_${brightness.name}.png',
            ),
          );
        },
        tags: const ['goldens'],
        skip: !_recorded,
      );
    }
  }

  testWidgets('the app style keeps every target at 40', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pumpBoard(
        tester,
        appStyled(NeumorphicThemeData.porcelain()),
        Brightness.light,
        neumorphicPartsBoard(error: true),
      );
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
        ),
      );
    } finally {
      handle.dispose();
    }
  });
}
