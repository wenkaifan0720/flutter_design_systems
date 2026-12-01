// Every preset in example/lib/presets opens Roomtone by day and by night, on a phone and on a desk, without an exception,
// and sets what its doc says it does. Its goldens are the presets sheet: the default and each preset on the same
// screens, and a console strip (three knobs, a key row, a lamp, the cheeks when the preset has them). `flutter test --update-goldens --tags goldens test/presets_test.dart` records them.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import '../example/lib/kit_gallery/roomtone/roomtone.dart';
import '../example/lib/presets/presets.dart';
import 'palettes.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// The default and every preset, by name, each in its own colours.
final List<(String, StudioThemeData Function(Brightness))> _shown = [
  ('Default', (b) => StudioThemeData.anodised(b)),
  for (final p in studioPresets) (p.name, (b) => presetTheme(p, b)),
];

/// The palettes each preset's style is also shot in: the look's own and one other.
const _palettesWorn = ['anodised', 'cobalt'];

/// The screens shot: a chosen row and chip on the library, a chosen tab on an episode, the panel's knobs, lamps and
/// readouts on the recorder.
const _screens = [
  ('library', RoomtonePlace.library, null),
  ('episode', RoomtonePlace.library, RoomtoneScene.episode),
  ('record', RoomtonePlace.record, null),
];

/// A console strip: three labelled knobs and a lamp over a key row, on a panel, so a preset's hardware reads beside its
/// screens.
class _ConsoleStrip extends StatelessWidget {
  const _ConsoleStrip();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: StudioPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (label, value) in const [
                ('Gain', 0.35),
                ('Tone', 0.6),
                ('Level', 0.8),
              ]) ...[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StudioLegend(Text(label)),
                    const SizedBox(height: 6),
                    SizedBox.square(
                      dimension: 56,
                      child: StudioKnob(value: value, onChanged: (_) {}),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
              ],
              const Spacer(),
              const StudioLamp(on: true),
              const SizedBox(width: 10),
              const StudioLamp(on: false),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              StudioButton(const Text('Rec'), onPressed: () {}),
              const SizedBox(width: 6),
              StudioButton(const Text('Mute'), onPressed: () {}),
              const SizedBox(width: 6),
              StudioButton(const Text('Solo'), onPressed: () {}),
              const Spacer(),
              StudioTransportKey(
                icon: const Icon(LucideIcons.play),
                tooltip: 'Play',
                lit: true,
                size: 44,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

String _slug(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

void main() {
  setUpAll(studioLoadFonts);

  for (final (name, build) in _shown) {
    for (final b in Brightness.values) {
      final mode = b == Brightness.light ? 'day' : 'night';
      Widget strip() => StudioApp(
        debugShowCheckedModeBanner: false,
        theme: build(Brightness.light),
        darkTheme: build(Brightness.dark),
        brightness: b,
        home: const StudioScreen(body: _ConsoleStrip()),
      );
      Future<void> openStrip(WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 210) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(strip());
        await tester.pump(const Duration(milliseconds: 400));
      }

      testWidgets('$name console strip by $mode builds', (tester) async {
        await openStrip(tester);
        expect(tester.takeException(), isNull);
      });
      testWidgets('$name console strip by $mode matches its golden', (
        tester,
      ) async {
        if (!_recorded) return;
        await openStrip(tester);
        await expectLater(
          find.byType(StudioApp),
          matchesGoldenFile('goldens/presets/${_slug(name)}_strip_$mode.png'),
        );
      }, tags: const ['goldens']);
      for (final width in const [390.0, 1440.0]) {
        for (final (id, place, scene) in _screens) {
          Widget app() => RoomtoneApp(
            initialPlace: place,
            initialScene: scene,
            initialAppearance: b == Brightness.dark
                ? RoomtoneAppearance.dark
                : RoomtoneAppearance.light,
            theme: build,
          );
          Future<void> open(WidgetTester tester) async {
            // Shot at twice the pixels, so the sheet shows each screen sharp at its own size.
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(app());
            await tester.pumpAndSettle();
          }

          testWidgets('$name opens $id by $mode at ${width.toInt()}', (
            tester,
          ) async {
            await open(tester);
            expect(tester.takeException(), isNull);
          });
          testWidgets(
            '$name on $id by $mode at ${width.toInt()} matches its golden',
            (tester) async {
              if (!_recorded) return;
              await open(tester);
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile(
                  'goldens/presets/${_slug(name)}_${id}_${width.toInt()}_$mode.png',
                ),
              );
            },
            tags: const ['goldens'],
          );
        }
      }
    }
  }

  for (final p in studioPresets) {
    for (final id in _palettesWorn) {
      for (final b in Brightness.values) {
        final mode = b == Brightness.light ? 'day' : 'night';
        testWidgets(
          '${p.name} in $id on library by $mode at 390 matches its golden',
          (tester) async {
            if (!_recorded) return;
            tester.view.physicalSize = const Size(390, 844) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              RoomtoneApp(
                initialPlace: RoomtonePlace.library,
                initialAppearance: b == Brightness.dark
                    ? RoomtoneAppearance.dark
                    : RoomtoneAppearance.light,
                theme: (b) =>
                    presetTheme(p, b, colors: paletteTheme(id, b).colors),
              ),
            );
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile(
                'goldens/presets/${_slug(p.name)}_in_${id}_library_390_$mode.png',
              ),
            );
          },
          tags: const ['goldens'],
        );
      }
    }
  }

  test("a preset's style keeps the colours it is given", () {
    for (final p in studioPresets) {
      for (final b in Brightness.values) {
        final worn = paletteTheme('cobalt', b).colors;
        final t = presetTheme(p, b, colors: worn);
        expect(t.colors.indicator, worn.indicator, reason: p.name);
        expect(t.colors.panel, worn.panel, reason: p.name);
      }
    }
  });

  test('each preset sets what it says', () {
    for (final b in Brightness.values) {
      final desk = presetTheme(broadcastDesk, b);
      expect(desk.panel, StudioPanelMaterial.anodised);
      expect(desk.display.ink, const Color(0xFFFFB347));
      expect(desk.knob, StudioKnobForm.encoder);
      expect(desk.key, StudioKeyForm.mechanical);
      expect(desk.legend, StudioLegendPrint.engraved);
      expect(desk.lamp, StudioLampForm.square);
      expect(desk.density, StudioDensity.compact);

      final amp = presetTheme(valveAmp, b);
      expect(amp.panel.cheeks, StudioPanelMaterial.walnut);
      expect(amp.knob.bar, isTrue);
      expect(amp.lamp.faceted, isTrue);

      final keys = presetTheme(synth, b);
      expect(keys.display.figures, StudioFigures.segments);
      expect(keys.key, StudioKeyForm.rubberPad);
      expect(keys.legend, StudioLegendPrint.backlit);

      final bench = presetTheme(labBench, b);
      expect(bench.display, StudioDisplayTech.lcd);
      expect(bench.knob.skirt, isTrue);
      expect(bench.lamp.shape, StudioLampShape.ring);

      expect(presetTheme(hiFi, b).panel.cheeks, StudioPanelMaterial.teak);
      expect(presetTheme(hiFi, b).knob, StudioKnobForm.fluted);

      expect(presetTheme(fieldRecorder, b).display, StudioDisplayTech.oled);
      expect(presetTheme(fieldRecorder, b).knob, StudioKnobForm.smooth);
    }
  });

  test('across the presets every signature option appears', () {
    final themes = [for (final (_, build) in _shown) build(Brightness.light)];
    expect({
      for (final t in themes) t.panel.copyWith(cheeks: null).grain,
    }, StudioGrain.values.toSet());
    for (final material in [
      StudioPanelMaterial.brushed,
      StudioPanelMaterial.anodised,
      StudioPanelMaterial.beadBlasted,
      StudioPanelMaterial.mattePlastic,
      StudioPanelMaterial.powderCoat,
    ]) {
      expect(
        themes.any(
          (t) =>
              t.panel.grain == material.grain &&
              t.panel.grainStrength == material.grainStrength &&
              t.panel.sheen == material.sheen,
        ),
        isTrue,
        reason: '$material',
      );
    }
    expect(
      {for (final t in themes) t.panel.cheeks},
      containsAll([null, StudioPanelMaterial.walnut, StudioPanelMaterial.teak]),
    );
    // A display by its glass and figures: a preset may light it in its own ink.
    expect(
      {for (final t in themes) (t.display.glassTone, t.display.figures)},
      containsAll([
        for (final d in [
          StudioDisplayTech.glass,
          StudioDisplayTech.lcd,
          StudioDisplayTech.vfd,
          StudioDisplayTech.ledSegment,
          StudioDisplayTech.oled,
        ])
          (d.glassTone, d.figures),
      ]),
    );
    expect(
      {for (final t in themes) t.knob},
      containsAll([
        StudioKnobForm.standard,
        StudioKnobForm.smooth,
        StudioKnobForm.knurled,
        StudioKnobForm.fluted,
        StudioKnobForm.chickenHead,
        StudioKnobForm.skirted,
        StudioKnobForm.encoder,
      ]),
    );
    expect(
      {for (final t in themes) t.key},
      containsAll([
        StudioKeyForm.cap,
        StudioKeyForm.rubberPad,
        StudioKeyForm.membrane,
        StudioKeyForm.mechanical,
      ]),
    );
    expect({
      for (final t in themes) t.legend,
    }, StudioLegendPrint.values.toSet());
    expect(
      {for (final t in themes) t.lamp},
      containsAll([
        StudioLampForm.round,
        StudioLampForm.square,
        StudioLampForm.bar,
        StudioLampForm.ring,
        StudioLampForm.jewel,
      ]),
    );
  });
}
