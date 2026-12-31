import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Two fingers on a trackpad scroll. What they pass over keeps its value: a
// slider, a switch, stars.
void main() {
  Widget box(double width, double height, [int color = 0xFF808080]) => SizedBox(
    width: width,
    height: height,
    child: ColoredBox(color: Color(color)),
  );

  Future<void> swipe(WidgetTester t, Offset at, Offset by) async {
    final g = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(at);
    for (var i = 1; i <= 10; i++) {
      await g.panZoomUpdate(at, pan: by * (i / 10));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.panZoomEnd();
    await t.pumpAndSettle();
  }

  final heard = <Object?>[];
  setUp(heard.clear);

  Widget slider(Axis axis) => RawSlider(
    axis: axis,
    value: .5,
    onChanged: heard.add,
    onChangeStart: heard.add,
    trackBuilder: (_, _) => axis == Axis.horizontal ? box(300, 8) : box(8, 300),
  );

  final controls = <String, Widget>{
    'a slider': slider(Axis.horizontal),
    'a slider with two thumbs': RawRangeSlider(
      values: const RawRangeValues(.2, .8),
      onChanged: heard.add,
      trackBuilder: (_, _) => box(300, 8),
      thumbBuilder: (_, _, _) => box(20, 20),
    ),
    'a switch': RawSwitchDrag(
      value: false,
      onChanged: heard.add,
      builder: (_, thumb) {
        if (thumb.isHeld) heard.add('held');
        return box(60, 30);
      },
    ),
    'stars': RawRating(
      value: 3,
      onChanged: heard.add,
      itemBuilder: (_, _) => box(40, 40),
    ),
    'a slide to confirm': RawSlideToConfirm(
      label: 'Pay',
      onConfirm: () async => heard.add('paid'),
      thumbExtent: 200,
      builder: (_, slide) {
        if (slide.progress > 0) heard.add(slide.progress);
        return box(300, 50);
      },
    ),
    'a divider': RawSplitView(
      hitExtent: 300,
      onChanged: heard.add,
      first: box(150, 60),
      second: box(150, 60),
      dividerBuilder: (_, _, _) => box(1, 60),
    ),
  };
  for (final MapEntry(key: name, value: control) in controls.entries) {
    testWidgets('to the side over $name', (t) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: page,
                child: SizedBox(
                  width: 1200,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(width: 300, height: 60, child: control),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      heard.clear();
      await swipe(t, const Offset(330, 300), const Offset(-100, 0));
      expect(heard, isEmpty);
      expect(page.offset, greaterThan(50), reason: 'the page scrolls');
    });
  }

  testWidgets('up and down over an upright slider', (t) async {
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          controller: page,
          children: [
            Center(child: SizedBox(height: 300, child: slider(Axis.vertical))),
            box(10, 2000),
          ],
        ),
      ),
    );
    await swipe(t, const Offset(400, 150), const Offset(0, -100));
    expect(heard, isEmpty);
    expect(page.offset, greaterThan(50));
  });

  testWidgets('over a scroll bar the page goes with the fingers', (t) async {
    const thumb = Key('thumb');
    final page = ScrollController(initialScrollOffset: 600);
    addTearDown(page.dispose);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: RawScrollArea(
            controller: page,
            semanticLabel: 'Terms',
            visibility: RawScrollbarVisibility.always,
            thumbBuilder: (_, _) =>
                const ColoredBox(key: thumb, color: Color(0xFF808080)),
            child: ListView(controller: page, children: [box(10, 3000)]),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await swipe(t, t.getCenter(find.byKey(thumb)), const Offset(0, -60));
    expect(page.offset, inInclusiveRange(620, 700));
    page.jumpTo(600);
    await t.pump();
    // The wheel too, on the thumb and beside it.
    for (final at in [
      t.getCenter(find.byKey(thumb)),
      t.getBottomRight(find.byType(RawScrollArea)) - const Offset(4, 4),
    ]) {
      final was = page.offset;
      final mouse = TestPointer(9, PointerDeviceKind.mouse)..hover(at);
      await t.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
      await t.pumpAndSettle();
      expect(page.offset, was + 40);
    }
  });
}
