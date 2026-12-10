// By day a held value reads at a glance in ink, as the slider's value does:
// a checked box is an ink disc with a light tick, a switch that is on an ink
// track, and the chosen segment stands off a strip a step deeper, as the
// selected tab's pill stands off the page. By night each keeps its own
// reading. The main act stays the one solid ink button with a lift.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/chosen_plate.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

import 'state_paint.dart';

void _drop(Object? _) {}

double _lum(int r, int g, int b) {
  double c(int v) {
    final s = v / 255;
    return s <= .04045 ? s / 12.92 : math.pow((s + .055) / 1.055, 2.4) * 1.0;
  }

  return .2126 * c(r) + .7152 * c(g) + .0722 * c(b);
}

/// The mean luminance of [p]'s pixels in its middle [share] (a square).
double _meanLum(StatePaint p, {double share = .5}) {
  final w = (p.width * share).round(), h = (p.height * share).round();
  final x0 = (p.width - w) ~/ 2, y0 = (p.height - h) ~/ 2;
  var sum = 0.0;
  for (var y = y0; y < y0 + h; y++) {
    for (var x = x0; x < x0 + w; x++) {
      final i = (y * p.width + x) * 4;
      sum += _lum(p.rgba[i], p.rgba[i + 1], p.rgba[i + 2]);
    }
  }
  return sum / (w * h);
}

Future<void> _pump(WidgetTester t, Widget part, Brightness mode) async {
  t.view.physicalSize = const Size(600, 300);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    stage(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: mode,
        home: Center(child: part),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder _glass(Type of) =>
    find.descendant(of: find.byType(of), matching: find.byType(FrostedGlass));

void main() {
  testWidgets('by day a checked box is an ink disc with a light tick', (
    t,
  ) async {
    await _pump(
      t,
      const FrostedCheckbox(
        value: true,
        semanticLabel: 'Walk',
        onChanged: _drop,
      ),
      Brightness.light,
    );
    final disc = await paintOf(t, _glass(FrostedCheckbox).first, around: 0);
    // The ink round the tick: dark, where the pale disc stood near white.
    final ink = _meanLum(disc, share: .9);
    // ignore: avoid_print
    print('HELD day check: mean luminance ${ink.toStringAsFixed(3)}');
    expect(ink, lessThan(.25));
    final tick = t.widget<FrostedGlyph>(
      find.descendant(
        of: find.byType(FrostedCheckbox),
        matching: find.byType(FrostedGlyph),
      ),
    );
    final theme = FrostedTheme.of(t.element(find.byType(FrostedCheckbox)));
    expect(tick.color, theme.colorScheme.onButton);
  });

  testWidgets('by day a switch that is on has an ink track', (t) async {
    await _pump(
      t,
      const FrostedSwitch(
        value: true,
        semanticLabel: 'Share',
        onChanged: _drop,
      ),
      Brightness.light,
    );
    final track = _glass(FrostedSwitch).first;
    final box = t.getRect(track);
    // The track's start half: the check's room, the knob at the end.
    final start = await paintOf(t, track, around: 0);
    final seen = <double>[];
    final h = start.height, w = start.width;
    for (var y = (h * .2).round(); y < (h * .8).round(); y++) {
      for (var x = (w * .1).round(); x < (w * .42).round(); x++) {
        final i = (y * w + x) * 4;
        seen.add(_lum(start.rgba[i], start.rgba[i + 1], start.rgba[i + 2]));
      }
    }
    // The track round the check (its median: the check is a few pixels).
    seen.sort();
    final median = seen[seen.length ~/ 2];
    // ignore: avoid_print
    print(
      'HELD day switch: median luminance ${median.toStringAsFixed(3)} '
      'over ${box.size}',
    );
    expect(median, lessThan(.25));
  });

  testWidgets('by day the chosen segment stands off a deeper strip', (t) async {
    await _pump(
      t,
      const FrostedSegmentedButton<String>(
        label: 'Range',
        value: 'w',
        onChanged: _drop,
        segments: [
          FrostedButtonSegment('d', Text('Day')),
          FrostedButtonSegment('w', Text('Week')),
          FrostedButtonSegment('m', Text('Month')),
        ],
      ),
      Brightness.light,
    );
    final strip = t.getRect(_glass(FrostedSegmentedButton<String>).first);
    final plate = t.getRect(
      find.descendant(
        of: find.byType(FrostedSegmentedButton<String>),
        matching: find.byType(FrostedChosenPlate),
      ),
    );
    final all = await paintOf(
      t,
      _glass(FrostedSegmentedButton<String>).first,
      around: 0,
    );
    double at(Offset p) {
      final x = (p.dx - strip.left).round(), y = (p.dy - strip.top).round();
      final i = (y * all.width + x) * 4;
      return _lum(all.rgba[i], all.rgba[i + 1], all.rgba[i + 2]);
    }

    // Beside the words: the strip just inside its start, the plate just
    // inside its own.
    final ground = at(Offset(strip.left + 6, strip.center.dy));
    final chosen = at(Offset(plate.left + 5, plate.center.dy));
    final ratio =
        (math.max(ground, chosen) + .05) / (math.min(ground, chosen) + .05);
    // ignore: avoid_print
    print(
      'HELD day segment: plate against strip ${ratio.toStringAsFixed(3)}:1',
    );
    expect(ratio, greaterThanOrEqualTo(1.2));
  });

  testWidgets('by night each keeps its own reading', (t) async {
    await _pump(
      t,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedCheckbox(value: true, semanticLabel: 'Walk', onChanged: _drop),
          FrostedSwitch(value: true, semanticLabel: 'Share', onChanged: _drop),
          FrostedSegmentedButton<String>(
            label: 'Range',
            value: 'w',
            onChanged: _drop,
            segments: [
              FrostedButtonSegment('d', Text('Day')),
              FrostedButtonSegment('w', Text('Week')),
            ],
          ),
        ],
      ),
      Brightness.dark,
    );
    final theme = FrostedTheme.of(t.element(find.byType(FrostedCheckbox)));
    // No ink on the box: no fill of the act's under its tick.
    expect(
      t
          .widgetList<FrostedGlass>(_glass(FrostedCheckbox))
          .where((g) => g.gradients.contains(theme.colorScheme.buttonFill)),
      isEmpty,
    );
    // The switch's tick is in the text colour on the act's tint.
    final check = t.widget<FrostedGlyph>(
      find.descendant(
        of: find.byType(FrostedSwitch),
        matching: find.byType(FrostedGlyph),
      ),
    );
    expect(check.color, theme.colorScheme.textPrimary);
    // The strip is the well's own night glass.
    expect(
      t
          .widget<FrostedGlass>(_glass(FrostedSegmentedButton<String>).first)
          .color,
      isNull,
    );
  });
}
