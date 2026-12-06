// The current page is a key among its neighbours, as MUI's and USWDS's
// pagination keep it: a screen reader hears it as the current page (selected;
// the web reads it as aria-current), not as a key that is turned off; it takes
// focus as they do, the pointer shows the click they show, and a press on it
// changes nothing.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget child) => TermApp(
  debugShowCheckedModeBanner: false,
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
      _app(TermPagination(page: 3, pageCount: 7, onChanged: chosen.add)),
    );
    await tester.pumpAndSettle();
    await _expectKeys(tester, TermPagination, chosen);
  });

  testWidgets('a bar turned off shows the arrow over every page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const TermPagination(page: 3, pageCount: 7, onChanged: null)),
    );
    await tester.pumpAndSettle();
    expect(
      await _cursorOver(tester, _key(TermPagination, current: true)),
      SystemMouseCursors.basic,
    );
    expect(
      await _cursorOver(tester, _key(TermPagination, current: false)),
      SystemMouseCursors.basic,
    );
  });
}
