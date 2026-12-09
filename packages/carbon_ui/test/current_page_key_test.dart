// The current page is a key among its neighbours, as MUI's and USWDS's
// pagination keep it: a screen reader hears it as the current page (selected;
// the web reads it as aria-current), the pointer shows the click its
// neighbours show, and a press on it changes nothing. Page dots keep the shown
// page's dot the same way, the carousel's dots among them.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget child) => CarbonApp(
  home: Center(
    child: SizedBox(width: 720, child: Center(child: child)),
  ),
);

// A key of [bar]: the current one, or the first of the others.
Finder _key(Type bar, {required bool current}) => find
    .descendant(
      of: find.byType(bar),
      matching: find.byWidgetPredicate(
        (w) => w is RawButton && w.semanticSelected == current,
      ),
    )
    .first;

Future<MouseCursor?> _cursorOver(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(target));
  await tester.pump();
  final shown = RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
    1,
  );
  await mouse.removePointer();
  await tester.pump();
  return shown;
}

// The current key and a neighbour: both pressable keys, the current one said
// as chosen; both show the click; a press on the current one changes nothing.
Future<void> _expectKeys(
  WidgetTester tester,
  Type bar,
  List<int> chosen,
) async {
  final current = _key(bar, current: true);
  final other = _key(bar, current: false);
  final semantics = tester.ensureSemantics();
  try {
    expect(
      tester.getSemantics(current),
      isSemantics(
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(other),
      isSemantics(
        isButton: true,
        isSelected: false,
        isEnabled: true,
        isFocusable: true,
      ),
    );
  } finally {
    semantics.dispose();
  }
  expect(await _cursorOver(tester, current), SystemMouseCursors.click);
  expect(await _cursorOver(tester, other), SystemMouseCursors.click);
  await tester.tap(current);
  await tester.pumpAndSettle();
  expect(
    chosen,
    isEmpty,
    reason: 'a press on the current page changes nothing',
  );
  await tester.tap(other);
  await tester.pumpAndSettle();
  expect(chosen, hasLength(1));
}

void main() {
  testWidgets('the current page is a key among its neighbours', (tester) async {
    final chosen = <int>[];
    await tester.pumpWidget(
      _app(CarbonPagination(page: 3, pageCount: 7, onPageChanged: chosen.add)),
    );
    await tester.pumpAndSettle();
    await _expectKeys(tester, CarbonPagination, chosen);
  });

  testWidgets('a bar turned off shows the arrow over the page shown and the '
      'not-allowed sign over the others', (tester) async {
    await tester.pumpWidget(
      _app(const CarbonPagination(page: 3, pageCount: 7, onPageChanged: null)),
    );
    await tester.pumpAndSettle();
    expect(
      await _cursorOver(tester, _key(CarbonPagination, current: true)),
      SystemMouseCursors.basic,
    );
    expect(
      await _cursorOver(tester, _key(CarbonPagination, current: false)),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('the shown dot is a key among the other dots', (tester) async {
    final chosen = <int>[];
    await tester.pumpWidget(
      _app(CarbonPageDots(pageCount: 4, page: 1, onPageChanged: chosen.add)),
    );
    await tester.pumpAndSettle();
    await _expectKeys(tester, CarbonPageDots, chosen);
  });

  testWidgets(
    "the carousel's dot for the slide shown takes the click and keeps the slide",
    (tester) async {
      final turned = <int>[];
      await tester.pumpWidget(
        _app(
          CarbonCarousel(
            itemCount: 3,
            onPageChanged: turned.add,
            itemBuilder: (context, index) => Text('Slide $index'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final shown = _key(CarbonPageDots, current: true);
      expect(await _cursorOver(tester, shown), SystemMouseCursors.click);
      await tester.tap(shown);
      await tester.pumpAndSettle();
      expect(turned, isEmpty);
      expect(find.text('Slide 0').hitTestable(), findsOneWidget);
    },
  );
}
