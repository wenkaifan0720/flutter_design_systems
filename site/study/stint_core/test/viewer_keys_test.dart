// A file viewer's keys: the arrows turn the files the way the words read
// wherever the focus is in the viewer, and Home and End go to the first and
// the last.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

Future<RawCarouselController> _viewer(
  WidgetTester tester,
  TextDirection direction,
) async {
  final pager = RawCarouselController();
  addTearDown(pager.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ViewerKeys(
          pager: pager,
          count: 3,
          child: Column(
            children: [
              SizedBox(
                height: 200,
                child: RawCarousel(
                  controller: pager,
                  itemCount: 3,
                  itemBuilder: (_, i) => Text('file $i'),
                ),
              ),
              // A key elsewhere in the viewer, as Close is.
              Focus(child: const SizedBox(width: 40, height: 40)),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pager;
}

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    testWidgets(
      'the arrows turn the files the way the words read (${direction.name})',
      (tester) async {
        final pager = await _viewer(tester, direction);
        expect(pager.page, 0);
        await tester.sendKeyEvent(
          rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
        );
        await tester.pumpAndSettle();
        expect(pager.page, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(pager.page, 2);
        // Past the last, the key does nothing.
        await tester.sendKeyEvent(
          rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
        );
        await tester.pumpAndSettle();
        expect(pager.page, 2);
        await tester.sendKeyEvent(
          rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
        );
        await tester.pumpAndSettle();
        expect(pager.page, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(pager.page, 0);
      },
    );
  }

  testWidgets('the keys work with the focus on another key in the viewer', (
    tester,
  ) async {
    final pager = await _viewer(tester, TextDirection.ltr);
    final close = Focus.of(tester.element(find.byType(SizedBox).last));
    close.requestFocus();
    await tester.pump();
    expect(close.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(pager.page, 1);
  });
}
