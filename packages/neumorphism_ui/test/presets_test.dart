// Neumorphism's five style presets (example/lib/presets): each builds, by day and by night, differs from the look's
// own, keeps the look's laws (one light at the top start, round symmetric corners, focus as a lift with no stroke), takes
// colours not its own, and is drawn as the app at a phone's width and a desk's and on the parts board
// (goldens/presets), the presets sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../example/lib/gallery.dart';
import '../example/lib/presets/neumorphic_presets.dart';
import 'gallery_support.dart' show loadBundledFonts, settle;
import 'parts_board.dart';
import 'support.dart' show loadNeumorphicFonts;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

void main() {
  setUpAll(() async {
    await loadNeumorphicFonts();
    await loadBundledFonts();
  });

  test('every preset builds by day and by night, each its own', () {
    expect(neumorphicPresets, hasLength(6));
    expect(neumorphicPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = neumorphicPresets.first.theme(b);
      expect(own.colors, NeumorphicThemeData.porcelain(b).colors);
      expect(own, NeumorphicThemeData(colors: own.colors));
      for (final preset in neumorphicPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.dark, b == Brightness.dark, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        // More than colours: the style itself differs from the look's own.
        expect(
          preset.style(own.colors),
          isNot(own),
          reason: '${preset.name} differs in colour alone',
        );
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(
          NeumorphicThemeData.lerp(own, theme, 1),
          theme,
          reason: preset.name,
        );
      }
    }
  });

  test("every preset keeps the look's laws", () {
    for (final preset in neumorphicPresets) {
      final theme = preset.theme(Brightness.light);
      // One light, at the top start: it mirrors right to left.
      expect(
        theme.relief.light,
        AlignmentDirectional.topStart,
        reason: preset.name,
      );
      // Focus shows as a lift.
      expect(theme.relief.focusLift ?? 1, greaterThan(0), reason: preset.name);
      expect(theme.relief.intensity ?? 1, greaterThan(0), reason: preset.name);
      expect(theme.shapeScheme.depth, greaterThan(0), reason: preset.name);
      // Round, symmetric corners on every part a preset shapes.
      final c = theme.shapeScheme.corners;
      for (final r in [c.extraSmall, c.small, c.medium, c.large]) {
        expect(r, greaterThan(0), reason: preset.name);
      }
      for (final style in [
        theme.buttonStyle,
        theme.filledButtonStyle,
        theme.textButtonStyle,
        theme.iconButtonStyle,
        theme.textFieldStyle,
        theme.chipStyle,
        theme.segmentedButtonStyle,
        theme.checkboxStyle,
        theme.radioStyle,
        theme.switchStyle,
      ]) {
        final shape = style?.shape?.resolve(const {});
        if (shape != null) expect(shape, isA<NeumorphicBorder>());
        expect(style?.side, isNull, reason: '${preset.name} draws a stroke');
      }
    }
  });

  test('each style takes colours not its own', () {
    final others = <String, NeumorphicColors Function(Brightness)>{
      'porcelain': (b) => NeumorphicThemeData.porcelain(b).colors,
      'brand': (b) => NeumorphicThemeData.from(
        background: const Color(0xFFDDE3E8),
        pigment: const Color(0xFF8D315B),
        brightness: b,
      ).colors,
    };
    for (final preset in neumorphicPresets) {
      for (final MapEntry(key: name, value: colorsOf) in others.entries) {
        for (final b in Brightness.values) {
          final colors = colorsOf(b);
          final theme = preset.style(colors);
          expect(theme.colors, colors, reason: '${preset.id} in $name');
          expect(theme.copyWith(), theme, reason: '${preset.id} in $name');
        }
      }
    }
  });

  // Each preset as the app (Hearth's home), at a phone's width and a desk's, by day and by night, at twice the pixels.
  for (final preset in neumorphicPresets) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${preset.id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          '${preset.name} at ${width.toInt()} by ${brightness.name} matches its golden',
          (tester) async {
            tester.view.devicePixelRatio = 2;
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              GalleryApp(
                initialPage: 'home',
                initialBrightness: brightness,
                theme: preset.theme,
              ),
            );
            await settle(tester);
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(GalleryApp),
              matchesGoldenFile('goldens/presets/$name.png'),
            );
          },
          tags: const ['goldens'],
          skip: !_recorded,
        );
      }
    }
  }

  // Each preset on Hearth's Account screen (fields, choices and keys) at a phone's width, by day and by night.
  for (final preset in neumorphicPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_account_390_${brightness.name}';
      testWidgets(
        '${preset.name}: Account at 390 by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = const Size(390, 844) * 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            GalleryApp(
              initialPage: 'form',
              initialBrightness: brightness,
              theme: preset.theme,
            ),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(GalleryApp),
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        },
        tags: const ['goldens'],
        skip: !_recorded,
      );
    }
  }

  // Each preset on the parts board, the Save key holding keyboard focus, by day and by night.
  for (final preset in neumorphicPresets) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '${preset.name}: the parts by ${brightness.name} match their golden',
        (tester) async {
          final focus = FocusNode();
          addTearDown(focus.dispose);
          await pumpBoard(
            tester,
            preset.theme(brightness),
            brightness,
            neumorphicPartsBoard(focus: focus),
            focus: focus,
          );
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile(
              'goldens/presets/parts_${preset.id}_${brightness.name}.png',
            ),
          );
        },
        tags: const ['goldens'],
        skip: !_recorded,
      );
    }
  }
}
