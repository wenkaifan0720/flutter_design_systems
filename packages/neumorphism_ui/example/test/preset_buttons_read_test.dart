// Every preset, by day and by night: on every kind of button (the act, the plain key, the text key, the icon key and the
// round act) the words, or the glyph, read apart from the face they stand on, as painted. A check on the example's own
// presets, not a rule of the package: an app's colours are drawn as it gives them.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui_example/presets/neumorphic_presets.dart';

void _none() {}

const _shot = ValueKey('buttons');

/// The kinds of button, each by the words or glyph it shows.
final _kinds = <(String, Widget)>[
  (
    'filled',
    const NeumorphicButton.filled(
      icon: Icon(NeumorphicGlyphs.check),
      onPressed: _none,
      child: Text('Save'),
    ),
  ),
  ('plain', const NeumorphicButton(onPressed: _none, child: Text('Cancel'))),
  ('text', const NeumorphicButton.text(onPressed: _none, child: Text('Skip'))),
  (
    'icon',
    const NeumorphicIconButton(
      Icon(NeumorphicGlyphs.settings),
      semanticLabel: 'Settings',
      onPressed: _none,
    ),
  ),
  (
    'round act',
    const NeumorphicRoundButton.filled(
      Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: _none,
    ),
  ),
];

/// WCAG 2's contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// The colour the words or glyph in [rich] are drawn in.
Color _ink(RichText rich) {
  Color? found;
  rich.text.visitChildren((span) {
    final color = span.style?.color;
    if (span is TextSpan && (span.text ?? '').trim().isNotEmpty) {
      found ??= color;
    }
    return found == null;
  });
  return found ?? rich.text.style!.color!;
}

/// How the words or glyph of the button keyed [kind] read on the face behind them, as painted: the worst ratio over
/// the face just above and just below them, across their width.
double _worst(
  WidgetTester tester,
  ByteData pixels,
  int width,
  RenderBox shot,
  String kind,
) {
  final button = find.byKey(ValueKey(kind));
  final words = find
      .descendant(of: button, matching: find.byType(RichText))
      .last;
  final rich = tester.widget<RichText>(words);
  final ink = _ink(rich);
  final box = tester.renderObject<RenderBox>(words);
  final rect = shot.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  var worst = double.infinity;
  for (final y in [rect.top - 3, rect.bottom + 3]) {
    for (var x = rect.left + 1; x < rect.right - 1; x++) {
      final i = (y.round() * width + x.round()) * 4;
      final face = Color.fromARGB(
        255,
        pixels.getUint8(i),
        pixels.getUint8(i + 1),
        pixels.getUint8(i + 2),
      );
      worst = math.min(worst, _contrast(ink, face));
    }
  }
  return worst;
}

void main() {
  for (final preset in neumorphicPresets) {
    for (final brightness in Brightness.values) {
      testWidgets('${preset.name} by ${brightness.name}: every button\'s words '
          'read on its face', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 640);
        addTearDown(tester.view.reset);
        final theme = preset.theme(brightness);
        await tester.pumpWidget(
          NeumorphicApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            darkTheme: theme,
            brightness: brightness,
            home: Align(
              alignment: AlignmentDirectional.topStart,
              child: RepaintBoundary(
                key: _shot,
                child: ColoredBox(
                  color: theme.colors.background,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        for (final (kind, button) in _kinds)
                          KeyedSubtree(key: ValueKey(kind), child: button),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final shot = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(_shot),
        );
        final (pixels, width) = (await tester.runAsync(() async {
          final image = await shot.toImage();
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final width = image.width;
          image.dispose();
          return (data!, width);
        }))!;
        for (final (kind, _) in _kinds) {
          final ratio = _worst(tester, pixels, width, shot, kind);
          expect(
            ratio,
            greaterThanOrEqualTo(3),
            reason:
                '${preset.name} by ${brightness.name}, $kind: '
                '${ratio.toStringAsFixed(2)}:1',
          );
        }
      });
    }
  }
}
