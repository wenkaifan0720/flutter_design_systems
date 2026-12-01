// Every preset in example/lib/presets builds the home page by day and by night, on a phone and on a desk, without an
// exception, and sets what its doc says it does. Its goldens are the presets sheet: the default and each preset on the
// same screen. `flutter test --update-goldens --tags goldens test/presets_test.dart` records them.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/retro_desktop_host.dart';

// ignore_for_file: avoid_relative_lib_imports — the presets are the example's; example/ is not a dependency of the package.
import '../example/lib/presets/presets.dart';
import 'pages/home_page.dart';
import 'palettes.dart';
import 'support.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _nav = [
  RetroDesktopNavItem(
    label: 'Today',
    short: 'Today',
    icon: Icon(LucideIcons.house),
  ),
  RetroDesktopNavItem(
    label: 'Places',
    short: 'Places',
    icon: Icon(LucideIcons.compass),
  ),
  RetroDesktopNavItem(label: 'You', short: 'You', icon: Icon(LucideIcons.user)),
];

/// The default and every preset, by name, each in its own colours.
final List<(String, RetroDesktopThemeData Function(Brightness))> _shown = [
  ('Default', RetroDesktopThemeData.classic),
  for (final p in retroDesktopPresets) (p.name, (b) => presetTheme(p, b)),
];

/// The palettes each preset's style is also shot in: the default's and one other of the look's own.
const _palettesWorn = ['classic', 'berry'];

Widget _app(RetroDesktopThemeData theme) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, child) => RetroDesktopTheme(
    data: theme.atWidth(MediaQuery.sizeOf(context).width),
    child: child!,
  ),
  home: const Scaffold(
    body: RetroDesktopChromeScope(
      brand: 'Your name',
      nav: _nav,
      active: 0,
      child: HomePage(),
    ),
  ),
);

String _slug(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

bool _grey(Color c) => c.r == c.g && c.g == c.b;

void main() {
  setUpAll(() async {
    await loadRetroDesktopFonts();
  });

  for (final (name, build) in _shown) {
    for (final b in Brightness.values) {
      for (final width in const [390.0, 1440.0]) {
        final mode = b == Brightness.light ? 'day' : 'night';
        testWidgets('$name builds the home page by $mode at $width', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(build(b)));
          await tester.pump();
          expect(tester.takeException(), isNull);
        });

        testWidgets('$name by $mode at $width matches its golden', (
          tester,
        ) async {
          if (!_recorded) return;
          // Twice the pixels, so the sheet shows the screen sharp at its own size.
          tester.view.physicalSize = Size(width, 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(build(b)));
          await tester.pump();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/presets/${_slug(name)}_${width.toInt()}_$mode.png',
            ),
          );
        }, tags: const ['goldens']);
      }
    }
  }

  for (final p in retroDesktopPresets) {
    for (final id in _palettesWorn) {
      for (final b in Brightness.values) {
        final mode = b == Brightness.light ? 'day' : 'night';
        testWidgets('${p.name} in $id by $mode at 390 matches its golden', (
          tester,
        ) async {
          if (!_recorded) return;
          tester.view.physicalSize = const Size(390, 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(presetTheme(p, b, colors: paletteTheme(id, b).colors)),
          );
          await tester.pump();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/presets/${_slug(p.name)}_in_${id}_390_$mode.png',
            ),
          );
        }, tags: const ['goldens']);
      }
    }
  }

  test("a preset's style names no colours of its own", () {
    for (final p in retroDesktopPresets) {
      for (final b in Brightness.values) {
        final worn = paletteTheme('berry', b).colors;
        expect(presetTheme(p, b, colors: worn).colors, worn, reason: p.name);
      }
    }
  });

  test('each preset sets what it says', () {
    for (final b in Brightness.values) {
      final teal = presetTheme(tealDesk, b);
      expect(teal.appearance, RetroDesktopAppearance.chisel);
      expect(teal.titleBar.finish, RetroDesktopTitleFinish.band);
      expect(teal.density, RetroDesktopDensity.compact);

      final grey = presetTheme(graphite, b);
      expect(_grey(grey.colors.highlight), isTrue);
      expect(grey.focus.width, 3);

      final one = presetTheme(oneBit, b);
      for (final c in [one.colors.text, one.colors.paper, one.colors.outline]) {
        expect(
          c == const Color(0xFF000000) || c == const Color(0xFFFFFFFF),
          isTrue,
        );
      }
      expect(one.colors.bevelLight, one.colors.text);

      final station = presetTheme(workstation, b);
      expect(station.bevel.hard, isTrue);
      expect(station.bevel.depth, 2);
      expect(station.typeface.body, RetroDesktopTypeface.atkinsonMono);

      expect(
        presetTheme(paper, b).titleBar.finish,
        RetroDesktopTitleFinish.plain,
      );
      expect(
        presetTheme(paper, b).typeface.mono,
        RetroDesktopTypeface.atkinsonNext,
      );
      expect(one.colors.control, one.colors.text);
    }
  });

  test('across the presets every signature option appears', () {
    final themes = [for (final (_, build) in _shown) build(Brightness.light)];
    final desks = {for (final t in themes) t.desktop.rows.join('/')};
    for (final pattern in [
      const RetroDesktopPattern.solid(),
      RetroDesktopPattern.dither,
      RetroDesktopPattern.checker,
      RetroDesktopPattern.bricks,
      RetroDesktopPattern.weave,
    ]) {
      expect(desks, contains(pattern.rows.join('/')));
    }
    expect({
      for (final t in themes) t.titleBar.finish,
    }, RetroDesktopTitleFinish.values.toSet());
    expect({for (final t in themes) t.titleBar.centerTitle}, {true, false});
    expect({
      for (final t in themes) t.titleBar.controls,
    }, RetroDesktopTitleControls.values.toSet());
    expect({
      for (final t in themes) t.busy,
    }, RetroDesktopBusyMark.values.toSet());
    expect({
      for (final t in themes) t.scrollArrows,
    }, RetroDesktopScrollArrows.values.toSet());
    expect({
      for (final t in themes) t.appearance,
    }, RetroDesktopAppearance.values.toSet());
    expect({for (final t in themes) t.bevel.hard}, {true, false});
    expect({for (final t in themes) t.bevel.depth}, containsAll([1, 2]));
    expect({for (final t in themes) t.focus.inside}, {true, false});
    expect(
      {for (final t in themes) t.density},
      containsAll([
        RetroDesktopDensity.standard,
        RetroDesktopDensity.compact,
        RetroDesktopDensity.comfortable,
      ]),
    );
  });
}
