// LedgerCarousel.controller: an app's own pager turns the carousel through
// ui_core's RawCarouselController, and the carousel starts on the
// controller's page.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(RawCarouselController pager) => LedgerApp(
  currency: 'USD',
  home: Center(
    child: SizedBox(
      width: 360,
      child: LedgerCarousel(
        controller: pager,
        semanticLabel: 'Slides',
        itemCount: 3,
        itemBuilder: (context, index) => Text('Slide $index'),
      ),
    ),
  ),
);

RawCarouselController _pager(int page) {
  final pager = RawCarouselController(initialPage: page);
  addTearDown(pager.dispose);
  return pager;
}

void main() {
  testWidgets('an app turns the carousel through its controller', (
    tester,
  ) async {
    final pager = _pager(0);
    final heard = <int>[];
    pager.addListener(() => heard.add(pager.page));
    await tester.pumpWidget(_app(pager));
    await tester.pumpAndSettle();
    expect(pager.hasClients, isTrue);
    expect(pager.page, 0);

    unawaited(pager.nextPage());
    await tester.pumpAndSettle();
    expect(pager.page, 1);
    expect(find.text('Slide 1').hitTestable(), findsOneWidget);

    unawaited(pager.animateToPage(2));
    await tester.pumpAndSettle();
    expect(pager.page, 2);
    expect(find.text('Slide 2').hitTestable(), findsOneWidget);

    pager.jumpToPage(0);
    await tester.pumpAndSettle();
    expect(pager.page, 0);
    expect(find.text('Slide 0').hitTestable(), findsOneWidget);
    expect(heard, [1, 2, 0]);
  });

  testWidgets("the carousel starts on its controller's page", (tester) async {
    final pager = _pager(2);
    await tester.pumpWidget(_app(pager));
    await tester.pumpAndSettle();
    expect(pager.page, 2);
    expect(find.text('Slide 2').hitTestable(), findsOneWidget);
    expect(find.text('Slide 0'), findsNothing);
  });

  testWidgets('a carousel taken away lets go of its controller', (
    tester,
  ) async {
    final pager = _pager(0);
    await tester.pumpWidget(_app(pager));
    await tester.pumpWidget(const SizedBox());
    expect(pager.hasClients, isFalse, reason: 'it lets go of the controller');
  });
}
