// Round 2 of the state audit: a finger held on a tab or a destination
// fades it as Frosted's pressables fade, and the keyboard's focus on a solid
// act still reads by night, where the act turns white.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  required Brightness brightness,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(500, 300);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      FrostedApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Center(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws while a finger is held on [at], against its rest.
Future<PaintChange> _held(WidgetTester tester, Finder part, Finder at) async {
  final rest = await paintOf(tester, part);
  final finger = await tester.startGesture(
    tester.getCenter(at),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  // Past the wait a press keeps in a scroll view, then the fade itself.
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
  final held = await paintOf(tester, part);
  await finger.up();
  await tester.pumpAndSettle();
  return held.since(rest);
}

double _luminance(int r, int g, int b) {
  double channel(int v) {
    final s = v / 255;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b);
}

/// How many pixels of [state] stand at 3:1 or more against [rest] there.
int _standOut(StatePaint state, StatePaint rest) {
  var n = 0;
  for (var i = 0; i < state.rgba.length; i += 4) {
    final a = _luminance(state.rgba[i], state.rgba[i + 1], state.rgba[i + 2]);
    final b = _luminance(rest.rgba[i], rest.rgba[i + 1], rest.rgba[i + 2]);
    if ((math.max(a, b) + .05) / (math.min(a, b) + .05) >= 3) n++;
  }
  return n;
}

/// The pixels of the main act's focus that stand out against its rest.
Future<int> _focusStandsOut(WidgetTester tester, Brightness brightness) async {
  await _show(
    tester,
    FrostedButton(onPressed: () {}, child: const Text('Move money')),
    brightness: brightness,
  );
  final part = find.byType(FrostedButton);
  final rest = await paintOf(tester, part);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
  final focused = await paintOf(tester, part);
  await tester.pumpWidget(const SizedBox());
  return _standOut(focused, rest);
}

void main() {
  for (final brightness in [Brightness.light, Brightness.dark]) {
    final by = brightness.name;
    for (final direction in TextDirection.values) {
      final way = direction.name;
      testWidgets('a finger held on a tab fades it ($by, $way)', (
        tester,
      ) async {
        await _show(
          tester,
          FrostedTabBar(
            tabs: const [Text('One'), Text('Two'), Text('Three')],
            onChanged: (_) {},
          ),
          brightness: brightness,
          direction: direction,
        );
        final change = await _held(
          tester,
          find.byType(FrostedTabBar),
          find.text('Two'),
        );
        expect(change.drawn, isTrue, reason: '$change');
      });

      testWidgets('a finger held on a destination fades it ($by, $way)', (
        tester,
      ) async {
        await _show(
          tester,
          SizedBox(
            width: 400,
            child: FrostedNavigationBar(
              items: const [
                FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
                FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
                FrostedNavItem(Icon(FrostedGlyphs.settings), Text('Settings')),
              ],
              onDestinationSelected: (_) {},
            ),
          ),
          brightness: brightness,
          direction: direction,
        );
        final change = await _held(
          tester,
          find.byType(FrostedNavigationBar),
          find.text('Search'),
        );
        expect(change.drawn, isTrue, reason: '$change');
      });
    }
  }

  testWidgets("by night the main act's focus stands out as by day", (
    tester,
  ) async {
    final day = await _focusStandsOut(tester, Brightness.light);
    final night = await _focusStandsOut(tester, Brightness.dark);
    // By day the sheen along its top catches the light (about its width at
    // 3:1); by night the lit glass also glows on the dark behind it.
    expect(day, greaterThan(100));
    expect(night, greaterThanOrEqualTo(0.75 * day), reason: 'day $day');
  });

  testWidgets('by night a row under the keys glows on the dark behind it; '
      "a pointer's half light leaves it be", (tester) async {
    const stage = ValueKey('stage');
    await _show(
      tester,
      Padding(
        key: stage,
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 300,
          child: FrostedListTile(title: const Text('Pickup'), onPressed: () {}),
        ),
      ),
      brightness: Brightness.dark,
    );
    final area = find.byKey(stage);
    final row = tester.getRect(find.byType(FrostedListTile));
    final at = tester.getRect(area).topLeft;
    // The pixels round the row, outside it, that the state lightens enough
    // to see.
    int litRound(StatePaint state, StatePaint rest) {
      var n = 0;
      for (var y = 0; y < state.height; y++) {
        for (var x = 0; x < state.width; x++) {
          if (row.inflate(1).contains(at + Offset(x + .5, y + .5))) continue;
          final i = (y * state.width + x) * 4;
          final a = _luminance(
            state.rgba[i],
            state.rgba[i + 1],
            state.rgba[i + 2],
          );
          final b = _luminance(
            rest.rgba[i],
            rest.rgba[i + 1],
            rest.rgba[i + 2],
          );
          if (a > b + .02) n++;
        }
      }
      return n;
    }

    final rest = await paintOf(tester, area);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Pickup')));
    await tester.pumpAndSettle();
    final hovered = await paintOf(tester, area);
    await mouse.removePointer();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final keyed = await paintOf(tester, area);
    expect(litRound(hovered, rest), 0, reason: 'the pointer is not a light');
    expect(litRound(keyed, rest), greaterThan(500));
  });

  for (final brightness in Brightness.values) {
    testWidgets("a tag's remove key draws no disc of its own: the tag clears "
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: FrostedMultiSelect<String>(
            labelText: 'Labels',
            options: const ['Work', 'Home', 'Travel'],
            values: const ['Work'],
            onChanged: (_) {},
          ),
        ),
        brightness: brightness,
      );
      final lane = find.ancestor(
        of: find.text('Work'),
        matching: find.byType(FrostedTargetLane),
      );
      FrostedCleared tag() => tester.widget<FrostedCleared>(
        find
            .ancestor(
              of: find.text('Work'),
              matching: find.byType(FrostedCleared),
            )
            .first,
      );
      expect(tag().level, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      // The keys are on the remove key: the tag's glass clears in full and
      // its rim lights; nothing round the x clears or rises on its own.
      expect(tag().level, 1);
      expect(tag().lit, 1);
      expect(
        find.descendant(of: lane, matching: find.byType(FrostedFocusRing)),
        findsNothing,
      );
    });
  }
}
