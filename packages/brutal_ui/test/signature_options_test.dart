// Each signature option of Brutal's on a handful of parts, by day and by
// night: the options sheet (goldens/options). An untouched theme is the
// first, so each option reads against the look as it ships.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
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
      family.startsWith('packages/') ? family : brutalRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// What a golden shows the option in: at rest, the main button held down,
/// or the main button focused from the keyboard.
enum _Shown { rest, pressed, focusedButton, focusedField }

typedef _Option = ({
  String id,
  _Shown shown,
  BrutalThemeData Function(BrutalThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', shown: _Shown.rest, apply: (t) => t),
  (
    id: 'shadow_offset',
    shown: _Shown.rest,
    apply: (t) =>
        t.copyWith(shadow: const BrutalShadow(offset: Offset(10, 10))),
  ),
  (
    id: 'shadow_colour',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shadow: BrutalShadow(color: t.colors.pink)),
  ),
  for (final fill in BrutalShadowFill.values.skip(1))
    (
      id: 'shadow_${fill.name}',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(
        shadow: BrutalShadow(offset: const Offset(6, 6), fill: fill),
      ),
    ),
  (
    id: 'shadow_hatched_weight_3',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      shadow: const BrutalShadow(
        offset: Offset(6, 6),
        fill: BrutalShadowFill.hatched,
        weight: 3,
      ),
    ),
  ),
  (
    id: 'shadow_none',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shadow: BrutalShadow.none),
  ),
  (
    id: 'button_own_shadow',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      filledButtonStyle: BrutalButton.styleFrom(
        shadow: BrutalShadow(
          offset: const Offset(8, 8),
          color: t.colors.violet,
          fill: BrutalShadowFill.hatched,
        ),
      ),
    ),
  ),
  (
    id: 'block_depth_half',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      blockStyle: const BrutalStyle(depth: WidgetStatePropertyAll(.5)),
    ),
  ),
  (
    id: 'block_soft_shadow',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      blockStyle: const BrutalStyle(
        shadows: WidgetStatePropertyAll([
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ]),
      ),
    ),
  ),
  (id: 'rule_6', shown: _Shown.rest, apply: (t) => t.copyWith(borderWidth: 6)),
  (
    id: 'rule_double',
    shown: _Shown.rest,
    apply: (t) =>
        t.copyWith(borderWidth: 3, borderLine: BrutalBorderLine.double),
  ),
  (
    id: 'rule_colour',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(borderColor: t.colors.blue),
  ),
  (
    id: 'shape_rounded',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  (
    id: 'shape_stadium',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shape: const StadiumBorder()),
  ),
  (
    id: 'shape_beveled',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  ),
  for (final press in BrutalPress.values)
    (
      id: 'press_${press.name}',
      shown: _Shown.pressed,
      apply: (t) => t.copyWith(press: press),
    ),
  (
    id: 'lettering_as_written',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(lettering: BrutalLettering.asWritten),
  ),
  for (final form in BrutalFocusForm.values) ...[
    (
      id: 'focus_${form.name}_button',
      shown: _Shown.focusedButton,
      apply: (t) => t.copyWith(focusStyle: BrutalFocusStyle(form: form)),
    ),
    (
      id: 'focus_${form.name}_field',
      shown: _Shown.focusedField,
      apply: (t) => t.copyWith(focusStyle: BrutalFocusStyle(form: form)),
    ),
  ],
];

class _Panel extends StatelessWidget {
  const _Panel({required this.button, required this.field});

  final FocusNode button;
  final FocusNode field;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return ColoredBox(
      color: theme.colors.paper,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BrutalButton.filled(
                  key: const Key('main'),
                  onPressed: () {},
                  child: const Text('Save'),
                ),
                const SizedBox(width: 16),
                BrutalButton(
                  focusNode: button,
                  onPressed: () {},
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            BrutalBlock(
              lead: true,
              onTap: () {},
              child: const Text('A lead block on its shadow'),
            ),
            const SizedBox(height: 24),
            BrutalTextField(
              focusNode: field,
              labelText: 'Email',
              hintText: 'you@mail',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                BrutalCheckbox(value: true, onChanged: (_) {}),
                const SizedBox(width: 16),
                BrutalSwitch(value: true, onChanged: (_) {}),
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
    final own = BrutalThemeData.light();
    // The press and focus the look ships with are shown for comparison.
    const shipped = {
      'default',
      'press_sink',
      'focus_bar_button',
      'focus_bar_field',
    };
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(BrutalThemeData.lerp(own, theme, 1), theme, reason: option.id);
    }
  });

  for (final option in _options) {
    for (final brightness in Brightness.values) {
      final name = '${option.id}_${brightness.name}';
      testWidgets(
        '${option.id} by ${brightness.name} matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(420, 400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final button = FocusNode();
          final field = FocusNode();
          addTearDown(button.dispose);
          addTearDown(field.dispose);
          final base = brightness == Brightness.dark
              ? BrutalThemeData.dark()
              : BrutalThemeData.light();
          final theme = option.apply(base);
          await tester.pumpWidget(
            BrutalApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: _Panel(button: button, field: field),
            ),
          );
          await tester.pumpAndSettle();
          TestGesture? held;
          switch (option.shown) {
            case _Shown.rest:
              break;
            case _Shown.pressed:
              held = await tester.startGesture(
                tester.getCenter(find.byKey(const Key('main'))),
              );
            case _Shown.focusedButton:
              FocusManager.instance.highlightStrategy =
                  FocusHighlightStrategy.alwaysTraditional;
              button.requestFocus();
            case _Shown.focusedField:
              FocusManager.instance.highlightStrategy =
                  FocusHighlightStrategy.alwaysTraditional;
              field.requestFocus();
          }
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/options/$name.png'),
          );
          await held?.up();
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic;
          await tester.pumpAndSettle();
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
