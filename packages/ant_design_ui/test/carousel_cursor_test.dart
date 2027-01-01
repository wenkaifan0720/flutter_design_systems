// An arrow of a carousel that leads nowhere is not there to see, and no hand shows over it.
import 'dart:ui' show PointerDeviceKind;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('the hand is over the arrow that leads on alone', (tester) async {
    await show(
      tester,
      AntCarousel(
        showArrows: true,
        height: 160,
        itemCount: 3,
        itemBuilder: (context, i) => Center(child: Text('Page $i')),
      ),
    );
    final words = RawWidgetsLocalizations.of(
      tester.element(find.byType(AntCarousel)),
    );
    Finder arrow(String name) => find.byWidgetPredicate(
      (widget) => widget is RawButton && widget.semanticLabel == name,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    Future<MouseCursor> over(Finder arrow) async {
      await mouse.moveTo(tester.getCenter(arrow));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    }

    expect(await over(arrow(words.nextPageTooltip)), SystemMouseCursors.click);
    expect(
      await over(arrow(words.previousPageTooltip)),
      isNot(SystemMouseCursors.click),
    );
  });
}
