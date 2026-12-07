// SketchEffects: full is the look as drawn (and the default); each knob
// moves its own layer and no other; and in every preset the laws hold:
// focus inside a small control's face, marks at 3:1 on the flat tints, and
// a finger's 40 dp reach on every part.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:sketch_ui/src/sketch/parts/fonts.dart';

import 'palettes.dart';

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

final _shot = GlobalKey();

SketchThemeData _theme(SketchEffects fx, {Brightness b = Brightness.light}) =>
    SketchThemeData.of(b).copyWith(effects: fx);

Widget _part(SketchThemeData theme, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: sketchPageTransitions,
    ),
  ),
  builder: (context, page) => SketchTheme(data: theme, child: page!),
  home: ColoredBox(
    color: theme.colors.paper,
    child: Center(
      child: RepaintBoundary(key: _shot, child: child),
    ),
  ),
);

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  image.dispose();
  return bytes.buffer.asUint8List();
}

Future<Uint8List> _shoot(
  WidgetTester tester,
  SketchEffects fx,
  Widget part,
) async {
  await tester.pumpWidget(_part(_theme(fx), part));
  await tester.pumpAndSettle();
  return _pixels(tester);
}

int _moved(Uint8List a, Uint8List b) {
  var n = 0;
  for (var i = 0; i < math.min(a.length, b.length); i += 4) {
    var d = 0;
    for (var k = 0; k < 4; k++) {
      d = math.max(d, (a[i + k] - b[i + k]).abs());
    }
    if (d > 8) n++;
  }
  return n + (a.length - b.length).abs() ~/ 4;
}

double _luminance(Color c) {
  double l(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * l(c.r) + 0.7152 * l(c.g) + 0.0722 * l(c.b);
}

double _contrast(Color a, Color b) {
  final x = _luminance(a), y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void _none() {}

Widget get _plainKey =>
    const SketchButton(onPressed: _none, child: Text('Cancel'));
Widget get _chosenChip => SketchChip(
  label: const Text('Reading'),
  selected: true,
  onSelected: (_) {},
);
Widget get _wordsKey =>
    const SketchButton.text(onPressed: _none, child: Text('Details'));
Widget _switch(bool on) =>
    SketchSwitch(value: on, onChanged: (_) {}, semanticLabel: 'Remind');
Widget get _bar => const SizedBox(
  width: 240,
  child: SketchProgressBar(value: 0.6, semanticLabel: 'Read'),
);

void main() {
  setUpAll(_loadFonts);

  group('SketchEffects', () {
    test('full is the default, and the look as drawn', () {
      expect(SketchThemeData.light().effects, SketchEffects.full);
      expect(SketchThemeData.dark().effects, SketchEffects.full);
      expect(SketchEffects.full.copyWith(), SketchEffects.full);
      expect(SketchEffects.full.presetName, 'full');
      expect(SketchEffects.quiet.presetName, 'quiet');
      expect(SketchEffects.plain.presetName, 'plain');
    });

    test('copyWith moves one knob; lerp runs the strengths', () {
      final mixed = SketchEffects.quiet.copyWith(hatch: SketchHatch.dense);
      expect(mixed.hatch, SketchHatch.dense);
      expect(mixed.secondPass, SketchSecondPass.close);
      expect(mixed.presetName, isNull);
      final half = SketchEffects.lerp(
        SketchEffects.full,
        SketchEffects.plain,
        0.5,
      );
      expect(half.wobble, closeTo(0.5, 1e-9));
      expect(half.overshoot, closeTo(0.5, 1e-9));
      expect(
        SketchEffects.lerp(
          SketchEffects.full,
          SketchEffects.plain,
          0.4,
        ).secondPass,
        SketchSecondPass.apart,
      );
      expect(
        SketchEffects.lerp(
          SketchEffects.full,
          SketchEffects.plain,
          0.6,
        ).secondPass,
        SketchSecondPass.off,
      );
      final theme = SketchThemeData.lerp(
        _theme(SketchEffects.full),
        _theme(SketchEffects.plain),
        1,
      );
      expect(theme.effects, SketchEffects.plain);
    });

    test('plain draws with a ruler; the knobs run as given', () {
      expect(SketchEffects.plain.line, 0);
      expect(const SketchEffects(wobble: 3).line, 3);
      expect(const SketchEffects(overshoot: 2).past, 2);
    });

    test('its diagnostics name only what moved', () {
      List<String> shown(SketchEffects fx) => [
        for (final p in fx.toDiagnosticsNode().getProperties())
          if (!p.isFiltered(DiagnosticLevel.info)) p.name ?? '',
      ];
      expect(shown(SketchEffects.full), isEmpty);
      expect(
        shown(SketchEffects.plain),
        containsAll(['wobble', 'overshoot', 'secondPass', 'hatch']),
      );
      expect(shown(SketchEffects.full.copyWith(tilt: false)), ['tilt']);
    });
  });

  group('one knob, one layer', () {
    Future<void> moves(
      WidgetTester tester,
      Widget part,
      SketchEffects fx, {
      required bool expected,
    }) async {
      _size(tester);
      // Room round the part, so a line run past its corner is in the shot.
      final room = Padding(padding: const EdgeInsets.all(8), child: part);
      final full = await _shoot(tester, SketchEffects.full, room);
      final turned = await _shoot(tester, fx, room);
      final n = _moved(full, turned);
      expected
          ? expect(n, greaterThan(8), reason: 'the layer moves')
          : expect(n, 0, reason: 'nothing else moves');
    }

    testWidgets('wobble: a drawn line calms; a part with none holds', (
      tester,
    ) async {
      const fx = SketchEffects(wobble: 0);
      await moves(tester, _plainKey, fx, expected: true);
      await moves(tester, _wordsKey, fx, expected: false);
    });

    testWidgets('overshoot: a square corner closes; a round part holds', (
      tester,
    ) async {
      const fx = SketchEffects(overshoot: 0);
      await moves(tester, _plainKey, fx, expected: true);
      await moves(tester, _switch(false), fx, expected: false);
    });

    for (final pass in [SketchSecondPass.close, SketchSecondPass.off]) {
      testWidgets(
        'second pass ${pass.name}: emphasis changes; a plain line holds',
        (tester) async {
          final fx = SketchEffects(secondPass: pass);
          await moves(tester, _chosenChip, fx, expected: true);
          await moves(tester, _plainKey, fx, expected: false);
        },
      );
    }

    for (final (name, hatch) in [
      ('sparse', SketchHatch.sparse),
      ('flat', SketchHatch.flat),
      ('cross', const SketchHatch(pattern: SketchHatchPattern.crossHatch)),
      ('zigzag', const SketchHatch(pattern: SketchHatchPattern.zigzag)),
      ('dots', const SketchHatch(pattern: SketchHatchPattern.dots)),
      ('dashed', const SketchHatch(pattern: SketchHatchPattern.dashed)),
      ('upright', const SketchHatch(angle: 90)),
    ]) {
      testWidgets('hatch $name: hatched patches change; a key holds', (
        tester,
      ) async {
        final fx = SketchEffects(hatch: hatch);
        await moves(tester, _switch(true), fx, expected: true);
        await moves(tester, _bar, fx, expected: true);
        await moves(tester, _plainKey, fx, expected: false);
      });
    }

    testWidgets('draw-on: a tick appears whole; at rest the same', (
      tester,
    ) async {
      _size(tester);
      Future<Uint8List> midway(SketchEffects fx) async {
        Widget box(bool v) => _part(
          _theme(fx),
          SketchCheckbox(value: v, onChanged: (_) {}, semanticLabel: 'Lent'),
        );
        await tester.pumpWidget(box(false));
        await tester.pumpAndSettle();
        await tester.pumpWidget(box(true));
        await tester.pump(const Duration(milliseconds: 30));
        return _pixels(tester);
      }

      final drawing = await midway(SketchEffects.full);
      final whole = await midway(const SketchEffects(drawOn: false));
      expect(_moved(drawing, whole), greaterThan(4));
      await tester.pumpAndSettle();
      final restOff = await _pixels(tester);
      await tester.pumpWidget(
        _part(
          _theme(SketchEffects.full),
          SketchCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Lent'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_moved(await _pixels(tester), restOff), 0);
    });

    testWidgets('page travel: a new page fades in place; it still fades', (
      tester,
    ) async {
      _size(tester);
      Future<(Offset, double)> midway(SketchEffects fx) async {
        final nav = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            theme: ThemeData(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: sketchPageTransitions,
              ),
            ),
            builder: (context, page) =>
                SketchTheme(data: _theme(fx), child: page!),
            home: const SizedBox.expand(),
          ),
        );
        nav.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Center(child: Text('Second')),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        final at = tester.getTopLeft(find.text('Second'));
        final fading = tester
            .widgetList<Opacity>(
              find.ancestor(
                of: find.text('Second'),
                matching: find.byType(Opacity),
              ),
            )
            .map((o) => o.opacity)
            .reduce(math.min);
        await tester.pumpAndSettle();
        final rest = tester.getTopLeft(find.text('Second'));
        return (at - rest, fading);
      }

      final (travelled, fadingFull) = await midway(SketchEffects.full);
      final (stood, fadingStill) = await midway(
        const SketchEffects(pageTravel: false),
      );
      expect(travelled.distance, greaterThan(0.5));
      expect(stood.distance, lessThan(0.01));
      expect(fadingFull, lessThan(1));
      expect(fadingStill, lessThan(1));
    });

    testWidgets('tilt: a dialog only settles; it still settles', (
      tester,
    ) async {
      _size(tester);
      Future<(bool, bool)> midway(SketchEffects fx) async {
        final at = GlobalKey();
        await tester.pumpWidget(
          _part(_theme(fx), SizedBox(key: at, width: 10, height: 10)),
        );
        unawaited(
          showSketchDialog<void>(
            context: at.currentContext!,
            builder: (_) =>
                const SketchDialog(title: Text('Remove this book?')),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        final transforms = tester
            .widgetList<Transform>(find.byType(Transform))
            .map((t) => t.transform.storage)
            .toList();
        final turned = transforms.any((m) => m[1].abs() > 1e-6);
        final moved = transforms.any((m) => m[13].abs() > 1e-6);
        await tester.pumpAndSettle();
        Navigator.of(at.currentContext!, rootNavigator: true).pop();
        await tester.pumpAndSettle();
        return (turned, moved);
      }

      expect(await midway(SketchEffects.full), (true, true));
      expect(await midway(const SketchEffects(tilt: false)), (false, true));
    });
  });

  group('laws in every preset', () {
    for (final MapEntry(key: name, value: fx)
        in SketchEffects.presets.entries) {
      testWidgets('$name: focus shows inside the face of a small control', (
        tester,
      ) async {
        _size(tester);
        for (final (i, (part, face)) in [
          (
            SketchCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const Size(20, 20),
          ),
          (
            SketchCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const Size(20, 20),
          ),
          (_switch(false), const Size(50, 28)),
        ].indexed) {
          await tester.pumpWidget(
            _part(_theme(fx), KeyedSubtree(key: ValueKey(i), child: part)),
          );
          await tester.pumpAndSettle();
          final rest = await _pixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final focused = await _pixels(tester);
          final box = tester.getSize(find.byKey(_shot));
          final inside = Rect.fromCenter(
            center: box.center(Offset.zero),
            width: face.width,
            height: face.height,
          ).inflate(1.5);
          var shown = 0, outside = 0;
          for (var i = 0; i < rest.length; i += 4) {
            var d = 0;
            for (var k = 0; k < 4; k++) {
              d = math.max(d, (rest[i + k] - focused[i + k]).abs());
            }
            if (d <= 8) continue;
            final p = i ~/ 4;
            final at = Offset(
              (p % box.width.toInt()) + 0.5,
              (p ~/ box.width.toInt()) + 0.5,
            );
            inside.contains(at) ? shown++ : outside++;
          }
          expect(shown, greaterThan(12), reason: 'focus shows');
          expect(outside, 0, reason: 'focus stays in the face');
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
        }
      });

      testWidgets('$name: every part answers a finger 19.5 dp off its middle', (
        tester,
      ) async {
        _size(tester);
        var taps = 0;
        void tap() => taps++;
        final parts = <Widget>[
          SketchButton(onPressed: tap, child: const Text('Cancel')),
          SketchButton.primary(onPressed: tap, child: const Text('Save')),
          SketchIconButton(
            icon: const Icon(Icons.star),
            semanticLabel: 'Star',
            onPressed: tap,
          ),
          SketchCheckbox(
            value: false,
            onChanged: (_) => tap(),
            semanticLabel: 'Lent',
          ),
          SketchSwitch(
            value: false,
            onChanged: (_) => tap(),
            semanticLabel: 'Remind',
          ),
          SketchChip(
            label: const Text('Reading'),
            selected: false,
            onSelected: (_) => tap(),
          ),
        ];
        for (final part in parts) {
          for (final dy in const [-19.5, 19.5]) {
            await tester.pumpWidget(_part(_theme(fx), part));
            await tester.pumpAndSettle();
            final before = taps;
            await tester.tapAt(
              tester.getCenter(find.byKey(_shot)) + Offset(0, dy),
            );
            await tester.pumpAndSettle();
            expect(taps, before + 1, reason: '${part.runtimeType} at $dy');
          }
        }
      });
    }

    test('a flat track keeps the thumb at 3:1, a flat bar its ink', () {
      for (final id in inkIds) {
        for (final b in Brightness.values) {
          final c = inkColors(id, b);
          final hatch = c.accent.withValues(alpha: c.accent.a * 0.75);
          final track = Color.alphaBlend(
            hatch.withValues(
              alpha: hatch.a * SketchDecorationPainter.flatShare,
            ),
            c.surface,
          );
          expect(
            _contrast(c.accent, track),
            greaterThanOrEqualTo(3),
            reason: '$id ${b.name}: the thumb on a flat track',
          );
          expect(
            _contrast(c.accent, c.sunk),
            greaterThanOrEqualTo(3),
            reason: '$id ${b.name}: a flat bar on its paper',
          );
        }
      }
    });
  });
}
