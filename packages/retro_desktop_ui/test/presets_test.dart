// Every preset in example/lib/presets builds the home page by day and by night, on a phone and on a desk, without an
// exception, and sets what its doc says it does. Its goldens are the presets sheet: the default and each preset on the
// same screen. `flutter test --update-goldens --tags goldens test/presets_test.dart` records them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// ignore_for_file: avoid_relative_lib_imports — the presets are the example's; example/ is not a dependency of the package.
import '../example/lib/presets/presets.dart';
import 'pages/home_page.dart';
import 'palettes.dart';
import 'support.dart';
import 'support/plain_page.dart';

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

Widget _app(RetroDesktopThemeData theme) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: retroDesktopPages,
  debugShowCheckedModeBanner: false,
  builder: (context, child) => RetroDesktopTheme(
    data: theme.atWidth(MediaQuery.sizeOf(context).width),
    child: child!,
  ),
  home: plainPage(
    const RetroDesktopChromeScope(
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
            find.byType(WidgetsApp),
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
            find.byType(WidgetsApp),
            matchesGoldenFile(
              'goldens/presets/${_slug(p.name)}_in_${id}_390_$mode.png',
            ),
          );
        }, tags: const ['goldens']);
      }
    }
  }

  // Each preset's parts side by side, by day and by night: checks and radios,
  // chosen and not, a field with its label and its error, the default and a
  // plain button, tabs, tags and a notice; then what stands in a frame: a
  // toggle strip, a button strip, a split button, a popup, a search field and
  // a group box's rows. The presets sheet sets them in a strip under each
  // preset, so the range between them shows at a glance.
  for (final (name, build) in _shown) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      testWidgets('$name by $mode: its parts', (tester) async {
        await _strip(tester, build(b));
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile('goldens/presets/parts_${_slug(name)}_$mode.png'),
        );
      }, tags: const ['goldens']);
    }
  }

  // One app style through the theme on every part: checks and radios 28
  // square, controls at least 40 high, corners of 12 and a 2-point side;
  // Retro Desktop's colours and laws for the rest. What stands in a frame (a
  // strip's segments, a group box's rows) keeps the frame's corners.
  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    testWidgets('an app style on every part, by $mode', (tester) async {
      await _strip(tester, _appStyle(b));
      expect(tester.takeException(), isNull);
      if (!_recorded) return;
      await expectLater(
        find.byType(WidgetsApp),
        matchesGoldenFile('goldens/presets/app_style_$mode.png'),
      );
    }, tags: const ['goldens']);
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

      Size? box(RetroDesktopThemeData t) =>
          t.checkboxTheme.fixedSize?.resolve(const {});
      Size? least(RetroDesktopThemeData t) =>
          t.buttonTheme.minimumSize?.resolve(const {});
      expect(box(teal), const Size.square(13));
      expect(box(one), const Size.square(12));
      expect(box(station), const Size.square(16));
      expect(least(station)?.height, 36);
      expect(box(presetTheme(paper, b)), const Size.square(20));
      expect(least(presetTheme(paper, b))?.height, 40);
      // Graphite is built fine, not only grey.
      expect(box(grey), const Size.square(14));
      expect(grey.bevel.depth, .5);
      expect(grey.density, RetroDesktopDensity.compact);
      expect(grey.tagTheme.shape?.resolve(const {}), isA<StadiumBorder>());
      for (final t in [teal, grey, one, station, presetTheme(paper, b)]) {
        expect(t.radioTheme.fixedSize, t.checkboxTheme.fixedSize);
      }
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
    expect({for (final t in themes) t.bevel.depth}, containsAll([.5, 1, 2]));
    expect({for (final t in themes) t.focus.inside}, {true, false});
    // A check's and a radio's box from 12 to 20 points beside the look's own,
    // and controls the look's own height or at least 36 or 40.
    expect(
      {
        for (final t in themes)
          t.checkboxTheme.fixedSize?.resolve(const {})?.width,
      },
      {null, 12.0, 13.0, 14.0, 16.0, 20.0},
    );
    expect(
      {
        for (final t in themes)
          t.buttonTheme.minimumSize?.resolve(const {})?.height,
      },
      {null, 36.0, 40.0},
    );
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

/// [theme] on [_Parts], at twice the pixels so the sheet shows it sharp at its own size.
Future<void> _strip(WidgetTester tester, RetroDesktopThemeData theme) async {
  tester.view.physicalSize = const Size(1040, 600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => RetroDesktopTheme(
        data: theme.atWidth(MediaQuery.sizeOf(context).width),
        child: child!,
      ),
      home: plainPage(const _Parts()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// The app style: one shape, one side and one size on every part, set on the theme.
RetroDesktopThemeData _appStyle(Brightness b) {
  final base = RetroDesktopThemeData.classic(b);
  final side = BorderSide(color: base.colors.text, width: 2);
  const round = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final face = RetroDesktopStyle.from(shape: round, side: side);
  final control = RetroDesktopStyle.from(
    shape: round,
    side: side,
    minimumSize: const Size(0, 40),
  );
  return base.copyWith(
    checkboxTheme: RetroDesktopStyle.from(
      fixedSize: const Size.square(28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      side: side,
    ),
    radioTheme: RetroDesktopStyle.from(fixedSize: const Size.square(28)),
    defaultButtonTheme: control,
    buttonTheme: control,
    textFieldTheme: control,
    optionTheme: control,
    tabBarTheme: face,
    tagTheme: RetroDesktopStyle.from(shape: round),
    noticeTheme: face,
    groupBoxTheme: face,
    listTileTheme: RetroDesktopStyle.from(shape: round),
  );
}

/// A preset's parts, in three columns on the window's grey.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: RetroDesktopTheme.of(context).colors.platinum,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                RetroDesktopCheckRow(
                  label: const Text('Email'),
                  value: true,
                  onChanged: (_) {},
                ),
                RetroDesktopCheckRow(
                  label: const Text('Post'),
                  value: false,
                  onChanged: (_) {},
                ),
                RetroDesktopRadioGroup(
                  labelText: 'Vehicle',
                  value: 'car',
                  options: const [
                    RetroDesktopRadio('car', 'Car or van'),
                    RetroDesktopRadio('bike', 'Motorcycle'),
                  ],
                  onChanged: (_) {},
                ),
                const RetroDesktopTextField(
                  labelText: 'Full name',
                  errorText: 'Enter your full name',
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RetroDesktopButton(
                      const Text('Continue'),
                      isDefaultAction: true,
                      onPressed: () {},
                    ),
                    RetroDesktopButton(
                      const Text('Save as draft'),
                      onPressed: () {},
                    ),
                  ],
                ),
                RetroDesktopTabBar(
                  tabs: const [Text('Details'), Text('History')],
                  onChanged: (_) {},
                  selectedIndex: 0,
                  child: const SizedBox(height: 32),
                ),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RetroDesktopTag(Text('Approved')),
                    RetroDesktopTag(
                      Text('Draft'),
                      icon: Icon(RetroDesktopGlyphs.tag),
                    ),
                  ],
                ),
                const RetroDesktopAlert(
                  icon: Icon(RetroDesktopGlyphs.alarmClock),
                  title: Text('Due at 14:00'),
                  body: Text('Permits are paused until 4 May.'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RetroDesktopToggleGroup<String>(
                    values: const ['Week', 'Month', 'Year'],
                    selected: const {'Week'},
                    labelOf: (v) => v,
                    onChanged: (_) {},
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RetroDesktopButtonGroup(
                      items: [
                        RetroDesktopButtonGroupItem(
                          icon: const Icon(RetroDesktopGlyphs.chevronLeft),
                          tooltip: 'Back',
                          onPressed: () {},
                        ),
                        RetroDesktopButtonGroupItem(
                          icon: const Icon(RetroDesktopGlyphs.chevronRight),
                          tooltip: 'Forward',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    RetroDesktopSplitButton(
                      label: const Text('Send'),
                      onPressed: () {},
                      actions: [
                        RawSplitAction(
                          label: 'Save for later',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                RetroDesktopSelect<String>(
                  labelText: 'Size',
                  value: 'm',
                  options: const [
                    RetroDesktopOption('s', 'Small'),
                    RetroDesktopOption('m', 'Medium'),
                  ],
                  onChanged: (_) {},
                ),
                RetroDesktopSearchField(hintText: 'Search', onChanged: (_) {}),
                RetroDesktopGroupBox(
                  title: const Text('Places'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RetroDesktopListTile(
                        title: const Text('Port Linden'),
                        leading: const Icon(RetroDesktopGlyphs.cloud),
                        onPressed: () {},
                      ),
                      RetroDesktopListTile(
                        title: const Text('Harrow'),
                        leading: const Icon(RetroDesktopGlyphs.cloud),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
