import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart';
import 'package:liquid_glass_design_ui/src/run.dart';
import 'package:liquid_glass_design_ui/src/unfold.dart';

void main() {
  const button = Key('button'), menu = Key('menu');
  Widget page({
    required bool open,
    ValueChanged<bool>? onOpenChanged,
    Alignment at = Alignment.topRight,
    bool still = false,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: at,
              child: GlassUnfold(
                open: open,
                onOpenChanged: onOpenChanged,
                content: (context) => Semantics(
                  label: 'Rows',
                  child: const SizedBox(key: menu, width: 250, height: 146),
                ),
                child: const SizedBox(key: button, width: 52, height: 42),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('opens over its button, inside the screen', (t) async {
    await t.pumpWidget(page(open: false));
    expect(find.byKey(menu), findsNothing);
    await t.pumpWidget(page(open: true));
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byKey(menu)),
      const Rect.fromLTWH(780 - 250, 20, 250, 146),
    );
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(page(open: false));
    await t.pumpAndSettle();
    expect(find.byKey(menu), findsNothing);
    expect(t.getSize(find.byKey(button)), const Size(52, 42));
  });

  testWidgets('kept open at Escape and closed later, it takes no keyboard', (
    t,
  ) async {
    final had = FocusManager.instance.primaryFocus, asked = <bool>[];
    await t.pumpWidget(page(open: false, onOpenChanged: asked.add));
    await t.tap(find.byKey(button));
    await t.pumpWidget(page(open: true, onOpenChanged: asked.add));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(asked, [true, false]);
    expect(find.byKey(menu), findsOne);
    // The app closes it for a reason of its own.
    await t.pumpWidget(page(open: false, onOpenChanged: asked.add));
    await t.pumpAndSettle();
    final has = FocusManager.instance.primaryFocus;
    expect(has is FocusScopeNode || has == had, isTrue, reason: '$has');
  });

  testWidgets('a tall menu goes past its place no further than a low one', (
    t,
  ) async {
    const from = Rect.fromLTWH(20, 400, 52, 42);
    for (final down in [true, false]) {
      for (final height in [104.0, 146.0, 230.0, 398.0]) {
        final to = Rect.fromLTWH(20, down ? 400 : 442 - height, 250, height),
            motion = UnfoldMotion(t);
        motion
          ..unfold(from, Moves.all)
          ..place(to);
        Future<double> most(int frames) async {
          var past = 0.0;
          for (var i = 0; i < frames; i++) {
            await t.pump(const Duration(milliseconds: 8));
            past = math.max(
              past,
              (motion.rect.center.dy - to.center.dy) * (down ? 1 : -1),
            );
          }
          return past;
        }

        expect(
          await most(90),
          inInclusiveRange(2, 24),
          reason: 'opening, $height high',
        );
        await t.pumpAndSettle();
        expect(motion.rect, rectMoreOrLessEquals(to, epsilon: .1));
        motion.fold(Moves.all);
        expect(
          await most(60),
          inInclusiveRange(12, 32),
          reason: 'closing, $height high',
        );
        await t.pumpAndSettle();
        expect(motion.gone, isTrue);
        motion.dispose();
      }
    }
  });

  testWidgets('opens upwards from the lower half', (t) async {
    await t.pumpWidget(page(open: false, at: Alignment.bottomLeft));
    await t.pumpWidget(page(open: true, at: Alignment.bottomLeft));
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byKey(menu)),
      const Rect.fromLTWH(20, 600 - 20 - 146, 250, 146),
    );
  });

  testWidgets(
    'lies level with the near side of its button, or in the middle with it',
    (t) async {
      for (final (x, left) in [
        (-.5, 197.0),
        (-.04, 260.84),
        (.0, 275.0),
        (.04, 289.16),
        (.5, 353.0),
        (-1.05, 14.0),
        (1.05, 536.0),
      ]) {
        await t.pumpWidget(page(open: false, at: Alignment(x, -.2)));
        await t.pumpWidget(page(open: true, at: Alignment(x, -.2)));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.byKey(menu)).left,
          moreOrLessEquals(left, epsilon: .5),
          reason: '$x',
        );
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('a tap beside it asks to close it, one on it does not', (
    t,
  ) async {
    var asked = 0;
    await t.pumpWidget(
      page(open: false, onOpenChanged: (open) => asked += open ? 100 : 1),
    );
    await t.pumpWidget(
      page(open: true, onOpenChanged: (open) => asked += open ? 100 : 1),
    );
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(find.byKey(menu)));
    expect(asked, 0);
    await t.tapAt(const Offset(100, 500));
    expect(asked, 1);
  });

  testWidgets('is there and gone at once without animations', (t) async {
    await t.pumpWidget(page(open: false, still: true));
    await t.pumpWidget(page(open: true, still: true));
    await t.pump();
    await t.pump();
    expect(
      t.getRect(find.byKey(menu)),
      const Rect.fromLTWH(780 - 250, 20, 250, 146),
    );
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(page(open: false, still: true));
    await t.pump();
    expect(find.byKey(menu), findsNothing);
  });

  // The glass that has come out, or null.
  Rect? drop(WidgetTester t) {
    final pane = find.ancestor(
      of: find.byKey(menu),
      matching: find.byType(GlassPane),
    );
    return pane.evaluate().isEmpty ? null : t.getRect(pane);
  }

  for (final ms in [48, 96, 160, 304]) {
    testWidgets('turns round after $ms ms without a jump', (t) async {
      await t.pumpWidget(page(open: false));
      for (final open in [true, false, true]) {
        await t.pumpWidget(page(open: open));
        var was = drop(t);
        for (var at = 0; at < ms; at += 8) {
          await t.pump(const Duration(milliseconds: 8));
          final now = drop(t);
          // At its fastest it grows by 2 points in a millisecond.
          if (was != null && now != null && was.width > 1) {
            expect(
              (now.width - was.width).abs(),
              lessThan(18),
              reason: '$open after $at ms',
            );
            expect(
              (now.center - was.center).distance,
              lessThan(18),
              reason: '$open after $at ms',
            );
          }
          was = now;
        }
      }
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byKey(menu)),
        const Rect.fromLTWH(780 - 250, 20, 250, 146),
      );
      await t.pumpWidget(page(open: false));
      await t.pumpAndSettle();
      expect(find.byKey(menu), findsNothing);
    });
  }

  testWidgets('turned round while it is a drop still, it goes back as one', (
    t,
  ) async {
    await t.pumpWidget(page(open: false));
    await t.pumpWidget(page(open: true));
    const beat = Duration(milliseconds: 16);
    while ((drop(t)?.width ?? 0) < 60) {
      await t.pump(beat);
    }
    await t.pumpWidget(page(open: false));
    final motion = t.widget<UnfoldStage>(find.byType(UnfoldStage)).motion,
        from = t.getRect(find.byKey(button));
    // It sets off a little after it is asked to.
    await t.pump(const Duration(milliseconds: 64));
    var share = motion.words.share, most = 0.0;
    while (find.byKey(menu).evaluate().isNotEmpty) {
      final now = motion.rect;
      if (now.width > from.width) {
        expect(motion.radius(34), greaterThan(now.shortestSide / 2 * .97));
        expect(now.width / now.height, inInclusiveRange(.7, 1.45));
        // It doesn't leave the button.
        expect(now.inflate(4).overlaps(from), isTrue);
        most = math.max(most, now.width);
      }
      expect(motion.words.share, lessThan(share + .01));
      share = motion.words.share;
      await t.pump(beat);
    }
    expect(most, lessThan(200));
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(button)), from);
  });

  testWidgets('a second tap on the button, while it closes, opens it again', (
    t,
  ) async {
    var open = false, rows = 0;
    late StateSetter set;
    await t.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: GlassScope(
                child: Overlay.wrap(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: GlassUnfold(
                      open: open,
                      onOpenChanged: (on) => set(() => open = on),
                      content: (context) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => rows++,
                        child: const SizedBox(width: 250, height: 146),
                      ),
                      child: const SizedBox(key: button, width: 52, height: 42),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    await t.tapAt(const Offset(774, 21));
    await t.pumpAndSettle();
    expect(open, isTrue);
    await t.tapAt(const Offset(100, 500));
    await t.pump();
    expect(open, isFalse);
    await t.pump(const Duration(milliseconds: 120));
    await t.tapAt(const Offset(774, 21));
    expect((open, rows), (true, 0));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(774, 21));
    expect(rows, 1);
  });
}
