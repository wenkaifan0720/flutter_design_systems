// Each signature option of Fluent 2's on a handful of parts, by day and by
// night: the options sheet (goldens/options). An untouched theme is the
// first, so each option reads against the look as it ships. Motion
// (Fluent2MotionTokens.none) moves nothing a still frame shows; the presets
// carry it.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'gallery_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

typedef _Option = ({
  String id,
  Fluent2ThemeData Function(Fluent2ThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'flavor_windows',
    apply: (t) => t.copyWith(flavor: Fluent2Flavor.windows),
  ),
  (
    id: 'brand_green',
    apply: (t) => Fluent2ThemeData.from(
      brand: const Color(0xFF0A7D4F),
      brightness: t.brightness,
    ),
  ),
  (id: 'corners_none', apply: (t) => t.copyWith(shapeScheme: _corners(0))),
  (id: 'corners_x2', apply: (t) => t.copyWith(shapeScheme: _corners(2))),
  (
    id: 'corners_smooth_x1.5',
    apply: (t) => t.copyWith(
      shapeScheme: _corners(1.5, style: RawCornerStyle.continuous),
    ),
  ),
  (
    id: 'corners_bevel_x2',
    apply: (t) =>
        t.copyWith(shapeScheme: _corners(2, style: RawCornerStyle.bevel)),
  ),
  (
    id: 'strokes_heavy',
    apply: (t) => t.copyWith(
      strokes: const Fluent2Strokes(thin: 2, thick: 3, thicker: 4, thickest: 5),
    ),
  ),
  (id: 'shadows_flat', apply: (t) => t.copyWith(shadows: Fluent2Shadows.flat)),
  (
    id: 'shadows_deep',
    apply: (t) => t.copyWith(
      shadows: Fluent2Shadows.of(
        const Color(0x29000000),
        const Color(0x47000000),
      ),
    ),
  ),
  (
    id: 'type_ramp_x1.125',
    apply: (t) => t.copyWith(
      typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125),
    ),
  ),
  (
    id: 'type_ramp_13',
    apply: (t) => t.copyWith(
      typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 13 / 14),
    ),
  ),
  (
    id: 'spacing_x1.5',
    apply: (t) => t.copyWith(spacing: Fluent2SpacingRamp.standard.scaled(1.5)),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: Fluent2Density.compact),
  ),
  (
    id: 'density_roomy',
    apply: (t) =>
        t.copyWith(density: const Fluent2Density(horizontal: 1, vertical: 1)),
  ),
  (
    id: 'icon_fill_always',
    apply: (t) => t.copyWith(iconFill: Fluent2IconFill.always),
  ),
  (
    id: 'icon_fill_never',
    apply: (t) => t.copyWith(iconFill: Fluent2IconFill.never),
  ),
  (id: 'acrylic_solid', apply: (t) => t.copyWith(solidAcrylic: true)),
  (
    id: 'acrylic_tinted',
    apply: (t) => t.copyWith(
      acrylic: t.acrylic.copyWith(
        tint: t.colors.brandBackground2,
        tintOpacity: 0.9,
      ),
    ),
  ),
];

class _Specimen extends StatelessWidget {
  const _Specimen();

  @override
  Widget build(BuildContext context) {
    final theme = Fluent2Theme.of(context);
    return ColoredBox(
      color: theme.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Fluent2Button(
                  appearance: Fluent2ButtonAppearance.primary,
                  icon: const Fluent2Icon(Fluent2Icons.save),
                  onPressed: () {},
                  child: const Text('Save'),
                ),
                const SizedBox(width: 8),
                Fluent2Button(onPressed: () {}, child: const Text('Cancel')),
                const Spacer(),
                Fluent2Switch(
                  value: true,
                  semanticLabel: 'Sync',
                  onChanged: (_) {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Fluent2TextField(
              semanticLabel: 'Search files',
              hintText: 'Search files',
              prefixIcon: Fluent2Icon(Fluent2Icons.search),
            ),
            const SizedBox(height: 12),
            Fluent2TabList.items(
              items: const [
                Fluent2Tab('Home', icon: Fluent2Icon(Fluent2Icons.home)),
                Fluent2Tab('Files', icon: Fluent2Icon(Fluent2Icons.folder)),
                Fluent2Tab('Shared', icon: Fluent2Icon(Fluent2Icons.people)),
              ],
              selectedIndex: 1,
              onChanged: (_) {},
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const [
                  'Docs',
                  'Sheets',
                  'Slides',
                ].indexed)
                  Fluent2InteractionTag(
                    Text(word),
                    selected: i == 1,
                    onPressed: () {},
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Fluent2Card(
              children: [
                Fluent2ListItem(
                  title: const Text('Q3 plan.docx'),
                  subtitle: const Text('Kai edited'),
                  icon: const Fluent2Icon(Fluent2Icons.document),
                  onTap: () {},
                ),
                Fluent2ListItem(
                  title: const Text('Budget'),
                  subtitle: const Text('You opened'),
                  icon: const Fluent2Icon(Fluent2Icons.grid),
                  selected: true,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 72,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFE8590C),
                            Color(0xFF7048E8),
                            Color(0xFF0CA678),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Fluent2Acrylic(
                      radius: BorderRadius.circular(theme.radiusLarge),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text('On acrylic'),
                      ),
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

void main() {
  setUpAll(() async {
    await loadFluent2TestFonts();
    await loadDesktopStandInFonts();
  });

  test('every option changes the theme', () {
    for (final b in Brightness.values) {
      final own = Fluent2ThemeData.lapis(b);
      for (final o in _options.skip(1)) {
        expect(o.apply(own), isNot(own), reason: o.id);
      }
    }
  });

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets(
        '${option.id} by ${brightness.name} matches its golden',
        skip: !_recorded,
        tags: const ['goldens'],
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          debugDisableShadows = false;
          try {
            tester.view.physicalSize = const Size(420, 560);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final theme = option.apply(Fluent2ThemeData.lapis(brightness));
            await tester.pumpWidget(
              Fluent2App(
                debugShowCheckedModeBanner: false,
                light: theme,
                dark: theme,
                brightness: brightness,
                home: const _Specimen(),
              ),
            );
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/options/$name.png'),
            );
          } finally {
            debugDisableShadows = true;
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );
    }
  }
}
