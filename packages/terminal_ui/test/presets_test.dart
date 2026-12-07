// Terminal's five style presets (example/lib/presets), each a style with no colours of its own and its own palette by
// day and by night: each builds, differs from Terminal's own and keeps to Terminal's laws; between them they show the
// options within those laws; each style leaves a palette's colours as they are; the chosen tab, chip and row stand
// apart in its own palette, in Terminal's and in another preset's; and each is drawn in its own colours on the preset
// page (a deploy form and its runs) at a phone's width and a desk's for the presets sheet (test/goldens/presets), at
// twice the pixels, with each preset's parts side by side.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../example/lib/presets/preset_page.dart';
import '../example/lib/presets/presets.dart';
import 'faces.dart';

String _slug(String name) => name
    .toLowerCase()
    .replaceAll(RegExp('[^a-z]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');

String _mode(Brightness b) => b == Brightness.light ? 'day' : 'night';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens/presets').existsSync();

/// Every part style a theme sets.
List<TermStyle> _styles(TermThemeData t) => [
  for (final p in t.components.toDiagnosticsNode().getProperties())
    if (p.value is TermStyle) p.value! as TermStyle,
];

void main() {
  setUpAll(loadFaces);

  test('every preset builds by day and by night, each its own', () {
    expect(termStylePresets, hasLength(6));
    expect(termStylePresets.first.palette, TermThemeData.defaultPalette);
    for (final p in termStylePresets.skip(1)) {
      expect(p.description, isNotEmpty);
      for (final b in Brightness.values) {
        final own = TermThemeData.of(b);
        final theme = p.theme(b);
        expect(theme.brightness, b, reason: p.name);
        expect(theme, isNot(own), reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
        expect(TermThemeData.lerp(own, theme, 1), theme, reason: p.name);
        expect(TermThemeData.lerp(own, theme, .5), isA<TermThemeData>());
        expect(theme.accent, p.palette.swatchesFor(b).first, reason: p.name);
        // More than colour: its style alone differs from Terminal's own.
        expect(p.style(own), isNot(own), reason: p.name);
      }
    }
  });

  test("a preset's style leaves the palette's colours as they are", () {
    Map<String, Color> colours(TermThemeData t) => {
      'background': t.background,
      'surface': t.surface,
      'foreground': t.foreground,
      'dim': t.dim,
      'rule': t.rule,
      'accent': t.accent,
      'onAccent': t.onAccent,
      'success': t.success,
      'danger': t.danger,
      'warning': t.warning,
      'info': t.info,
    };
    for (final p in termStylePresets) {
      for (final palette in [TermThemeData.defaultPalette, bbs.palette]) {
        for (final b in Brightness.values) {
          final base = TermThemeData.fromPalette(palette, b);
          expect(colours(p.style(base)), colours(base), reason: p.name);
          expect(p.style(base).crt.tint, isNull, reason: p.name);
        }
      }
    }
  });

  // Presets keep to Terminal's laws: the bundled monospace face on one grid (13 to 17 points on whole-pixel lines 1.35
  // to 1.75 times as tall); sizes in whole lines and room in whole cells; frames drawn in box-drawing cells, so no
  // part's own outline, line, corner or shade; the glass without a tint; tap floors of at least 40 and 24. Between
  // them they show the options within those laws: five box sets, four kinds of bracket, the three cursors, one- and
  // two-line controls, three type sizes, glass on and off, motion that eases and motion that cuts. Off-law options (an
  // app's own face, outlines and corners on the parts, a tinted tube, smaller floors) show in the options sheet and
  // the rebrand test alone.
  test(
    "the presets keep to Terminal's laws and show the options within them",
    () {
      final themes = [
        for (final p in termStylePresets)
          for (final b in Brightness.values) p.theme(b),
      ];
      for (final t in themes) {
        final g = t.grid;
        expect(t.font, TermFont.jetBrainsMono);
        expect(g.fontSize, inInclusiveRange(13, 17));
        expect(g.lineHeight, g.lineHeight.roundToDouble());
        expect(g.lineHeight / g.fontSize, inInclusiveRange(1.35, 1.75));
        expect(t.crt.tint, isNull);
        final floors = t.tapTargets;
        if (floors != null) {
          expect(floors.touch.shortestSide, greaterThanOrEqualTo(40));
          expect(floors.pointer.shortestSide, greaterThanOrEqualTo(24));
        }
        for (final s in _styles(t)) {
          const rest = <WidgetState>{};
          expect(s.shape?.resolve(rest), isNull);
          expect(s.side?.resolve(rest), isNull);
          expect(s.shadows?.resolve(rest) ?? const [], isEmpty);
          expect(s.depth?.resolve(rest) ?? 0, 0);
          for (final size in [
            s.minimumSize?.resolve(rest),
            s.fixedSize?.resolve(rest),
          ]) {
            if (size == null) continue;
            expect(size.height % g.lineHeight, 0);
          }
          final pad = s.padding?.resolve(rest)?.resolve(TextDirection.ltr);
          if (pad != null) {
            expect(pad.left % g.cellWidth, 0);
            expect(pad.right % g.cellWidth, 0);
            expect(pad.top % (g.lineHeight / 2), 0);
          }
        }
      }
      expect(
        {for (final t in themes) t.box},
        {
          TermBoxSet.light,
          TermBoxSet.rounded,
          TermBoxSet.heavy,
          TermBoxSet.doubled,
          TermBoxSet.ascii,
        },
      );
      expect(
        {for (final t in themes) t.brackets.button},
        {
          TermBrackets.square,
          TermBrackets.round,
          TermBrackets.angle,
          TermBrackets.none,
        },
      );
      expect({
        for (final t in themes) t.cursor.shape,
      }, TermCursorShape.values.toSet().difference({TermCursorShape.outline}));
      expect(
        {
          for (final t in themes)
            (t.components.button?.minimumSize?.resolve(const {})?.height ??
                    t.grid.lineHeight) /
                t.grid.lineHeight,
        },
        {1.0, 2.0},
      );
      expect(
        {for (final t in themes) t.grid.fontSize}.length,
        greaterThanOrEqualTo(3),
      );
      expect({for (final t in themes) t.crt}, {TermCrt.off, TermCrt.subtle});
      expect({for (final t in themes) t.motion}.length, 2);
    },
  );

  for (final p in termStylePresets) {
    for (final b in Brightness.values) {
      for (final (width, height) in const [(390.0, 1100.0), (1440.0, 600.0)]) {
        testWidgets(
          '${p.name} by ${_mode(b)} at ${width.toInt()}: the presets sheet',
          (tester) async {
            await _pump(
              tester,
              p.theme,
              b,
              Size(width, height),
              const PresetPage(),
            );
            expect(tester.takeException(), isNull);
            if (!_recorded) return;
            await expectLater(
              find.byType(TermApp),
              matchesGoldenFile(
                'goldens/presets/${_slug(p.name)}_${_mode(b)}_${width.toInt()}.png',
              ),
            );
          },
          tags: const ['goldens'],
        );
      }
    }
  }

  // Each preset's parts side by side, by day and by night: checks, radios and switches on and off, a field with its
  // label and its error, both buttons, tabs, chips, a tag, a toggle band and a pane's rows. The presets sheet sets them
  // in a strip under each preset, so the range between them shows at a glance.
  for (final p in termStylePresets) {
    for (final b in Brightness.values) {
      testWidgets('${p.name} by ${_mode(b)}: its parts', (tester) async {
        await _pump(tester, p.theme, b, const Size(1040, 420), const _Parts());
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(TermApp),
          matchesGoldenFile(
            'goldens/presets/parts_${_slug(p.name)}_${_mode(b)}.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  // Each preset's chosen chip and filled button, left to right and right to left, by day and by night: the presets
  // sheet zooms them to show each fill clear inside its brackets, the same ground on both sides.
  for (final p in termStylePresets) {
    for (final b in Brightness.values) {
      testWidgets('${p.name} by ${_mode(b)}: a fill inside its brackets', (
        tester,
      ) async {
        await _pump(
          tester,
          p.theme,
          b,
          const Size(360, 170),
          const _Brackets(),
        );
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(TermApp),
          matchesGoldenFile(
            'goldens/presets/brackets_${_slug(p.name)}_${_mode(b)}.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  // The chosen tab, chip and row in each preset, by day and by night: in its own colours, then its style in
  // Terminal's own palette and in the next preset's; each stands apart from the rest at a glance.
  for (final (i, p) in termStylePresets.indexed) {
    // The next preset's palette; after the last, the first that is not
    // Terminal's own.
    final other =
        termStylePresets[(i + 1) % termStylePresets.length].palette ==
            TermThemeData.defaultPalette
        ? termStylePresets[1].palette
        : termStylePresets[(i + 1) % termStylePresets.length].palette;
    for (final (tag, palette) in [
      ('', p.palette),
      if (p.palette != TermThemeData.defaultPalette)
        ('_in_terminal', TermThemeData.defaultPalette),
      ('_in_${other.id}', other),
    ]) {
      for (final b in Brightness.values) {
        testWidgets(
          '${p.name}${tag.replaceAll('_', ' ')} by ${_mode(b)}: the chosen tab, chip and row',
          (tester) async {
            await _pump(
              tester,
              (b) => p.theme(b, palette: palette),
              b,
              const Size(390, 440),
              const _Chosen(),
            );
            expect(tester.takeException(), isNull);
            if (!_recorded) return;
            await expectLater(
              find.byType(TermApp),
              matchesGoldenFile(
                'goldens/presets/chosen_${_slug(p.name)}${tag}_${_mode(b)}.png',
              ),
            );
          },
          tags: const ['goldens'],
        );
      }
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  TermThemeData Function(Brightness) preset,
  Brightness b,
  Size size,
  Widget home,
) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    TermApp(
      debugShowCheckedModeBanner: false,
      theme: preset(Brightness.light),
      darkTheme: preset(Brightness.dark),
      brightness: b,
      home: home,
    ),
  );
  // The caret and the spinner run on; let the rest settle.
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

/// A preset's parts, in its theme.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) {
    final theme = context.termTheme;
    final grid = theme.grid;
    final gap = SizedBox(height: grid.lineHeight / 2);
    return ColoredBox(
      color: theme.background,
      child: Padding(
        padding: grid.cells(2, 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: grid.cols(3),
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TermCheckbox(
                  value: true,
                  onChanged: (_) {},
                  label: const Text('dry run'),
                ),
                TermCheckbox(
                  value: false,
                  onChanged: (_) {},
                  label: const Text('verbose'),
                ),
                gap,
                for (final (v, words) in const [(0, 'staging'), (1, 'prod')])
                  TermRadio<int>(
                    value: v,
                    groupValue: 0,
                    onChanged: (_) {},
                    label: Text(words),
                  ),
                gap,
                TermSwitch(
                  value: true,
                  onChanged: (_) {},
                  label: const Text('watch'),
                ),
                TermSwitch(
                  value: false,
                  onChanged: (_) {},
                  label: const Text('notify'),
                ),
              ],
            ),
            SizedBox(
              width: grid.cols(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TermTextField(
                    labelText: 'branch',
                    errorText: 'no such branch',
                  ),
                  gap,
                  Wrap(
                    spacing: grid.cellWidth,
                    runSpacing: grid.lineHeight / 2,
                    children: [
                      TermButton(label: const Text('cancel'), onPressed: () {}),
                      TermButton.filled(
                        label: const Text('deploy'),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  gap,
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TermProgressBar(value: 0.6, cols: 16),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TermTabBar(
                    tabs: const [Text('steps'), Text('log'), Text('env')],
                    selectedIndex: 0,
                    onTap: (_) {},
                  ),
                  gap,
                  Wrap(
                    spacing: grid.cellWidth,
                    runSpacing: grid.lineHeight / 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TermChip(
                        label: const Text('failed'),
                        selected: true,
                        onSelected: (_) {},
                      ),
                      TermChip(
                        label: const Text('passed'),
                        selected: false,
                        onSelected: (_) {},
                      ),
                      const TermTag(
                        label: Text('live'),
                        tone: TermTone.success,
                      ),
                    ],
                  ),
                  gap,
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TermToggleGroup<String>(
                      options: const ['day', 'week', 'month'],
                      selected: const {'week'},
                      onSelectionChanged: (_) {},
                      labelOf: (v) => v,
                    ),
                  ),
                  gap,
                  TermPane(
                    title: const Text('runs'),
                    padding: EdgeInsets.zero,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TermListTile(
                          title: const Text('#1482 main'),
                          selected: true,
                          onTap: () {},
                        ),
                        TermListTile(
                          title: const Text('#1481 release'),
                          onTap: () {},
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
}

/// The chosen tab, chip and row, each beside ones not chosen.
class _Chosen extends StatelessWidget {
  const _Chosen();

  @override
  Widget build(BuildContext context) {
    final theme = context.termTheme;
    final grid = theme.grid;
    return ColoredBox(
      color: theme.background,
      child: Padding(
        padding: grid.cells(1, 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: grid.lineHeight / 2,
          children: [
            TermTabBar(
              tabs: const [Text('runs'), Text('logs'), Text('env')],
              selectedIndex: 1,
              onTap: (_) {},
            ),
            Wrap(
              spacing: grid.cellWidth,
              children: [
                for (final (words, on) in const [
                  ('failed', false),
                  ('flaky', true),
                  ('mine', false),
                ])
                  TermChip(
                    label: Text(words),
                    selected: on,
                    onSelected: (_) {},
                  ),
              ],
            ),
            TermPane(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (words, on) in const [
                    ('#1482 main', false),
                    ('#1481 release', true),
                    ('#1480 fix/cache', false),
                  ])
                    TermListTile(
                      title: Text(words),
                      selected: on,
                      onTap: () {},
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A chosen chip and a filled button, left to right, then right to left.
class _Brackets extends StatelessWidget {
  const _Brackets();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final dir in const [TextDirection.ltr, TextDirection.rtl])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Directionality(
              textDirection: dir,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TermChip(
                    label: const Text('failed'),
                    selected: true,
                    onSelected: (_) {},
                  ),
                  const SizedBox(width: 16),
                  TermButton.filled(
                    label: const Text('deploy'),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
