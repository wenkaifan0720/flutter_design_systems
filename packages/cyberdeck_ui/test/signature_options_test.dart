// Each signature option of Cyberdeck's on a handful of parts, by night and
// by day: the options sheet (goldens/options). An untouched theme is the
// first, so each option reads against the look as it ships. Every case
// builds in the suite; the goldens are compared where they are recorded.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show RawCornerStyle, cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// What a golden shows the option in: at rest, or a part focused from the
/// keyboard.
enum _Shown { rest, focusedButton, focusedField }

typedef _Option = ({
  String id,
  _Shown shown,
  CyberdeckThemeData Function(CyberdeckThemeData theme) apply,
});

CyberdeckThemeData _lettering(CyberdeckThemeData t, CyberdeckLettering l) =>
    t.copyWith(textTheme: CyberdeckTextTheme.from(t.colors, lettering: l));

// An app's whole style through the theme, off-law on purpose (a round
// radius): one shape on every part, a side of 2 on the controls, 40 high
// controls, 28 choices and a 56 by 28 switch. Fills nested in a frame run
// concentric inside it.
CyberdeckThemeData _appStyle(CyberdeckThemeData t) {
  const shape = WidgetStatePropertyAll<OutlinedBorder?>(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
  );
  final side = WidgetStatePropertyAll<BorderSide?>(
    BorderSide(color: t.colors.edge, width: 2),
  );
  CyberdeckStyle control([Size? size]) => CyberdeckStyle(
    shape: shape,
    side: side,
    fixedSize: size == null ? null : WidgetStatePropertyAll(size),
  );
  const frame = CyberdeckStyle(shape: shape);
  return t.copyWith(
    buttonStyle: control(const Size.fromHeight(40)),
    primaryButtonStyle: control(const Size.fromHeight(40)),
    textFieldStyle: control(const Size.fromHeight(40)),
    segmentedButtonStyle: control(const Size.fromHeight(40)),
    chipStyle: control(),
    tagStyle: control(),
    checkboxStyle: control(const Size.square(28)),
    radioStyle: control(const Size.square(28)),
    switchStyle: control(const Size(56, 28)),
    tabBarStyle: frame,
    cardStyle: frame,
    dataFrameStyle: frame,
    listTileStyle: frame,
  );
}

final _options = <_Option>[
  (id: 'default', shown: _Shown.rest, apply: (t) => t),
  (id: 'app_style', shown: _Shown.rest, apply: _appStyle),
  for (final style in RawCornerStyle.values)
    if (style != RawCornerStyle.bevel)
      (
        id: 'cut_${style.name}',
        shown: _Shown.rest,
        apply: (t) => t.copyWith(cutStyle: style),
      ),
  for (final cuts in CyberdeckCuts.values.skip(1))
    (
      id: 'cuts_${cuts.name}',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(cuts: cuts),
    ),
  for (final line in CyberdeckLineStyle.values.skip(1))
    (
      id: 'line_${line.name}',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(lineStyle: line),
    ),
  (
    id: 'stroke_2',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(shapeScheme: t.shapeScheme.copyWith(stroke: 2)),
  ),
  for (final kind in CyberdeckGridKind.values.skip(1))
    (
      id: 'grid_${kind.name}',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(
        effects: t.effects.copyWith(grid: CyberdeckGrid(kind: kind)),
      ),
    ),
  (
    id: 'grid_scanlines',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      effects: t.effects.copyWith(grid: const CyberdeckGrid(scanlines: true)),
    ),
  ),
  (
    id: 'grid_fine_faint',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      effects: t.effects.copyWith(
        grid: const CyberdeckGrid(pitch: 16, strength: 0.5, nodes: false),
      ),
    ),
  ),
  (
    id: 'stripes_30_wide',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      effects: t.effects.copyWith(
        stripes: const CyberdeckStripes(angle: 30, width: 10, gap: 6),
      ),
    ),
  ),
  (
    id: 'stripes_mark_ink',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(
      effects: t.effects.copyWith(
        stripes: CyberdeckStripes(color: t.colors.mark),
      ),
    ),
  ),
  (
    id: 'effects_quiet',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(effects: CyberdeckEffects.quiet),
  ),
  (
    id: 'effects_plain',
    shown: _Shown.rest,
    apply: (t) => t.copyWith(effects: CyberdeckEffects.plain),
  ),
  for (final selection in CyberdeckSelection.values.skip(1))
    (
      id: 'selection_${selection.name}',
      shown: _Shown.rest,
      apply: (t) => t.copyWith(selection: selection),
    ),
  for (final focus in CyberdeckFocus.values) ...[
    (
      id: 'focus_${focus.name}_button',
      shown: _Shown.focusedButton,
      apply: (t) => t.copyWith(focusIndicator: focus),
    ),
    (
      id: 'focus_${focus.name}_field',
      shown: _Shown.focusedField,
      apply: (t) => t.copyWith(focusIndicator: focus),
    ),
  ],
  (
    id: 'lettering_as_written',
    shown: _Shown.rest,
    apply: (t) => _lettering(t, const CyberdeckLettering(capitals: false)),
  ),
  (
    id: 'lettering_normal_width',
    shown: _Shown.rest,
    apply: (t) => _lettering(t, const CyberdeckLettering(condensed: 0)),
  ),
  (
    id: 'lettering_tracked',
    shown: _Shown.rest,
    apply: (t) => _lettering(t, const CyberdeckLettering(tracking: 1.6)),
  ),
];

class _Panel extends StatelessWidget {
  const _Panel({required this.button, required this.field});

  final FocusNode button;
  final FocusNode field;

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CyberdeckSectionHeader(index: Text('01'), title: Text('Relay')),
        const SizedBox(height: 16),
        Row(
          children: [
            CyberdeckButton.primary(
              onPressed: () {},
              child: const Text('Engage'),
            ),
            const SizedBox(width: 12),
            CyberdeckButton(
              focusNode: button,
              onPressed: () {},
              child: const Text('Abort'),
            ),
            const SizedBox(width: 12),
            CyberdeckChip(
              label: const Text('Linked'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CyberdeckCheckbox(value: true, onChanged: (_) {}),
            const SizedBox(width: 8),
            CyberdeckCheckbox(value: false, onChanged: (_) {}),
            const SizedBox(width: 16),
            CyberdeckRadio<int>(value: 0, groupValue: 0, onChanged: (_) {}),
            const SizedBox(width: 8),
            CyberdeckRadio<int>(value: 1, groupValue: 0, onChanged: (_) {}),
            const SizedBox(width: 16),
            CyberdeckSwitch(value: true, onChanged: (_) {}),
            const SizedBox(width: 16),
            const CyberdeckTag(label: Text('Armed')),
          ],
        ),
        const SizedBox(height: 16),
        CyberdeckTabBar(
          tabs: const [Text('Logs'), Text('Nodes'), Text('Keys')],
          selectedIndex: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        // A nested fill at its frame's corner: the chosen segment.
        CyberdeckSegmentedButton<int>(
          segments: const [
            CyberdeckSegment(value: 0, label: Text('Scan')),
            CyberdeckSegment(value: 1, label: Text('Trace')),
            CyberdeckSegment(value: 2, label: Text('Purge')),
          ],
          value: 0,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const CyberdeckCard(
          hero: true,
          child: Text('Uplink holds at 98 percent'),
        ),
        const SizedBox(height: 16),
        CyberdeckTextField(focusNode: field, labelText: 'Callsign'),
        const SizedBox(height: 16),
        // Rows nested in a frame: the chosen one at the frame's corner.
        CyberdeckDataFrame(
          children: [
            CyberdeckListTile(
              index: const Text('07'),
              title: const Text('Relay seven'),
              selected: true,
              onTap: () {},
            ),
            CyberdeckListTile(
              index: const Text('08'),
              title: const Text('Relay eight'),
              onTap: () {},
            ),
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
        tester.view.physicalSize = const Size(1440, 1560);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final button = FocusNode();
        final field = FocusNode();
        addTearDown(button.dispose);
        addTearDown(field.dispose);
        await tester.pumpWidget(
          CyberdeckApp(
            debugShowCheckedModeBanner: false,
            theme: option.apply(CyberdeckThemeData.day()),
            darkTheme: option.apply(CyberdeckThemeData.night()),
            brightness: brightness,
            home: _Panel(button: button, field: field),
          ),
        );
        if (option.shown != _Shown.rest) {
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          addTearDown(
            () => FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.automatic,
          );
          (option.shown == _Shown.focusedButton ? button : field)
              .requestFocus();
        }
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
