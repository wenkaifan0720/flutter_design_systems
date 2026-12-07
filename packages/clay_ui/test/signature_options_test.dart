// Each signature option of Clay's on a handful of parts, by day and by
// night: the options sheet (goldens/options). An untouched theme is the
// first, so each option reads against the look as it ships.
library;

import 'dart:math' as math;

import 'dart:convert';
import 'dart:io';

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : clayRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// What a golden shows the option in: at rest, or the main key held down.
enum _Shown { rest, pressed }

typedef _Option = ({
  String id,
  _Shown shown,
  ClayThemeData Function(ClayThemeData theme) apply,
});

RawShapeScheme _scheme(ClayThemeData t, {double? depth, double? scale}) {
  final s = t.shapeScheme;
  final k = scale ?? 1;
  return s.copyWith(
    depth: depth ?? s.depth,
    corners: s.corners.copyWith(
      extraSmall: s.corners.extraSmall * k,
      small: s.corners.small * k,
      medium: s.corners.medium * k,
      large: s.corners.large * k,
      extraLarge: s.corners.extraLarge * k,
    ),
  );
}

final _options = <_Option>[
  (id: 'default', shown: _Shown.rest, apply: (t) => t),
  (
    id: 'depth_0_5',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, depth: 0.5)),
  ),
  (
    id: 'depth_1_6',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, depth: 1.6)),
  ),
  (
    id: 'corners_square',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, scale: 0)),
  ),
  (
    id: 'corners_1_5',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, scale: 1.5)),
  ),
  (
    id: 'relief_strong',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      relief: const ClayRelief(light: 1.4, shade: 1.6, shadow: 1.5),
    ),
  ),
  (
    id: 'relief_crisp',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(relief: const ClayRelief(softness: 0.5)),
  ),
  (
    id: 'relief_soft',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(relief: const ClayRelief(softness: 1.6)),
  ),
  (
    id: 'sheen_matte',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(sheen: ClaySheen.matte),
  ),
  (
    id: 'sheen_gloss',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(sheen: ClaySheen.gloss),
  ),
  (
    id: 'sheen_gloss_strong',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 1),
    ),
  ),
  (
    id: 'shadow_neutral',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shadowTint: ClayShadowTint.neutral),
  ),
  (
    id: 'shadow_colour',
    shown: _Shown.rest,
    apply: (t) =>
        t.copyWith(shadowTint: ClayShadowTint.color(t.colors.accentText)),
  ),
  for (final (name, light) in [
    ('top', ClayLight.top),
    ('topEnd', ClayLight.topEnd),
    ('end', const ClayLight(AlignmentDirectional.centerEnd)),
    ('angle', ClayLight.angle(-math.pi / 3)),
  ])
    (
      id: 'light_$name',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(light: light),
    ),
  for (final press in ClayPress.values)
    (
      id: 'press_${press.name}',
      shown: _Shown.pressed,
      apply: (t) => t.copyWith(press: press),
    ),
  (
    id: 'edge',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      edge: BorderSide(color: t.colors.backgroundShade.withValues(alpha: 0.4)),
    ),
  ),
  // Outlines one radius can't draw: corners that differ, a bevel, a line
  // round a part of its own.
  (
    id: 'shape_corners',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      filledButtonStyle: const ClayStyle(
        corners: WidgetStatePropertyAll(_leaf),
      ),
      buttonStyle: const ClayStyle(corners: WidgetStatePropertyAll(_leaf)),
      groupStyle: const ClayStyle(
        corners: WidgetStatePropertyAll(
          RawCorners.vertical(
            top: RawCorner.extraLarge,
            bottom: RawCorner.small,
          ),
        ),
      ),
    ),
  ),
  (
    id: 'shape_bevel',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      filledButtonStyle: const ClayStyle(shape: _bevel),
      buttonStyle: const ClayStyle(shape: _bevel),
      groupStyle: const ClayStyle(shape: _bevel),
    ),
  ),
  (
    id: 'side',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      buttonStyle: ClayStyle(
        side: WidgetStatePropertyAll(
          BorderSide(color: t.colors.accentText, width: 2),
        ),
      ),
    ),
  ),
];

const _leaf = RawCorners.only(
  topStart: RawCorner.large,
  topEnd: RawCorner.extraSmall,
  bottomStart: RawCorner.extraSmall,
  bottomEnd: RawCorner.large,
);

const _bevel = WidgetStatePropertyAll<OutlinedBorder?>(
  BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
);

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return ColoredBox(
      color: theme.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClayButton.filled(
                  key: const Key('main'),
                  onPressed: () {},
                  child: const Text('Save'),
                ),
                const SizedBox(width: 16),
                ClayButton(onPressed: () {}, child: const Text('Cancel')),
              ],
            ),
            const SizedBox(height: 24),
            ClayGroup(
              children: [
                ClayListTile(title: const Text('Morning walk'), onTap: () {}),
                ClayListTile(
                  title: const Text('Read'),
                  subtitle: const Text('20 pages'),
                  selected: true,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 24),
            const ClayTextField(labelText: 'Habit', hintText: 'Stretch'),
            const SizedBox(height: 16),
            Row(
              children: [
                ClayCheckbox(value: true, onChanged: (_) {}),
                const SizedBox(width: 16),
                ClaySwitch(value: true, onChanged: (_) {}),
                const SizedBox(width: 16),
                ClayChip(
                  label: const Text('Daily'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  test('every option makes a theme of its own', () {
    final own = ClayThemeData.clay(Brightness.light);
    // The press the look ships with is shown for comparison.
    const shipped = {'default', 'press_sink'};
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(ClayThemeData.lerp(own, theme, 1), theme, reason: option.id);
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets(
        '${option.id} by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(420, 440);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final theme = option.apply(ClayThemeData.clay(brightness));
          await tester.pumpWidget(
            ClayApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: const _Panel(),
            ),
          );
          await tester.pumpAndSettle();
          TestGesture? held;
          if (option.shown == _Shown.pressed) {
            held = await tester.startGesture(
              tester.getCenter(find.byKey(const Key('main'))),
            );
          }
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/options/$name.png'),
          );
          await held?.up();
          await tester.pumpAndSettle();
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
