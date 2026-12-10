// RawCarousel.slidePadding: room round each slide inside its page (as for a
// slide's shadow). A slow swipe turns at half the slide, as on a carousel
// whose slide fills its page; a fling turns as a page's does.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _page = 386.0;
const _reach = 18.0;

Widget _view({
  EdgeInsetsGeometry slidePadding = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  ValueChanged<int>? onPageChanged,
}) => harness(
  Directionality(
    textDirection: direction,
    child: Center(
      child: SizedBox(
        width: _page,
        height: 200,
        child: RawCarousel(
          itemCount: 3,
          slidePadding: slidePadding,
          onPageChanged: onPageChanged,
          itemBuilder: (context, i) => SizedBox.expand(
            key: ValueKey('slide $i'),
            child: Text('slide $i'),
          ),
        ),
      ),
    ),
  ),
);

// A finger drags [by] along the slides, stops, and lifts: no fling.
Future<void> _swipe(WidgetTester tester, double by) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(RawCarousel)),
    kind: PointerDeviceKind.touch,
  );
  for (var i = 1; i <= 8; i++) {
    await gesture.moveBy(Offset(by / 8, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await tester.pumpAndSettle();
}

int _shown(WidgetTester tester) {
  for (var i = 0; i < 3; i++) {
    final slide = find.byKey(ValueKey('slide $i'));
    if (slide.evaluate().isEmpty) continue;
    final x = tester.getCenter(slide).dx;
    if ((x - tester.getCenter(find.byType(RawCarousel)).dx).abs() < 1) {
      return i;
    }
  }
  return -1;
}

void main() {
  const half = (_page - 2 * _reach) / 2; // 175

  testWidgets('the padding sits round each slide inside its page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _view(slidePadding: const EdgeInsets.symmetric(horizontal: _reach)),
    );
    expect(tester.getSize(find.byKey(const ValueKey('slide 0'))).width, 350);
  });

  testWidgets('with room round the slide, a swipe past half the slide turns', (
    tester,
  ) async {
    final changes = <int>[];
    await tester.pumpWidget(
      _view(
        slidePadding: const EdgeInsets.symmetric(horizontal: _reach),
        onPageChanged: changes.add,
      ),
    );
    await _swipe(tester, -(half + 4));
    expect(_shown(tester), 1);
    expect(changes, [1]);
    // And back, from the second slide.
    await _swipe(tester, half + 4);
    expect(_shown(tester), 0);
  });

  testWidgets('with room round the slide, a swipe short of half settles back', (
    tester,
  ) async {
    await tester.pumpWidget(
      _view(slidePadding: const EdgeInsets.symmetric(horizontal: _reach)),
    );
    await _swipe(tester, -(half - 4));
    expect(_shown(tester), 0);
  });

  testWidgets('without room, a swipe turns at half the page, as before', (
    tester,
  ) async {
    await tester.pumpWidget(_view());
    await _swipe(tester, -(_page / 2 - 4));
    expect(_shown(tester), 0);
    await _swipe(tester, -(_page / 2 + 4));
    expect(_shown(tester), 1);
  });

  testWidgets('right to left, a swipe past half the slide turns', (
    tester,
  ) async {
    await tester.pumpWidget(
      _view(
        slidePadding: const EdgeInsetsDirectional.only(
          start: _reach,
          end: _reach,
        ),
        direction: TextDirection.rtl,
      ),
    );
    await _swipe(tester, half + 4);
    expect(_shown(tester), 1);
  });

  testWidgets('a fling turns however short', (tester) async {
    await tester.pumpWidget(
      _view(slidePadding: const EdgeInsets.symmetric(horizontal: _reach)),
    );
    await tester.fling(find.byType(RawCarousel), const Offset(-80, 0), 1000);
    await tester.pumpAndSettle();
    expect(_shown(tester), 1);
  });
}
