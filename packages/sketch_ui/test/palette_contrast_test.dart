// Every palette keeps its words at 4.5:1 and its marks at 3:1, by day and by
// night: the words and the words that step back on each paper, the accent
// and danger as words, the words on the accent and on danger, the words of
// a part that is off on its fill, and the pencil outline, the accent and the
// tones as marks on the page.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  test('six palettes, each by day and by night', () {
    expect(SketchThemeData.presets, [
      'blue',
      'graphite',
      'indigo',
      'sepia',
      'forest',
      'plum',
    ]);
    expect(SketchThemeData.palettes.map((p) => p.id), SketchThemeData.presets);
  });

  for (final name in SketchThemeData.presets) {
    for (final b in Brightness.values) {
      final c = SketchColors.preset(name, b);
      final papers = {
        'paper': c.paper,
        'surface': c.surface,
        'raised': c.raised,
        'sunk': c.sunk,
      };

      void atLeast(String what, Color a, Color on, double floor) => expect(
        _contrast(a, on),
        greaterThanOrEqualTo(floor),
        reason: '$name by ${b.name}: $what',
      );

      test('words read 4.5:1 in $name by ${b.name}', () {
        for (final MapEntry(key: p, value: on) in papers.entries) {
          atLeast('ink on $p', c.ink, on, 4.5);
          atLeast('muted ink on $p', c.inkMuted, on, 4.5);
        }
        for (final p in ['paper', 'surface']) {
          atLeast('accent words on $p', c.accent, papers[p]!, 4.5);
          atLeast('danger words on $p', c.danger, papers[p]!, 4.5);
          atLeast('words of an off part on $p', c.inkDisabled, papers[p]!, 4.5);
        }
        atLeast('words on the accent', c.onAccent, c.accent, 4.5);
        atLeast('words on danger', c.onDanger, c.danger, 4.5);
        atLeast(
          'words on the accent, hovered',
          c.onAccent,
          c.accentHovered,
          4.5,
        );
        atLeast(
          'words on the accent, pressed',
          c.onAccent,
          c.accentPressed,
          4.5,
        );
        atLeast('words on danger, hovered', c.onDanger, c.dangerHovered, 4.5);
        atLeast('words on danger, pressed', c.onDanger, c.dangerPressed, 4.5);
        atLeast(
          'words of an off part on its fill',
          c.inkDisabled,
          c.disabledFill,
          4.5,
        );
      });

      test('marks read 3:1 in $name by ${b.name}', () {
        for (final p in ['paper', 'surface']) {
          atLeast('the pencil outline on $p', c.pencil, papers[p]!, 3);
          atLeast('the accent on $p', c.accent, papers[p]!, 3);
          atLeast('success on $p', c.success, papers[p]!, 3);
          atLeast('warning on $p', c.warning, papers[p]!, 3);
          atLeast('danger on $p', c.danger, papers[p]!, 3);
          atLeast('info on $p', c.info, papers[p]!, 3);
        }
      });
    }
  }
}
