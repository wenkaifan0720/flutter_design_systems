import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart';

import 'scene.dart';

// A rating of plain stars: no glass, the chosen ones in the accent, the word under them.
void main() {
  SceneBinding.instance;
  const words = ['Poor', 'Fair', 'Good', 'Very good', 'Excellent'];
  late double value;
  setUp(() => value = 3);

  Widget rating({bool enabled = true, bool readOnly = false, double? shown}) =>
      StatefulBuilder(
        builder: (context, set) => GlassRating(
          value: shown ?? value,
          readOnly: readOnly,
          labels: words,
          onChanged: enabled ? (v) => set(() => value = v) : null,
        ),
      );
  Rect star(WidgetTester t, int i) => t.getRect(
    find
        .byType(CustomPaint)
        .evaluate()
        .where((e) => e.size == const Size(24, 24))
        .map((e) => find.byWidget(e.widget))
        .elementAt(i),
  );
  bool ring(WidgetTester t) => t.widget<Ring>(find.byType(Ring)).shown;

  testWidgets(
    'a tap sets the star tapped, a drag sweeps across, and the word follows',
    (t) async {
      await t.pumpWidget(stage(rating()));
      expect(find.text('Good'), findsOneWidget);
      expect(find.byType(Glass), findsNothing, reason: 'no glass anywhere');
      await t.tapAt(star(t, 4).center);
      await t.pumpAndSettle();
      expect(value, 5);
      expect(find.text('Excellent'), findsOneWidget);
      final g = await t.startGesture(star(t, 0).center);
      for (final i in [1, 2, 3]) {
        await g.moveTo(star(t, i).center);
        await t.pump(const Duration(milliseconds: 16));
        expect(value, i + 1.0);
        expect(find.text(words[i]), findsOneWidget);
      }
      await g.up();
      await t.pumpAndSettle();
      expect(value, 4);
    },
  );

  testWidgets('the finger makes its star a little larger, and nothing else', (
    t,
  ) async {
    await t.pumpWidget(stage(rating()));
    final g = await t.startGesture(star(t, 1).center);
    await t.pump(const Duration(milliseconds: 200));
    final scales = [
      for (final s in t.widgetList<AnimatedScale>(find.byType(AnimatedScale)))
        s.scale,
    ];
    expect(scales, [1, 1.15, 1, 1, 1]);
    await g.up();
    await t.pumpAndSettle();
    expect([
      for (final s in t.widgetList<AnimatedScale>(find.byType(AnimatedScale)))
        s.scale,
    ], everyElement(1));
  });

  testWidgets('where less is to move, the finger leaves the star as it is', (
    t,
  ) async {
    await t.pumpWidget(
      stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: rating(),
          ),
        ),
      ),
    );
    final g = await t.startGesture(star(t, 1).center);
    await t.pump(const Duration(milliseconds: 200));
    expect([
      for (final s in t.widgetList<AnimatedScale>(find.byType(AnimatedScale)))
        s.scale,
    ], everyElement(1));
    await g.up();
  });

  testWidgets(
    'the keyboard: one tab stop with the ring, the arrows step it, the digits set it',
    (t) async {
      await t.pumpWidget(stage(rating()));
      expect(ring(t), isFalse);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(ring(t), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, 4);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(value, 2);
      await t.sendKeyEvent(LogicalKeyboardKey.digit5);
      await t.pump();
      expect(value, 5);
      expect(find.text('Excellent'), findsOneWidget);
    },
  );

  testWidgets(
    'right to left the first star is on the right, and the arrows go as drawn',
    (t) async {
      await t.pumpWidget(stage(rating(), way: TextDirection.rtl));
      expect(star(t, 0).left, greaterThan(star(t, 4).left));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(value, 4);
    },
  );

  testWidgets('a screen reader hears a slider and its value', (t) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(rating()));
    final node = t
        .getSemantics(find.bySemanticsLabel('Rating'))
        .getSemanticsData();
    expect(node.flagsCollection.isSlider, isTrue);
    expect(node.label, 'Rating');
    expect(node.value, '3 of 5');
    heard.dispose();
  });

  testWidgets(
    'the chosen stars are filled in the accent, the rest are an outline in ink; half of a half star',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          rating(readOnly: true, shown: 2.5),
          color: const Color(0xFFFFFFFF),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      final full = seen.colour(star(t, 1).center),
          empty = seen.colour(star(t, 3).center),
          half = star(t, 2),
          page = seen.colour(star(t, 3).center + const Offset(0, 40));
      expect(full[2], greaterThan(full[0] + 120), reason: 'blue: $full');
      expect(empty, page, reason: 'an outline only: $empty');
      final start = seen.colour(half.center - const Offset(2.5, 0)),
          end = seen.colour(half.center + const Offset(2.5, 0));
      expect(
        start[2],
        greaterThan(start[0] + 120),
        reason: 'its first half filled: $start',
      );
      expect(end, page, reason: 'its other half not: $end');
    },
  );

  testWidgets('off, the stars and the word are faint, and nothing sets it', (
    t,
  ) async {
    await t.pumpWidget(stage(rating(enabled: false)));
    await t.tapAt(star(t, 4).center);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(value, 3);
    expect(ring(t), isFalse);
    final faint = find.ancestor(
      of: find.byType(Ring),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'Faint',
      ),
    );
    expect((t.widget(faint) as dynamic).off, isTrue);
  });

  testWidgets('a pointer over it shows where it would set it, more quietly', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(rating(), color: const Color(0xFFFFFFFF)));
    await t.pumpAndSettle();
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(star(t, 4).center);
    await t.pumpAndSettle();
    final seen = await see(t),
        at = seen.colour(star(t, 4).center),
        chosen = seen.colour(star(t, 0).center);
    expect(at[2], greaterThan(at[0] + 40), reason: 'the fifth star shows: $at');
    expect(
      at[0],
      greaterThan(chosen[0] + 40),
      reason: 'more quietly than a chosen one: $at against $chosen',
    );
    expect(value, 3);
    await mouse.removePointer();
  });
}
