import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets("an off date picker's wheels are off too: the arrow over them, "
      "and a drag turns nothing", (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Center(
          child: SizedBox(
            width: 400,
            child: LedgerDatePicker(
              labelText: 'Day',
              presentation: LedgerDatePickerPresentation.wheel,
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 11, 30),
              currentDate: DateTime(2026, 11, 12),
              value: DateTime(2026, 11, 12),
              onChanged: null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wheel = find.byType(ListWheelScrollView).first;
    final before = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: wheel,
                matching: find.byWidgetPredicate((w) => w is Scrollable),
              )
              .first,
        )
        .position
        .pixels;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(wheel));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
    await mouse.down(tester.getCenter(wheel));
    for (var i = 0; i < 4; i++) {
      await mouse.moveBy(const Offset(0, -24));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();
    final after = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: wheel,
                matching: find.byWidgetPredicate((w) => w is Scrollable),
              )
              .first,
        )
        .position
        .pixels;
    expect(after, before);
  });
}
