// Each signature option of Lacquer's on a handful of parts, by night and by
// day: the options sheet (goldens/options). An untouched theme is the first,
// so each option reads against the look as it ships. Every case builds in
// the suite; the goldens are compared where they are recorded.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'law_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String id,
  LacquerThemeData Function(LacquerThemeData theme) apply,
});

/// An app's own fret: a run of lozenges, a lozenge for the keystone.
class _Lozenges extends LacquerFramePainter {
  const _Lozenges();

  @override
  Path run(double from, double to, double top, double bottom) {
    final p = Path();
    final h = bottom - top;
    final mid = (top + bottom) / 2;
    for (var x = from; x + h <= to; x += h + 2) {
      p
        ..moveTo(x, mid)
        ..lineTo(x + h / 2, top)
        ..lineTo(x + h, mid)
        ..lineTo(x + h / 2, bottom)
        ..close();
    }
    return p;
  }

  @override
  Path? keystone(double x, double top, double bottom) {
    final h = bottom - top;
    return Path()
      ..moveTo(x - h * 0.6, (top + bottom) / 2)
      ..lineTo(x, top)
      ..lineTo(x + h * 0.6, (top + bottom) / 2)
      ..lineTo(x, bottom)
      ..close();
  }
}

LacquerThemeData _ornament(
  LacquerThemeData t,
  LacquerOrnament Function(LacquerOrnament o) change,
) => t.copyWith(ornament: change(t.ornament));

// An app's one style on every part, through the theme alone: a radius of
// 12; with [sized], also a side of 2 in the metal, controls 40 high and
// choices of 28 (the switch 28 high). Off the look's laws (Lacquer's
// corners step and never round): what an app may ask, not a preset.
LacquerThemeData _appStyle(LacquerThemeData t, {bool sized = false}) {
  const shape = WidgetStatePropertyAll<OutlinedBorder?>(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  );
  final side = sized
      ? WidgetStatePropertyAll<BorderSide?>(
          BorderSide(color: t.colors.metal, width: 2),
        )
      : null;
  LacquerStyle style([Size? size]) => LacquerStyle(
    shape: shape,
    side: side,
    fixedSize: sized && size != null ? WidgetStatePropertyAll(size) : null,
  );
  final control = style(const Size.fromHeight(40));
  return t.copyWith(
    buttonStyle: control,
    primaryButtonStyle: control,
    textFieldStyle: control,
    selectStyle: control,
    toggleStyle: control,
    chipStyle: style(),
    tagStyle: style(),
    tabStyle: style(),
    cardStyle: style(),
    listTileStyle: style(),
    checkboxStyle: style(const Size.square(28)),
    radioStyle: style(const Size.square(28)),
    switchStyle: style(const Size.fromHeight(28)),
  );
}

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  for (final frame in LacquerFrame.all.skip(1))
    (
      id: 'frame_${frame.name}',
      apply: (t) => _ornament(t, (o) => o.copyWith(frame: frame)),
    ),
  (
    id: 'frame_custom',
    apply: (t) => _ornament(
      t,
      (o) => o.copyWith(frame: const LacquerFrame.custom(_Lozenges())),
    ),
  ),
  for (final MapEntry(key: name, value: trim) in LacquerTrim.presets.entries)
    if (trim != LacquerTrim.restrained)
      (
        id: 'trim_$name',
        apply: (t) => _ornament(t, (o) => o.copyWith(trim: trim)),
      ),
  (
    id: 'trim_filet_only',
    apply: (t) => _ornament(
      t,
      (o) => o.copyWith(
        trim: const LacquerTrim(equerres: false, pins: false, ticks: false),
      ),
    ),
  ),
  (
    id: 'trim_inset_6',
    apply: (t) =>
        _ornament(t, (o) => o.copyWith(trim: const LacquerTrim(inset: 6))),
  ),
  for (final rule in LacquerRule.values.skip(1))
    (
      id: 'rule_${rule.name}',
      apply: (t) => _ornament(t, (o) => o.copyWith(rule: rule)),
    ),
  for (final grain in LacquerGrain.values.skip(1))
    (
      id: 'grain_${grain.name}',
      apply: (t) => _ornament(t, (o) => o.copyWith(grain: grain)),
    ),
  for (final inlay in LacquerInlay.values.skip(1))
    (
      id: 'inlay_${inlay.name}',
      apply: (t) => _ornament(t, (o) => o.copyWith(inlay: inlay)),
    ),
  for (final polish in const [0.0, 0.5, 2.0])
    (
      id: 'polish_${polish.toString().replaceAll('.', '_')}',
      apply: (t) => _ornament(t, (o) => o.copyWith(polish: polish)),
    ),
  for (final step in LacquerStep.values.skip(1))
    (
      id: 'corners_${step.name}',
      apply: (t) => _ornament(t, (o) => o.copyWith(step: step)),
    ),
  (
    id: 'corners_deeper',
    apply: (t) => t.copyWith(
      shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
        corners: const RawCornerScale(
          extraSmall: 2,
          small: 4,
          medium: 14,
          large: 18,
          extraLarge: 22,
        ),
      ),
    ),
  ),
  // An app's own radius on every part, and its whole style (radius, side,
  // control height, choice size), through the theme.
  (id: 'corners_app_radius_12', apply: (t) => _appStyle(t)),
  (id: 'app_style', apply: (t) => _appStyle(t, sized: true)),
  (
    id: 'stroke_1_5',
    apply: (t) => t.copyWith(
      shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(stroke: 1.5),
    ),
  ),
  (
    id: 'ornament_quiet',
    apply: (t) => t.copyWith(ornament: LacquerOrnament.quiet),
  ),
  (
    id: 'ornament_plain',
    apply: (t) => t.copyWith(ornament: LacquerOrnament.plain),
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
  Widget build(BuildContext context) => LacquerScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LacquerSectionHeader(Text('Reading room')),
        const SizedBox(height: 16),
        Row(
          children: [
            LacquerButton.primary(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            LacquerButton(onPressed: () {}, child: const Text('Share')),
            const SizedBox(width: 12),
            LacquerChip(
              label: const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
            const SizedBox(width: 12),
            LacquerSwitch(value: false, onChanged: (_) {}),
            const SizedBox(width: 12),
            LacquerSwitch(value: true, onChanged: (_) {}),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            LacquerCheckbox(value: true, onChanged: (_) {}),
            const SizedBox(width: 8),
            LacquerCheckbox(value: false, onChanged: (_) {}),
            const SizedBox(width: 16),
            LacquerRadio<int>(value: 0, groupValue: 0, onChanged: (_) {}),
            const SizedBox(width: 8),
            LacquerRadio<int>(value: 1, groupValue: 0, onChanged: (_) {}),
            const SizedBox(width: 16),
            const LacquerTag(Text('Lent')),
            const SizedBox(width: 16),
            // A nested fill at its frame's corner: the chosen toggle.
            LacquerToggleGroup<int>(
              toggles: const [
                LacquerToggle(value: 0, label: Text('Bold')),
                LacquerToggle(value: 1, label: Text('Italic')),
              ],
              selected: const {0},
              onSelectionChanged: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        LacquerSegmentedButton<int>(
          segments: const [
            LacquerSegment(value: 0, label: Text('Shelves')),
            LacquerSegment(value: 1, label: Text('Notes')),
            LacquerSegment(value: 2, label: Text('Lent')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const LacquerCard(
          child: SizedBox(
            height: 72,
            child: Center(child: Text('The Age of Innocence')),
          ),
        ),
        const SizedBox(height: 16),
        const LacquerTextField(labelText: 'Title'),
        const SizedBox(height: 16),
        LacquerSlider(value: 0.4, onChanged: (_) {}),
        const SizedBox(height: 8),
        LacquerListGroup(
          children: [
            LacquerListTile(
              title: const Text('Fiction'),
              selected: true,
              onTap: () {},
            ),
            LacquerListTile(title: const Text('Letters'), onTap: () {}),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(loadLacquerFonts);

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        // Shot at twice the pixels, for a sharp sheet on a Retina screen.
        tester.view.physicalSize = const Size(1440, 1440);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          LacquerApp(
            debugShowCheckedModeBanner: false,
            theme: option.apply(LacquerThemeData.light()),
            darkTheme: option.apply(LacquerThemeData.dark()),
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
