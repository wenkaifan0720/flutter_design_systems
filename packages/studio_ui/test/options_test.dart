// Each signature option drawn on a few parts (a panel with its legend and lamps, two readouts, a knob, two keys and a
// transport key), by day and by night: the options sheet. `flutter test --update-goldens --tags goldens
// test/options_test.dart` records them; untagged, each option builds without an exception.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

typedef _Option = ({
  String group,
  String name,
  StudioThemeData Function(StudioThemeData base) apply,
});

final List<_Option> _options = [
  for (final (name, panel) in [
    ('brushed', StudioPanelMaterial.brushed),
    ('anodised', StudioPanelMaterial.anodised),
    ('bead blasted', StudioPanelMaterial.beadBlasted),
    ('matte plastic', StudioPanelMaterial.mattePlastic),
    ('powder coat', StudioPanelMaterial.powderCoat),
    (
      'walnut cheeks',
      StudioPanelMaterial.powderCoat.copyWith(
        cheeks: StudioPanelMaterial.walnut,
      ),
    ),
    (
      'teak cheeks',
      StudioPanelMaterial.brushed.copyWith(cheeks: StudioPanelMaterial.teak),
    ),
  ])
    (group: 'panel', name: name, apply: (t) => t.copyWith(panel: panel)),
  for (final (name, display) in [
    ('glass', StudioDisplayTech.glass),
    ('lcd', StudioDisplayTech.lcd),
    ('vfd', StudioDisplayTech.vfd),
    ('led segment', StudioDisplayTech.ledSegment),
    ('oled', StudioDisplayTech.oled),
  ])
    (group: 'display', name: name, apply: (t) => t.copyWith(display: display)),
  for (final (name, knob) in [
    ('standard', StudioKnobForm.standard),
    ('smooth', StudioKnobForm.smooth),
    ('knurled', StudioKnobForm.knurled),
    ('fluted', StudioKnobForm.fluted),
    ('chicken head', StudioKnobForm.chickenHead),
    ('skirted', StudioKnobForm.skirted),
    ('encoder', StudioKnobForm.encoder),
  ])
    (group: 'knob', name: name, apply: (t) => t.copyWith(knob: knob)),
  for (final (name, key) in [
    ('cap', StudioKeyForm.cap),
    ('rubber pad', StudioKeyForm.rubberPad),
    ('membrane', StudioKeyForm.membrane),
    ('mechanical', StudioKeyForm.mechanical),
  ])
    (group: 'key', name: name, apply: (t) => t.copyWith(key: key)),
  for (final legend in StudioLegendPrint.values)
    (
      group: 'legend',
      name: legend.name,
      apply: (t) => t.copyWith(legend: legend),
    ),
  for (final (name, lamp) in [
    ('round', StudioLampForm.round),
    ('square', StudioLampForm.square),
    ('bar', StudioLampForm.bar),
    ('ring', StudioLampForm.ring),
    ('jewel', StudioLampForm.jewel),
  ])
    (group: 'lamp', name: name, apply: (t) => t.copyWith(lamp: lamp)),
];

class _Scene extends StatelessWidget {
  const _Scene();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: StudioPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              StudioLegend(Text('Input level')),
              Spacer(),
              StudioLamp(on: true),
              SizedBox(width: 10),
              StudioLamp(on: false),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const StudioReadout('12:34'),
              const SizedBox(width: 8),
              const StudioReadout('-6.5', unit: Text('dB')),
              const Spacer(),
              SizedBox.square(
                dimension: 64,
                child: StudioKnob(value: 0.35, onChanged: (_) {}),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              StudioButton(const Text('Record'), onPressed: () {}),
              const SizedBox(width: 8),
              StudioButton(const Text('Stop'), onPressed: () {}),
              const Spacer(),
              StudioTransportKey(
                icon: const Icon(LucideIcons.play),
                tooltip: 'Play',
                lit: true,
                size: 48,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// Round keys up close: the transport key lit and at rest, a circle icon button and a stadium button. A key form's
// face, walls and dish follow the round.
class _RoundKeys extends StatelessWidget {
  const _RoundKeys();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudioTransportKey(
          icon: const Icon(LucideIcons.play),
          tooltip: 'Play',
          lit: true,
          size: 64,
          onPressed: () {},
        ),
        const SizedBox(width: 12),
        StudioTransportKey(
          icon: const Icon(LucideIcons.square),
          tooltip: 'Stop',
          size: 64,
          onPressed: () {},
        ),
        const SizedBox(width: 12),
        StudioIconButton(
          icon: const Icon(LucideIcons.skipForward),
          tooltip: 'Next',
          style: const StudioStyle(
            shape: WidgetStatePropertyAll(CircleBorder()),
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 12),
        StudioButton(
          const Text('Loop'),
          style: const StudioStyle(
            shape: WidgetStatePropertyAll(StadiumBorder()),
          ),
          onPressed: () {},
        ),
      ],
    ),
  );
}

Widget _app(
  StudioThemeData theme,
  Brightness brightness, [
  Widget body = const _Scene(),
]) => StudioApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  darkTheme: theme,
  brightness: brightness,
  home: StudioScreen(body: body),
);

String _slug(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

void main() {
  setUpAll(studioLoadFonts);

  for (final o in _options) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      StudioThemeData theme() => o.apply(
        b == Brightness.light
            ? StudioThemeData.light()
            : StudioThemeData.dark(),
      );
      testWidgets('${o.group}: ${o.name} by $mode builds', (tester) async {
        // At 2x, as an app on a high-density screen shows it.
        tester.view.physicalSize = const Size(420, 300) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(theme(), b));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });
      testWidgets('${o.group}: ${o.name} by $mode matches its golden', (
        tester,
      ) async {
        if (!_recorded) return;
        // At 2x, as an app on a high-density screen shows it.
        tester.view.physicalSize = const Size(420, 300) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(theme(), b));
        await tester.pump(const Duration(milliseconds: 400));
        await expectLater(
          find.byType(StudioApp),
          matchesGoldenFile(
            'goldens/options/${_slug(o.group)}/${_slug(o.name)}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  for (final (name, key) in [
    ('cap', StudioKeyForm.cap),
    ('rubber pad', StudioKeyForm.rubberPad),
    ('membrane', StudioKeyForm.membrane),
    ('mechanical', StudioKeyForm.mechanical),
  ]) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      testWidgets('key: $name on round keys by $mode matches its golden', (
        tester,
      ) async {
        // At 2x, as an app on a high-density screen shows it.
        tester.view.physicalSize = const Size(420, 110) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final base = b == Brightness.light
            ? StudioThemeData.light()
            : StudioThemeData.dark();
        await tester.pumpWidget(
          _app(base.copyWith(key: key), b, const _RoundKeys()),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(StudioApp),
          matchesGoldenFile(
            'goldens/options/key_round/${_slug(name)}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  test('the options change what they say', () {
    final day = StudioThemeData.light();
    expect(
      day.copyWith(display: StudioDisplayTech.lcd).colors.readout,
      StudioDisplayTech.lcd.glassTone,
    );
    expect(
      day
          .copyWith(display: StudioDisplayTech.lcd)
          .copyWith(display: StudioDisplayTech.glass)
          .colors,
      day.colors,
    );
    expect(
      StudioThemeData.lerp(
        day,
        day.copyWith(knob: StudioKnobForm.knurled),
        1,
      ).knob,
      StudioKnobForm.knurled,
    );
    expect(
      day.copyWith(lamp: StudioLampForm.ring).lamp.shape,
      StudioLampShape.ring,
    );
  });
}
