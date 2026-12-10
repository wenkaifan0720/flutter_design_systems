// A resting pointer shows on glass by day: the part's face steps toward the
// middle far enough to read (about 1.25:1 over the face), where a .06 step
// stood at 1.14:1 and changed no pixel by 1.2:1. By night the step is the
// one it was. A switch's knob clears under the pointer as its track does.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

import 'state_paint.dart';

void _none() {}

void _drop(Object? _) {}

final _parts = <String, (Widget Function(), Finder Function())>{
  'glass button': (
    () => const FrostedButton.glass(onPressed: _none, child: Text('Share')),
    () => find.text('Share'),
  ),
  'icon button': (
    () => FrostedIconButton(
      const Icon(FrostedGlyphs.close),
      semanticLabel: 'Close',
      onPressed: _none,
    ),
    () => find.byType(FrostedIconButton),
  ),
  'field': (
    () => const FrostedTextField(labelText: 'Title', value: 'Workshop'),
    () => find.text('Workshop'),
  ),
  'select': (
    () => const FrostedSelect<int>(
      labelText: 'Plan',
      value: 1,
      onChanged: _drop,
      options: [FrostedSelectOption(1, Text('Starter'))],
    ),
    () => find.text('Starter'),
  ),
  'check': (
    () => const FrostedCheckbox(
      value: false,
      semanticLabel: 'Walk',
      onChanged: _drop,
    ),
    // The pointer on the control itself: its disc.
    () => find.descendant(
      of: find.byType(FrostedCheckbox),
      matching: find.byType(FrostedGlass),
    ),
  ),
  'switch': (
    () => const FrostedSwitch(
      value: false,
      semanticLabel: 'Share',
      onChanged: _drop,
    ),
    // The pointer on the control itself: its track.
    () => find.descendant(
      of: find.byType(FrostedSwitch),
      matching: find.byType(FrostedGlass),
    ),
  ),
  'chip': (
    () => const FrostedChip(Text('Warm'), onPressed: _none),
    () => find.text('Warm'),
  ),
  'segment': (
    () => const FrostedSegmentedButton<int>(
      label: 'Range',
      value: 1,
      onChanged: _drop,
      segments: [
        FrostedButtonSegment(1, Text('Day')),
        FrostedButtonSegment(2, Text('Week')),
      ],
    ),
    () => find.text('Week'),
  ),
  'tab': (
    () => const FrostedTabBar(
      tabs: [Text('Spending'), Text('Income')],
      selectedIndex: 0,
      onChanged: _drop,
    ),
    () => find.text('Income'),
  ),
};

double _lum(int r, int g, int b) {
  double c(int v) {
    final s = v / 255;
    return s <= .04045 ? s / 12.92 : math.pow((s + .055) / 1.055, 2.4) * 1.0;
  }

  return .2126 * c(r) + .7152 * c(g) + .0722 * c(b);
}

/// Pixels (logical px² at DPR 1) whose contrast against rest is at least
/// [ratio], and the greatest ratio.
(int, double) _changed(StatePaint rest, StatePaint now, double ratio) {
  var n = 0;
  var most = 1.0;
  for (var i = 0; i < now.rgba.length; i += 4) {
    final a = _lum(rest.rgba[i], rest.rgba[i + 1], rest.rgba[i + 2]);
    final b = _lum(now.rgba[i], now.rgba[i + 1], now.rgba[i + 2]);
    final r = (math.max(a, b) + .05) / (math.min(a, b) + .05);
    if (r >= ratio) n++;
    if (r > most) most = r;
  }
  return (n, most);
}

Future<(int, double)> _hover(
  WidgetTester t,
  String name,
  Brightness mode, {
  double ratio = 1.2,
}) async {
  final (part, where) = _parts[name]!;
  t.view.physicalSize = const Size(600, 400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  // A desktop's pointer: hover shows in the traditional highlight mode.
  final previous = FocusManager.instance.highlightStrategy;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  await t.pumpWidget(
    stage(
      FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: mode,
        home: Center(child: SizedBox(width: 360, child: part())),
      ),
    ),
  );
  await t.pumpAndSettle();
  final pointer = await mouse(t);
  final box = where();
  final rest = await paintOf(t, box.first, around: 14);
  await pointer.moveTo(t.getCenter(box.first));
  await t.pumpAndSettle();
  final now = await paintOf(t, box.first, around: 14);
  return _changed(rest, now, ratio);
}

void main() {
  for (final name in _parts.keys) {
    testWidgets('by day a pointer on the $name shows by 1.2:1 or more', (
      t,
    ) async {
      final (area, most) = await _hover(t, name, Brightness.light);
      // ignore: avoid_print
      print(
        'HOVER day $name: $area px² >= 1.2:1, peak ${most.toStringAsFixed(3)}',
      );
      expect(area, greaterThanOrEqualTo(40), reason: name);
      expect(most, greaterThanOrEqualTo(1.2), reason: name);
    });
    testWidgets('by night the $name shows as it did', (t) async {
      final (area, most) = await _hover(t, name, Brightness.dark, ratio: 1.3);
      // ignore: avoid_print
      print(
        'HOVER night $name: $area px² >= 1.3:1, peak ${most.toStringAsFixed(3)}',
      );
    });
  }

  testWidgets(
    "a switch's knob clears under the pointer, not under the keyboard",
    (t) async {
      t.view.physicalSize = const Size(600, 400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);
      await t.pumpWidget(
        stage(
          const FrostedApp(
            debugShowCheckedModeBanner: false,
            brightness: Brightness.light,
            home: Center(
              child: FrostedSwitch(
                value: false,
                semanticLabel: 'Share',
                onChanged: _drop,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final glass = find.descendant(
        of: find.byType(FrostedSwitch),
        matching: find.byType(FrostedGlass),
      );
      final knob = glass.at(1);
      double knobClearing() => t
          .widget<FrostedClearing>(
            find
                .ancestor(of: knob, matching: find.byType(FrostedClearing))
                .first,
          )
          .level;
      expect(knobClearing(), 0, reason: 'at rest');
      final pointer = await mouse(t);
      final rest = await paintOf(t, knob, around: 0);
      await pointer.moveTo(t.getCenter(glass.first));
      await t.pumpAndSettle();
      expect(knobClearing(), FrostedClearing.hover, reason: 'under a pointer');
      final (area, most) = _changed(
        rest,
        await paintOf(t, knob, around: 0),
        1.1,
      );
      // ignore: avoid_print
      print(
        'HOVER day knob: $area px² >= 1.1:1, peak ${most.toStringAsFixed(3)}',
      );
      expect(area, greaterThan(0));
      await pointer.moveTo(const Offset(1, 1));
      await t.pumpAndSettle();
      await tab(t);
      expect(
        Focus.of(t.element(knob)).hasFocus,
        isTrue,
        reason: 'the keyboard holds the switch',
      );
      expect(
        knobClearing(),
        0,
        reason: "the keyboard's clearing is the track's",
      );
    },
  );
}
