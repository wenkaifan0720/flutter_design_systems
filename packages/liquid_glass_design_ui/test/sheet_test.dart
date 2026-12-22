import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  const body = Key('body'), phone = Size(440, 600), tablet = Size(834, 1210);

  void on(Size size, String what, Future<void> Function(WidgetTester t) test) =>
      testWidgets(what, (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(t.view.reset);
        await test(t);
      });

  // 500 points high: it closes when it would be more than 254 lower.
  Widget page({
    required bool open,
    ValueChanged<bool>? onOpenChanged,
    bool still = false,
    double height = 500,
  }) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: GlassSheet(
            open: open,
            onOpenChanged: onOpenChanged,
            content: (context) => SizedBox(key: body, height: height),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
  // Under a finger the glass also gives a little, which is seen but takes no part in its place.
  double top(WidgetTester t) => find.byKey(body).evaluate().isEmpty
      ? 600
      : t.getRect(find.byKey(body)).top;

  on(phone, 'comes up from the bottom and goes back there', (t) async {
    await t.pumpWidget(page(open: false));
    expect(find.byKey(body), findsNothing);
    await t.pumpWidget(page(open: true));
    var was = double.infinity;
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(top(t), lessThanOrEqualTo(was + .01));
      was = top(t);
    }
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(body)), const Rect.fromLTWH(8, 92, 424, 500));
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(page(open: false));
    await t.pumpAndSettle();
    expect(find.byKey(body), findsNothing);
  });

  on(phone, 'is no higher than the room there is', (t) async {
    await t.pumpWidget(page(open: true, height: 2000));
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(body)), const Rect.fromLTWH(8, 8, 424, 584));
  });

  on(phone, 'a tap beside it asks to close it, one on it does not', (t) async {
    var asked = 0;
    await t.pumpWidget(
      page(open: true, onOpenChanged: (open) => asked += open ? 100 : 1),
    );
    await t.pumpAndSettle();
    await t.tapAt(const Offset(400, 300));
    expect(asked, 0);
    await t.tapAt(const Offset(400, 40));
    expect(asked, 1);
  });

  on(phone, 'lies over what opened before it', (t) async {
    var sheet = false, under = 0, over = 0;
    late StateSetter set;
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: GlassScope(
            child: Overlay.wrap(
              child: StatefulBuilder(
                builder: (context, setState) {
                  set = setState;
                  return GlassSheet(
                    open: sheet,
                    content: (context) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => over++,
                      child: const SizedBox(height: 580),
                    ),
                    child: Center(
                      child: GlassPopover(
                        open: true,
                        content: (context) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => under++,
                          child: const SizedBox(width: 144, height: 100),
                        ),
                        child: const SizedBox(width: 66, height: 34),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tapAt(const Offset(220, 260));
    expect((under, over), (1, 0));
    set(() => sheet = true);
    await t.pumpAndSettle();
    await t.tapAt(const Offset(220, 260));
    expect((under, over), (1, 1));
  });

  on(phone, 'is there and gone at once without animations', (t) async {
    await t.pumpWidget(page(open: false, still: true));
    await t.pumpWidget(page(open: true, still: true));
    await t.pump();
    expect(top(t), 92);
    // The keyboard goes in after that frame.
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(page(open: false, still: true));
    await t.pump();
    expect(find.byKey(body), findsNothing);
  });

  // Drags it down by [way] in steps of 16 ms and lets go, at once or after a rest. Whether it asked to close.
  Future<bool> drag(
    WidgetTester t,
    double way, {
    double step = 5,
    bool rest = true,
  }) async {
    var open = true;
    await t.pumpWidget(page(open: true, onOpenChanged: (on) => open = on));
    await t.pumpAndSettle();
    final finger = await t.startGesture(const Offset(400, 110));
    var at = Duration.zero;
    for (var y = 0.0; y < way.abs(); y += step) {
      at += const Duration(milliseconds: 16);
      await finger.moveBy(Offset(0, step * way.sign), timeStamp: at);
      await t.pump(const Duration(milliseconds: 16));
    }
    if (rest) {
      await t.pump(const Duration(milliseconds: 300));
      at += const Duration(milliseconds: 300);
    }
    await finger.up(timeStamp: at);
    return !open;
  }

  on(phone, 'follows the finger, and goes back when let go too early', (
    t,
  ) async {
    expect(await drag(t, 200), isFalse);
    expect(top(t), inInclusiveRange(92 + 185, 92 + 202));
    await t.pumpAndSettle();
    expect(top(t), 92);
  });

  on(phone, 'asks to close past half its height', (t) async {
    expect(await drag(t, 240), isFalse);
    await t.pumpAndSettle();
    expect(await drag(t, 280), isTrue);
  });

  on(phone, 'asks to close after a quick swipe, but not after a slow one', (
    t,
  ) async {
    expect(await drag(t, 100, step: 10, rest: false), isFalse);
    await t.pumpAndSettle();
    expect(await drag(t, 100, step: 25, rest: false), isTrue);
  });

  on(phone, 'gives way upwards less and less, and only gets higher', (t) async {
    expect(await drag(t, -80), isFalse);
    final b = t.getRect(find.byKey(body));
    expect(b.bottom, moreOrLessEquals(592, epsilon: 2));
    expect(b.top, inInclusiveRange(92 - 35, 92 - 20));
    await t.pumpAndSettle();
    expect(top(t), 92);
  });

  on(phone, 'starts to follow after a few points, whatever lies on it', (
    t,
  ) async {
    await t.pumpWidget(page(open: true, onOpenChanged: (_) {}));
    await t.pumpAndSettle();
    final finger = await t.startGesture(const Offset(220, 110));
    await finger.moveBy(const Offset(0, 8));
    await t.pump(const Duration(milliseconds: 300));
    expect(top(t), moreOrLessEquals(92, epsilon: 2));
    await finger.moveBy(const Offset(0, 8));
    await finger.moveBy(const Offset(0, 8));
    await t.pump();
    expect(top(t), moreOrLessEquals(100, epsilon: 2));
    await finger.up();
    await t.pumpAndSettle();
  });

  on(tablet, 'is a card on a wide screen, at the lower end of its room', (
    t,
  ) async {
    await t.pumpWidget(page(open: true, height: 370, onOpenChanged: (_) {}));
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byKey(body)),
      const Rect.fromLTWH(127, 565, 580, 370),
    );

    // Pulled up it goes along, and keeps its height.
    final finger = await t.startGesture(const Offset(417, 800));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, -12));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 300));
    final up = t.getRect(find.byKey(body));
    expect(up.height, moreOrLessEquals(370, epsilon: 4));
    expect(up.bottom, inInclusiveRange(935 - 42, 935 - 30));
    await finger.up();
    await t.pumpWidget(page(open: true, height: 2000));
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byKey(body)),
      const Rect.fromLTWH(127, 275, 580, 660),
    );
  });

  on(tablet, 'a card closes past half its way out', (t) async {
    for (final (way, closes) in [(312.0, false), (348.0, true)]) {
      var open = true;
      await t.pumpWidget(
        page(open: true, height: 370, onOpenChanged: (on) => open = on),
      );
      await t.pumpAndSettle();
      final finger = await t.startGesture(const Offset(417, 600));
      for (var y = 0.0; y < way; y += 12) {
        await finger.moveBy(const Offset(0, 12));
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 300));
      await finger.up(timeStamp: const Duration(seconds: 2));
      expect(open, !closes, reason: '$way');
      await t.pumpAndSettle();
    }
  });

  on(tablet, 'turns into one along the bottom when there is less room', (
    t,
  ) async {
    await t.pumpWidget(page(open: true, height: 370));
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(596, 1210);
    await t.pump();
    expect(t.getRect(find.byKey(body)), const Rect.fromLTWH(8, 832, 580, 370));
    t.view.physicalSize = const Size(597, 1210);
    await t.pump();
    expect(
      t.getRect(find.byKey(body)),
      const Rect.fromLTWH(8.5, 565, 580, 370),
    );
  });

  for (final ms in [48, 96, 160, 304]) {
    on(phone, 'turns round after $ms ms without a jump', (t) async {
      await t.pumpWidget(page(open: false));
      for (final open in [true, false, true, false]) {
        await t.pumpWidget(page(open: open));
        var was = top(t).clamp(0, 600);
        for (var at = 0; at < ms; at += 8) {
          await t.pump(const Duration(milliseconds: 8));
          final now = top(t).clamp(0, 600);
          // At its fastest it makes 3.4 points in a millisecond.
          expect((now - was).abs(), lessThan(30), reason: '$open after $at ms');
          was = now;
        }
      }
      await t.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
    });
  }

  on(phone, 'a finger can catch it on its way', (t) async {
    await t.pumpWidget(page(open: true, onOpenChanged: (_) {}));
    await t.pump();
    await t.pump(const Duration(milliseconds: 160));
    final was = top(t);
    expect(was, inExclusiveRange(92, 500));
    final finger = await t.startGesture(Offset(400, was + 40));
    await finger.moveBy(const Offset(0, 11));
    await t.pump(const Duration(milliseconds: 16));
    await finger.moveBy(const Offset(0, 20));
    await t.pump(const Duration(milliseconds: 16));
    final held = top(t);
    await t.pump(const Duration(milliseconds: 200));
    expect(top(t), moreOrLessEquals(held, epsilon: 2));
    await finger.up();
    await t.pumpAndSettle();
    expect(top(t), 92);
  });
}
