// Each signature option of Appliance's on a handful of parts, by day and by
// night: the options sheet (goldens/options). An untouched theme is the
// first, so each option reads against the look as it ships.
library;

import 'dart:convert';
import 'dart:io';

import 'package:appliance_ui/appliance_parts.dart';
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
      family.startsWith('packages/')
          ? family
          : applianceRegisteredFamily(family),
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
  ApplianceThemeData Function(ApplianceThemeData theme) apply,
});

ApplianceThemeData _corners(
  ApplianceThemeData t, {
  RawCornerStyle? style,
  double scale = 1,
}) => t.copyWith(
  shapeScheme: t.shapeScheme.copyWith(
    corners: t.shapeScheme.corners
        .scaled(scale)
        .copyWith(style: style ?? t.shapeScheme.corners.style),
  ),
);

ApplianceThemeData _texture(
  ApplianceThemeData t,
  ApplianceTextureKind kind, [
  double strength = 1,
]) => t.copyWith(
  texture: ApplianceTexture(kind: kind, strength: strength),
);

ApplianceThemeData _lamp(
  ApplianceThemeData t,
  ApplianceLampForm form, {
  double size = 8,
  double glow = 1,
}) => t.copyWith(
  lamp: ApplianceLampStyle(form: form, size: size, glow: glow),
);

final _options = <_Option>[
  (id: 'default', shown: _Shown.rest, apply: (t) => t),
  (id: 'default_pressed', shown: _Shown.pressed, apply: (t) => t),
  (
    id: 'texture_smooth',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(texture: ApplianceTexture.none),
  ),
  (
    id: 'texture_grain_strong',
    shown: _Shown.rest,
    apply: (t) => _texture(t, ApplianceTextureKind.grain, 2),
  ),
  (
    id: 'texture_stipple',
    shown: _Shown.rest,
    apply: (t) => _texture(t, ApplianceTextureKind.stipple),
  ),
  (
    id: 'texture_satin',
    shown: _Shown.rest,
    apply: (t) => _texture(t, ApplianceTextureKind.satin),
  ),
  (
    id: 'texture_ribbed',
    shown: _Shown.rest,
    apply: (t) => _texture(t, ApplianceTextureKind.ribbed),
  ),
  (
    id: 'texture_perforated',
    shown: _Shown.rest,
    apply: (t) => _texture(t, ApplianceTextureKind.perforated),
  ),
  (
    id: 'moulding_deep',
    shown: _Shown.pressed,
    apply: (t) =>
        t.copyWith(moulding: const ApplianceMoulding(travel: 3, light: 1.6)),
  ),
  (
    id: 'moulding_shallow',
    shown: _Shown.pressed,
    apply: (t) =>
        t.copyWith(moulding: const ApplianceMoulding(travel: 0.5, light: 0.5)),
  ),
  (
    id: 'seam_fine',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(moulding: const ApplianceMoulding(seamWidth: 1)),
  ),
  (
    id: 'seam_wide',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(moulding: const ApplianceMoulding(seamWidth: 3)),
  ),
  (
    id: 'lamp_pill',
    shown: _Shown.rest,
    apply: (t) => _lamp(t, ApplianceLampForm.pill),
  ),
  (
    id: 'lamp_ring',
    shown: _Shown.rest,
    apply: (t) => _lamp(t, ApplianceLampForm.ring),
  ),
  (
    id: 'lamp_square',
    shown: _Shown.rest,
    apply: (t) => _lamp(t, ApplianceLampForm.square),
  ),
  (
    id: 'lamp_bar',
    shown: _Shown.rest,
    apply: (t) => _lamp(t, ApplianceLampForm.bar),
  ),
  (
    id: 'lamp_glow',
    shown: _Shown.rest,
    apply: (t) => _lamp(t, ApplianceLampForm.dot, size: 10, glow: 2),
  ),
  (
    id: 'knob_fluted',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      knob: const ApplianceKnobStyle(form: ApplianceKnobForm.fluted),
    ),
  ),
  (
    id: 'knob_smooth_dot',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      knob: const ApplianceKnobStyle(
        form: ApplianceKnobForm.smooth,
        mark: ApplianceKnobMark.dot,
      ),
    ),
  ),
  (
    id: 'display_vfd',
    shown: _Shown.rest,
    // A VFD's glass is dark, its figures bright, by day as by night.
    apply: (t) => t.copyWith(
      display: ApplianceDisplayKind.vfd,
      colors: t.colors.copyWith(
        display: const Color(0xFF101614),
        onDisplay: const Color(0xFF8FF5DC),
      ),
    ),
  ),
  (
    id: 'display_eink',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(display: ApplianceDisplayKind.eInk),
  ),
  (
    id: 'corners_square',
    shown: _Shown.rest,
    apply: (t) => _corners(t, scale: 0),
  ),
  (
    id: 'corners_1_5',
    shown: _Shown.rest,
    apply: (t) => _corners(t, scale: 1.5),
  ),
  (
    id: 'corners_bevel',
    shown: _Shown.rest,
    apply: (t) => _corners(t, style: RawCornerStyle.bevel),
  ),
  (
    id: 'corners_notch',
    shown: _Shown.rest,
    apply: (t) => _corners(t, style: RawCornerStyle.notch),
  ),
  (
    id: 'keys_round',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      buttonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
      filledButtonStyle: ApplianceButton.styleFrom(
        shape: const StadiumBorder(),
      ),
    ),
  ),
  (
    id: 'keys_bevelled_shape',
    shown: _Shown.pressed,
    apply: (t) => t.copyWith(
      filledButtonStyle: ApplianceButton.styleFrom(
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    ),
  ),
  (
    id: 'keys_edge_flat',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      buttonStyle: ApplianceButton.styleFrom(
        depth: 0,
        side: BorderSide(color: t.colors.print, width: 2),
      ),
    ),
  ),
  (
    id: 'keys_shadow',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      filledButtonStyle: ApplianceButton.styleFrom(
        shadows: [
          BoxShadow(
            color: t.colors.signal.withValues(alpha: 0.45),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
    ),
  ),
  (
    id: 'motion_off',
    shown: _Shown.pressed,
    apply: (t) => t.copyWith(motion: ApplianceMotion.off),
  ),
];

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) => ApplianceScreen(
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ApplianceButton.filled(
                key: const Key('main'),
                onPressed: () {},
                child: const Text('Start'),
              ),
              const SizedBox(width: 12),
              ApplianceButton(onPressed: () {}, child: const Text('Cancel')),
              const SizedBox(width: 12),
              ApplianceIconButton(
                icon: const Icon(LucideIcons.power),
                semanticLabel: 'Power',
                selected: true,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          ApplianceListGroup(
            children: [
              ApplianceListTile(title: const Text('Defrost'), onTap: () {}),
              ApplianceListTile(
                title: const Text('Grill'),
                subtitle: const Text('220 °C'),
                selected: true,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ApplianceTextField(labelText: 'Programme', hintText: 'Bread'),
          const SizedBox(height: 16),
          Row(
            children: [
              ApplianceCheckbox(value: true, onChanged: (_) {}),
              const SizedBox(width: 16),
              ApplianceSwitch(value: true, onChanged: (_) {}),
              const SizedBox(width: 16),
              ApplianceChip(
                const Text('Timer'),
                selected: true,
                onSelected: (_) {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ApplianceKnob<int>(
                options: const [
                  ApplianceKnobOption(value: 0, label: Text('Off')),
                  ApplianceKnobOption(value: 1, label: Text('Low')),
                  ApplianceKnobOption(value: 2, label: Text('High')),
                ],
                value: 1,
                onChanged: (_) {},
                diameter: 64,
              ),
              const SizedBox(width: 24),
              ApplianceStepper(value: 12, onChanged: (_) {}),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  test('every option makes a theme of its own', () {
    final own = ApplianceThemeData.light();
    const shipped = {'default', 'default_pressed'};
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(ApplianceThemeData.lerp(own, theme, 1), theme, reason: option.id);
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets(
        '${option.id} by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(480, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final theme = option.apply(
            brightness == Brightness.dark
                ? ApplianceThemeData.dark()
                : ApplianceThemeData.light(),
          );
          await tester.pumpWidget(
            ApplianceApp(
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
