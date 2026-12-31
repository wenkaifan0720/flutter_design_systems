import 'dart:ui'
    show CheckedState, SemanticsAction, SemanticsActionEvent, Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:liquid_glass_design_ui/src/lens.dart';

enum _Kind { tabs, strip, segments }

void main() {
  late int chosen;
  late List<int> calls;
  const row = Key('row');

  Widget page({
    _Kind kind = _Kind.tabs,
    int count = 4,
    bool alive = true,
    TextDirection direction = TextDirection.ltr,
    bool still = false,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: direction,
      child: GlassScope(
        child: Center(
          child: SizedBox(
            key: row,
            width: 400,
            height: 54,
            child: StatefulBuilder(
              builder: (context, set) {
                Widget item(BuildContext context, int i, bool on) =>
                    Center(child: Text(on ? 'on $i' : 'off $i'));
                void choose(int i) => set(() => calls.add(chosen = i));
                final answer = alive ? choose : null;
                return switch (kind) {
                  _Kind.tabs => GlassChoice.tabs(
                    count: count,
                    chosen: chosen,
                    onChosen: answer,
                    itemBuilder: item,
                  ),
                  _Kind.strip => GlassChoice.strip(
                    count: count,
                    chosen: chosen,
                    onChosen: answer,
                    itemBuilder: item,
                  ),
                  _Kind.segments => GlassChoice.segments(
                    count: count,
                    chosen: chosen,
                    onChosen: answer,
                    fill: const Color(0xFFFFFFFF),
                    itemBuilder: item,
                  ),
                };
              },
            ),
          ),
        ),
      ),
    ),
  );
  setUp(() {
    chosen = 0;
    calls = [];
  });
  // The middle of a place, in a row of four.
  Offset at(WidgetTester t, int i) =>
      t.getTopLeft(find.byKey(row)) + Offset(6.55 + 96.725 * (i + .5), 27);

  for (final kind in _Kind.values) {
    group(kind.name, () {
      testWidgets('a tap chooses once, and then nothing moves', (t) async {
        await t.pumpWidget(page(kind: kind));
        await t.tapAt(at(t, 2));
        await t.pumpAndSettle();
        expect(calls, [2]);
        expect(t.binding.hasScheduledFrame, isFalse);
        await t.tapAt(at(t, 2));
        await t.pumpAndSettle();
        expect(calls, [2]);
      });

      testWidgets('the lens can be pulled from its place to another', (
        t,
      ) async {
        await t.pumpWidget(page(kind: kind));
        final finger = await t.startGesture(at(t, 0));
        for (var i = 0; i < 20; i++) {
          await finger.moveBy(const Offset(96.725 * 3 / 20, 0));
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(calls, isEmpty, reason: 'it is chosen when the finger leaves');
        await finger.up();
        await t.pumpAndSettle();
        expect(calls, [3]);
      });

      testWidgets('back where it came from, nothing is chosen', (t) async {
        await t.pumpWidget(page(kind: kind));
        final finger = await t.startGesture(at(t, 0));
        await finger.moveBy(const Offset(150, 0));
        await t.pump(const Duration(milliseconds: 200));
        await finger.moveBy(const Offset(-150, 0));
        await finger.up();
        await t.pumpAndSettle();
        expect(calls, isEmpty);
      });

      testWidgets('a row without an answer stays still', (t) async {
        await t.pumpWidget(page(kind: kind, alive: false));
        await t.tapAt(at(t, 2));
        await t.pump();
        expect(t.binding.hasScheduledFrame, isFalse);
      });

      testWidgets('runs from the right in right-to-left text', (t) async {
        await t.pumpWidget(page(kind: kind, direction: TextDirection.rtl));
        await t.tapAt(at(t, 0));
        await t.pumpAndSettle();
        expect(calls, [3]);
      });

      testWidgets('without animations it is there at once', (t) async {
        await t.pumpWidget(page(kind: kind, still: true));
        await t.tapAt(at(t, 2));
        await t.pumpAndSettle();
        expect(calls, [2]);
      });

      testWidgets('is heard as a row of which one is chosen', (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(page(kind: kind));
        // In a strip the chosen place itself looks chosen; elsewhere only the lens over it does, and that is silent.
        final (mine, not) = kind == _Kind.strip
            ? ('on 0', 'off 0')
            : ('off 0', 'on 0');
        expect(find.bySemanticsLabel(not), findsNothing);
        // Segments are the choices of one question, the others places to go to.
        Object chosenOf(SemanticsNode node) => kind == _Kind.segments
            ? node.flagsCollection.isChecked
            : node.flagsCollection.isSelected;
        final yes = kind == _Kind.segments
                ? CheckedState.isTrue
                : Tristate.isTrue,
            no = kind == _Kind.segments
                ? CheckedState.isFalse
                : Tristate.isFalse;
        expect(chosenOf(t.getSemantics(find.bySemanticsLabel(mine))), yes);
        final other = t.getSemantics(find.bySemanticsLabel('off 1'));
        expect(chosenOf(other), no);
        t.binding.performSemanticsAction(
          SemanticsActionEvent(
            type: SemanticsAction.tap,
            nodeId: other.id,
            viewId: t.view.viewId,
          ),
        );
        await t.pumpAndSettle();
        expect(calls, [1]);
        handle.dispose();
      });
    });
  }

  testWidgets(
    'a tab is left only when the finger has left where the lens rests',
    (t) async {
      await t.pumpWidget(page());
      for (final (dx, to) in [(53.0, 0), (57.0, 1)]) {
        calls.clear();
        final finger = await t.startGesture(at(t, 0));
        await finger.moveBy(Offset(dx, 0));
        await t.pump(const Duration(milliseconds: 300));
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, to);
      }
    },
  );

  // Apple's, for tabs and segments: taken hold of left and right of the middle and let go at 25 and 11 places.
  testWidgets(
    'the tab under the finger is chosen, wherever it holds the lens',
    (t) async {
      await t.pumpWidget(page());
      for (final hold in [-30.0, 0.0, 30.0]) {
        for (final (from, way) in [(0, 1), (1, -1), (1, 1), (2, -1)]) {
          for (final (dx, moves) in [(53.0, false), (57.0, true)]) {
            final to = from + (moves ? way : 0),
                reason = 'held at $hold, from $from by ${dx * way}';
            await t.tapAt(at(t, from));
            await t.pumpAndSettle();
            final finger = await t.startGesture(at(t, from) + Offset(hold, 0));
            await finger.moveTo(at(t, from) + Offset(dx * way, 0));
            await t.pump(const Duration(milliseconds: 300));
            await finger.up();
            await t.pumpAndSettle();
            expect(chosen, to, reason: reason);
          }
        }
      }
    },
  );

  testWidgets('and so is the segment under it', (t) async {
    await t.pumpWidget(page(kind: _Kind.segments));
    // Four of 400 wide: half a segment is 50.
    for (final hold in [-30.0, 0.0, 30.0]) {
      for (final (dx, to) in [(44.0, 0), (56.0, 1)]) {
        await t.tapAt(at(t, 0));
        await t.pumpAndSettle();
        final finger = await t.startGesture(at(t, 0) + Offset(hold, 0));
        await finger.moveTo(at(t, 0) + Offset(dx, 0));
        await t.pump(const Duration(milliseconds: 300));
        await finger.up();
        await t.pumpAndSettle();
        expect(chosen, to, reason: 'held at $hold, by $dx');
      }
    }
  });

  testWidgets('pressing another segment waits for the finger to leave', (
    t,
  ) async {
    await t.pumpWidget(page(kind: _Kind.segments));
    final finger = await t.startGesture(at(t, 2));
    await t.pump(const Duration(milliseconds: 500));
    expect(calls, isEmpty);
    await finger.up();
    await t.pumpAndSettle();
    expect(calls, [2]);
  });

  // Apple's on an iPhone, filmed: pressed on one and dragged to another, that one is chosen as the finger leaves, 280 points below the row too.
  testWidgets('a finger pressed on another segment takes the press along', (
    t,
  ) async {
    await t.pumpWidget(page(kind: _Kind.segments));
    for (final (from, to, down) in [(1, 2, 0.0), (1, 3, 280.0)]) {
      calls.clear();
      final finger = await t.startGesture(at(t, from));
      await t.pump(const Duration(milliseconds: 100));
      for (final part in [.1, .4, .7, 1.0]) {
        await finger.moveTo(
          Offset.lerp(at(t, from), at(t, to) + Offset(0, down), part)!,
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(calls, isEmpty);
      await finger.up();
      await t.pumpAndSettle();
      expect(calls, [to], reason: 'let go $down below');
    }
  });

  testWidgets('a pull up that begins on a segment scrolls the page', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: scroll,
          child: SizedBox(height: 2000, child: page(kind: _Kind.segments)),
        ),
      ),
    );
    scroll.jumpTo(700);
    await t.pumpAndSettle();
    final finger = await t.startGesture(at(t, 2));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, -20));
      await t.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(850));
    expect(calls, isEmpty);
  });

  // Apple's on a Mac, measured: pressed on one and let go on another, that one is chosen.
  testWidgets(
    'a Mac\'s mouse pressed on another segment and dragged on chooses the one it is let go on',
    (t) async {
      await t.pumpWidget(page(kind: _Kind.segments));
      Future<void> drag(List<Offset> way) async {
        final mouse = await t.startGesture(
          way.first,
          kind: PointerDeviceKind.mouse,
        );
        await t.pump(const Duration(milliseconds: 100));
        for (final to in way.skip(1)) {
          await mouse.moveTo(to);
          await t.pump(const Duration(milliseconds: 100));
        }
        await mouse.up();
        await t.pumpAndSettle();
      }

      final beside = at(t, 3) + const Offset(0, 90);
      await drag([at(t, 1), at(t, 2), at(t, 3)]);
      expect(calls, [3]);
      await drag([at(t, 1), at(t, 2), at(t, 1)]);
      expect(calls, [3, 1]);
      // On the chosen one, or beside the row, nothing changes.
      await drag([at(t, 2), at(t, 1)]);
      await drag([at(t, 2), at(t, 3), beside]);
      expect(calls, [3, 1]);
      // Back on the row, it goes on.
      await drag([at(t, 2), at(t, 3), beside, at(t, 3)]);
      expect(calls, [3, 1, 3]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  group('a strip', () {
    late List<String> words;
    late TextDirection direction;
    late double? width;
    Widget strip() => Directionality(
      textDirection: direction,
      child: GlassScope(
        child: Center(
          child: SizedBox(
            width: width,
            height: 36,
            child: StatefulBuilder(
              builder: (context, set) => GlassChoice.strip(
                count: words.length,
                chosen: chosen,
                onChosen: (i) => set(() => chosen = i),
                itemBuilder: (context, i, on) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    widthFactor: 1,
                    // Chosen words are wider here.
                    child: Text(
                      on ? words[i].toUpperCase() : words[i],
                      style: TextStyle(fontSize: on ? 12 : 10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    LensMotion motion(WidgetTester t) =>
        t.widget<LensPlaces>(find.byType(LensPlaces)).motion;
    setUp(() {
      words = ['a', 'bbb', 'cc'];
      direction = TextDirection.ltr;
      width = null;
    });

    testWidgets('has places as wide as their words, chosen or not', (t) async {
      await t.pumpWidget(strip());
      expect(t.getSize(find.byType(GlassChoice)), const Size(44 + 68 + 56, 36));
      final m = motion(t), at = t.getTopLeft(find.byType(GlassChoice));
      for (final (i, left, wide) in [
        (0, 0.0, 44.0),
        (1, 44.0, 68.0),
        (2, 112.0, 56.0),
      ]) {
        await t.tapAt(at + Offset(left + wide / 2, 18));
        await t.pumpAndSettle();
        expect(chosen, i);
        expect(
          m.rect,
          rectMoreOrLessEquals(Rect.fromLTWH(left, 0, wide, 36), epsilon: .01),
          reason: 'the mark lies on the whole place',
        );
        expect(t.getSize(find.byType(GlassChoice)).width, 168);
      }
    });

    testWidgets('runs from the right in right-to-left text', (t) async {
      direction = TextDirection.rtl;
      await t.pumpWidget(strip());
      expect(
        motion(t).rect,
        rectMoreOrLessEquals(const Rect.fromLTWH(124, 0, 44, 36), epsilon: .01),
      );
      await t.tapAt(
        t.getTopLeft(find.byType(GlassChoice)) + const Offset(20, 18),
      );
      await t.pumpAndSettle();
      expect(chosen, 2);
      expect(
        motion(t).rect,
        rectMoreOrLessEquals(const Rect.fromLTWH(0, 0, 56, 36), epsilon: .01),
      );
    });

    testWidgets('fills more room, and gets by with less', (t) async {
      for (final (w, first) in [(228.0, 64.0), (84.0, 22.0)]) {
        width = w;
        await t.pumpWidget(strip());
        expect(t.getSize(find.byType(GlassChoice)).width, w);
        expect(
          motion(t).rect,
          rectMoreOrLessEquals(Rect.fromLTWH(0, 0, first, 36), epsilon: .01),
        );
      }
    });

    testWidgets('follows when its words change', (t) async {
      width = 300;
      await t.pumpWidget(strip());
      final before = motion(t).rect;
      words = ['aaaaa', 'b', 'cc'];
      await t.pumpWidget(strip());
      await t.pumpAndSettle();
      expect(motion(t).rect.width, greaterThan(before.width + 20));
    });

    testWidgets(
      'shows the whole words of one place as chosen, the one the lens belongs to',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(strip());
        void look(String chosen, List<String> others) {
          expect(find.bySemanticsLabel(chosen), findsOneWidget);
          for (final other in others) {
            expect(find.bySemanticsLabel(other), findsOneWidget);
          }
        }

        look('A', ['bbb', 'cc']);
        final finger = await t.startGesture(
          t.getTopLeft(find.byType(GlassChoice)) + const Offset(22, 18),
        );
        await finger.moveBy(const Offset(50, 0));
        await t.pump(const Duration(milliseconds: 200));
        look('BBB', ['a', 'cc']);
        expect(chosen, 0, reason: 'the finger is still there');
        await finger.up();
        await t.pumpAndSettle();
        look('BBB', ['a', 'cc']);
        expect(chosen, 1);
        handle.dispose();
      },
    );
  });
}
