// Each signature option of Sketch's on a handful of parts, by night and by
// day: the options sheet (goldens/options). An untouched theme is the first,
// so each option reads against the look as it ships. Every case builds in
// the suite; the goldens are compared where they are recorded.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart'
    show RawCornerScale, RawDensity, sketchRegisteredFamily;
import 'package:sketch_ui/sketch_ui.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

// The bundled faces, so the hands show as they are.
Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

typedef _Option = ({
  String id,
  SketchThemeData Function(SketchThemeData theme) apply,
});

SketchThemeData _effects(
  SketchThemeData t,
  SketchEffects Function(SketchEffects e) change,
) => t.copyWith(effects: change(t.effects));

// An app's one style on every part, through the theme alone: a radius of
// 12; with [sized], also a side of 2 in the pencil, controls 40 high and
// choices of 28 (the switch 28 high). Off the look's laws (Sketch's corners
// are square): what an app may ask, not a preset.
SketchThemeData _appStyle(SketchThemeData t, {bool sized = false}) {
  const shape = WidgetStatePropertyAll<OutlinedBorder?>(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  );
  final side = sized
      ? WidgetStatePropertyAll<BorderSide?>(
          BorderSide(color: t.colors.pencil, width: 2),
        )
      : null;
  SketchStyle style([Size? size]) => SketchStyle(
    shape: shape,
    side: side,
    fixedSize: sized && size != null ? WidgetStatePropertyAll(size) : null,
  );
  final control = style(const Size.fromHeight(40));
  return t.copyWith(
    buttonStyle: control,
    primaryButtonStyle: control,
    textFieldStyle: control,
    segmentedStyle: control,
    chipStyle: style(),
    tagStyle: style(),
    cardStyle: style(),
    listGroupStyle: style(),
    progressStyle: style(),
    checkboxStyle: style(const Size.square(28)),
    switchStyle: style(const Size.fromHeight(28)),
  );
}

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  for (final MapEntry(key: name, value: pen) in SketchPen.pens.entries)
    if (pen != SketchPen.pencil)
      (id: 'pen_$name', apply: (t) => t.copyWith(pen: pen)),
  (
    id: 'pen_dashed',
    apply: (t) => t.copyWith(pen: const SketchPen(dash: [6, 4])),
  ),
  (
    id: 'paper_ruled',
    apply: (t) => t.copyWith(paper: const SketchPaper.ruled()),
  ),
  (id: 'paper_grid', apply: (t) => t.copyWith(paper: const SketchPaper.grid())),
  (id: 'paper_dots', apply: (t) => t.copyWith(paper: const SketchPaper.dots())),
  for (final pattern in SketchHatchPattern.values.skip(1))
    (
      id: 'hatch_${pattern.name}',
      apply: (t) =>
          _effects(t, (e) => e.copyWith(hatch: SketchHatch(pattern: pattern))),
    ),
  (
    id: 'hatch_sparse',
    apply: (t) => _effects(t, (e) => e.copyWith(hatch: SketchHatch.sparse)),
  ),
  (
    id: 'hatch_upright',
    apply: (t) =>
        _effects(t, (e) => e.copyWith(hatch: const SketchHatch(angle: 90))),
  ),
  (id: 'bowing_1', apply: (t) => _effects(t, (e) => e.copyWith(bowing: 1))),
  (id: 'wobble_0_5', apply: (t) => _effects(t, (e) => e.copyWith(wobble: 0.5))),
  (
    id: 'overshoot_0',
    apply: (t) => _effects(t, (e) => e.copyWith(overshoot: 0)),
  ),
  for (final pass in SketchSecondPass.values.skip(1))
    (
      id: 'second_pass_${pass.name}',
      apply: (t) => _effects(t, (e) => e.copyWith(secondPass: pass)),
    ),
  (id: 'shadow_solid', apply: (t) => t.copyWith(shadow: const SketchShadow())),
  (
    id: 'shadow_hatched',
    apply: (t) =>
        t.copyWith(shadow: const SketchShadow(hatch: SketchHatch.dense)),
  ),
  (id: 'effects_quiet', apply: (t) => t.copyWith(effects: SketchEffects.quiet)),
  (id: 'effects_plain', apply: (t) => t.copyWith(effects: SketchEffects.plain)),
  (
    id: 'corners_scale',
    apply: (t) => t.copyWith(
      shapes: SketchShapes.scheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 4,
          small: 6,
          medium: 10,
          large: 14,
          extraLarge: 18,
        ),
      ),
    ),
  ),
  // An app's own radius on every part, and its whole style (radius, side,
  // control height, choice size), through the theme.
  (id: 'corners_app_radius_12', apply: (t) => _appStyle(t)),
  (id: 'app_style', apply: (t) => _appStyle(t, sized: true)),
  (
    id: 'hand_shantell',
    apply: (t) => SketchThemeData.from(
      brightness: t.colors.brightness,
      handTypeface: SketchTextTheme.shantellSans,
    ),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: RawDensity.compact),
  ),
  (
    id: 'density_comfortable',
    apply: (t) => t.copyWith(density: RawDensity.comfortable),
  ),
];

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) => SketchScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SketchSectionHeader(Text('Reading room')),
        const SizedBox(height: 12),
        Row(
          children: [
            SketchButton.primary(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            SketchButton(onPressed: () {}, child: const Text('Share')),
            const SizedBox(width: 12),
            SketchChip(
              label: const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
            const SizedBox(width: 12),
            SketchSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
            const SizedBox(width: 8),
            SketchSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SketchCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            SketchCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            const SketchTag(label: Text('Reading')),
            const SizedBox(width: 8),
            const SketchTag(label: Text('Overdue'), tone: SketchTone.danger),
          ],
        ),
        const SizedBox(height: 12),
        SketchSegmentedButton<int>(
          segments: const [
            SketchSegment(value: 0, label: 'Shelves'),
            SketchSegment(value: 1, label: 'Notes'),
            SketchSegment(value: 2, label: 'Lent'),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
        const SizedBox(height: 12),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SketchTextField(labelText: 'Title')),
            SizedBox(width: 16),
            Expanded(
              child: SketchTextField(
                labelText: 'Author',
                errorText: 'An author is needed',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const SketchProgressBar(value: 0.6, semanticLabel: 'Read'),
        const SizedBox(height: 12),
        const SketchCard(
          child: Text('The Age of Innocence, back on the shelf on time.'),
        ),
        const SizedBox(height: 12),
        SketchListGroup(
          children: [
            SketchListTile(
              title: const Text('Fiction'),
              selected: true,
              onTap: () {},
            ),
            SketchListTile(title: const Text('Letters'), onTap: () {}),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        // Shot at twice the pixels, for a sharp sheet on a Retina screen.
        tester.view.physicalSize = const Size(1440, 1520);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          SketchApp(
            debugShowCheckedModeBanner: false,
            theme: option.apply(SketchThemeData.light()),
            darkTheme: option.apply(SketchThemeData.dark()),
            brightness: brightness,
            home: const _Panel(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        if (_recorded) {
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/options/$name.png'),
          );
        }
      });
    }
  }
}
