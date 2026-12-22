import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/laws.dart';

import 'solid.dart';

void main() {
  const button = Key('button'), body = Key('body');
  Widget page({
    required bool open,
    ValueChanged<bool>? onOpenChanged,
    Alignment at = Alignment.center,
    bool still = false,
    VoidCallback? onTap,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: Align(
            alignment: at,
            child: GlassPopover(
              open: open,
              onOpenChanged: onOpenChanged,
              content: (context) =>
                  const SizedBox(key: body, width: 144, height: 100),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: const SizedBox(key: button, width: 66, height: 34),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'a tap anywhere on it stays in it, beside its content too, as in a popover on iPhone',
    (t) async {
      final heard = <bool>[];
      await t.pumpWidget(page(open: true, onOpenChanged: heard.add));
      await t.pumpAndSettle();
      expectSolid(t, find.byType(Glass));
      await t.tapAt(
        t.getRect(find.byType(Glass)).topCenter + const Offset(0, 4),
      );
      await t.pumpAndSettle();
      expect(heard, isEmpty);
    },
  );

  testWidgets('points at its button from where there is room', (t) async {
    for (final (at, side) in [
      (Alignment.center, AxisDirection.down),
      (Alignment.topCenter, AxisDirection.up),
      (Alignment.centerLeft, AxisDirection.left),
      (Alignment.centerRight, AxisDirection.right),
      (Alignment.bottomCenter, AxisDirection.down),
    ]) {
      await t.pumpWidget(page(open: false, at: at));
      expect(find.byKey(body), findsNothing);
      await t.pumpWidget(page(open: true, at: at));
      await t.pumpAndSettle();
      final b = t.getRect(find.byKey(button)), p = t.getRect(find.byKey(body));
      expect(p.size, within<Size>(distance: .01, from: const Size(144, 100)));
      final way = switch (side) {
        AxisDirection.down => (p.center.dx - b.center.dx, b.top - p.bottom),
        AxisDirection.up => (p.center.dx - b.center.dx, p.top - b.bottom),
        AxisDirection.left => (p.center.dy - b.center.dy, p.left - b.right),
        AxisDirection.right => (p.center.dy - b.center.dy, b.left - p.right),
      };
      expect(way.$1, moreOrLessEquals(0, epsilon: .01), reason: '$at');
      expect(
        way.$2,
        moreOrLessEquals(GlassTail.height, epsilon: .01),
        reason: '$at',
      );
      expect(
        t.widget<Glass>(find.byType(Glass)).tail!.value,
        GlassTail(side),
        reason: '$at',
      );
      expect(t.binding.hasScheduledFrame, isFalse);
      await t.pumpWidget(page(open: false, at: at));
      await t.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
    }
  });

  testWidgets('a tap beside it asks to close it, one on it does not', (
    t,
  ) async {
    var asked = 0;
    await t.pumpWidget(
      page(open: true, onOpenChanged: (open) => asked += open ? 100 : 1),
    );
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(find.byKey(body)));
    expect(asked, 0);
    await t.tapAt(const Offset(100, 500));
    expect(asked, 1);
  });

  testWidgets('is there and gone at once without animations', (t) async {
    await t.pumpWidget(page(open: false, still: true));
    await t.pumpWidget(page(open: true, still: true));
    await t.pump();
    expect(t.getSize(find.byKey(body)), const Size(144, 100));
    expect(t.getRect(find.byKey(body)).center.dx, 400);
    // The keyboard goes in after that frame.
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(page(open: false, still: true));
    await t.pump();
    expect(find.byKey(body), findsNothing);
  });

  // How wide it is seen, or 0.
  double seen(WidgetTester t) {
    final f = find.byKey(body);
    return f.evaluate().isEmpty ? 0 : t.getRect(f).width;
  }

  for (final ms in [48, 96, 160, 304]) {
    testWidgets('turns round after $ms ms without a jump', (t) async {
      await t.pumpWidget(page(open: false));
      for (final open in [true, false, true, false]) {
        await t.pumpWidget(page(open: open));
        var was = seen(t);
        for (var at = 0; at < ms; at += 8) {
          await t.pump(const Duration(milliseconds: 8));
          final now = seen(t);
          expect((now - was).abs(), lessThan(16), reason: '$open after $at ms');
          was = now;
        }
      }
      await t.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
    });
  }

  testWidgets('the button can be tapped again while it closes', (t) async {
    var taps = 0;
    await t.pumpWidget(page(open: true, onTap: () => taps++));
    await t.pumpAndSettle();
    await t.pumpWidget(page(open: false, onTap: () => taps++));
    await t.pump(const Duration(milliseconds: 40));
    expect(find.byKey(body), findsOneWidget);
    await t.tap(find.byKey(button));
    expect(taps, 1);
    await t.pumpAndSettle();
  });

  test('the corners beside the tail leave room for it', () {
    GlassLaws laws(GlassTail? tail) => GlassLaws(
      size: const Size(144, 100),
      radius: 34,
      kind: GlassKind.regular,
      dark: false,
      rounded: true,
      tail: tail?.resolve(const Size(144, 100)),
    );
    expect(laws(null).foot, 34);
    expect(laws(const GlassTail(AxisDirection.down)).foot, 34);
    expect(
      laws(const GlassTail(AxisDirection.left)).foot,
      moreOrLessEquals(22.9, epsilon: .1),
    );
    expect(
      laws(const GlassTail(AxisDirection.left, 30)).foot,
      moreOrLessEquals(3.3, epsilon: .1),
    );
    expect(laws(const GlassTail(AxisDirection.left, 45)).foot, 0);
  });
}
