// Each signature option of Keycap's on a handful of parts, by night and by
// day: the options sheet (goldens/options). An untouched theme is the first,
// so each option reads against the look as it ships. Every case builds in
// the suite; the goldens are compared where they are recorded.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String id,
  KeycapThemeData Function(KeycapThemeData theme) apply,
});

// Corners of [style], a key's [key] wide and the rest in step with it.
RawShapeScheme _corners(RawCornerStyle style, double key) => RawShapeScheme(
  corners: RawCornerScale(
    style: style,
    extraSmall: key * 0.75,
    small: key,
    medium: key * 1.5,
    large: key * 2,
    extraLarge: key * 2,
  ),
);

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  for (final (name, profile) in const [
    ('low_sculpted', KeycapProfile.lowSculpted),
    ('oem', KeycapProfile.oem),
    ('sa', KeycapProfile.sa),
    ('dsa', KeycapProfile.dsa),
    ('xda', KeycapProfile.xda),
    ('chiclet', KeycapProfile.chiclet),
  ])
    (id: 'profile_$name', apply: (t) => t.copyWith(profile: profile)),
  (
    id: 'profile_flat_tall_front',
    apply: (t) => t.copyWith(
      profile: KeycapProfile.classic.copyWith(
        front: 0.3,
        most: (side: 5, back: 3, front: 14),
        dish: KeycapDish.flat,
      ),
    ),
  ),
  for (final legend in KeycapLegendPlacement.values.skip(1))
    (id: 'legend_${legend.name}', apply: (t) => t.copyWith(legend: legend)),
  (id: 'finish_pbt', apply: (t) => t.copyWith(finish: KeycapFinish.pbt)),
  (id: 'finish_abs', apply: (t) => t.copyWith(finish: KeycapFinish.abs)),
  (
    id: 'finish_satin',
    apply: (t) =>
        t.copyWith(finish: const KeycapFinish(sheen: 0.35, grain: 0.35)),
  ),
  for (final mode in KeycapBacklightMode.values)
    if (mode != KeycapBacklightMode.accent)
      (
        id: 'backlight_${mode.name}',
        apply: (t) => t.copyWith(backlight: KeycapBacklight(mode: mode)),
      ),
  (
    id: 'backlight_under_magenta',
    apply: (t) => t.copyWith(
      backlight: const KeycapBacklight(
        mode: KeycapBacklightMode.under,
        color: Color(0xFFFF4FD8),
      ),
    ),
  ),
  (
    id: 'backlight_full_seam_magenta',
    apply: (t) => t.copyWith(
      backlight: const KeycapBacklight(
        mode: KeycapBacklightMode.full,
        color: Color(0xFFFF3FB4),
        glow: KeycapGlow.seam,
      ),
    ),
  ),
  (
    id: 'backlight_accent_dim',
    apply: (t) => t.copyWith(backlight: const KeycapBacklight(strength: 0.4)),
  ),
  for (final style in RawCornerStyle.values)
    (
      id: 'corners_${style.name}',
      apply: (t) => t.copyWith(shapeScheme: _corners(style, 10)),
    ),
  (
    id: 'corners_square',
    apply: (t) => t.copyWith(shapeScheme: _corners(RawCornerStyle.round, 2)),
  ),
  (
    id: 'keys_stadium',
    apply: (t) {
      const round = KeycapStyle(shape: WidgetStatePropertyAll(StadiumBorder()));
      return t.copyWith(
        buttonStyle: round,
        modifierButtonStyle: round,
        accentButtonStyle: round,
      );
    },
  ),
  (
    id: 'colourway_modifier',
    apply: (t) => KeycapThemeData.from(
      brightness: t.colors.brightness,
      accent: const Color(0xFF2E7D5B),
      alpha: const Color(0xFFF1ECE0),
      modifier: const Color(0xFF7A5C3E),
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
  Widget build(BuildContext context) => KeycapScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const KeycapSectionHeader(Text('Draft')),
        const SizedBox(height: 16),
        Row(
          children: [
            KeycapButton.accent(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            KeycapButton(onPressed: () {}, child: const Text('Share')),
            const SizedBox(width: 12),
            KeycapButton.modifier(onPressed: () {}, child: const Text('Shift')),
            const SizedBox(width: 12),
            KeycapChip(
              const Text('Pinned'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        KeycapSegmentedButton<int>(
          segments: const [
            KeycapSegment(value: 0, label: Text('Notes')),
            KeycapSegment(value: 1, label: Text('Tags')),
            KeycapSegment(value: 2, label: Text('Trash')),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const KeycapCard(child: Text('Seed list for the spring beds')),
        const SizedBox(height: 16),
        const KeycapTextField(labelText: 'Title'),
        const SizedBox(height: 16),
        KeycapListGroup(
          children: [
            KeycapListTile(
              title: const Text('Garden'),
              selected: true,
              onTap: () {},
            ),
            KeycapListTile(title: const Text('Kitchen'), onTap: () {}),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(keycapLoadFonts);

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        // Shot at twice the pixels, for a sharp sheet on a Retina screen.
        tester.view.physicalSize = const Size(1440, 1360);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          KeycapApp(
            debugShowCheckedModeBanner: false,
            theme: option.apply(KeycapThemeData.light()),
            darkTheme: option.apply(KeycapThemeData.dark()),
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
