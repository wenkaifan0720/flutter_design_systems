// While a divider is dragged, the web views of a page leave the pointer to the app.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/web_views.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  late List<bool> heard;
  final before = WebViews.setHear;
  setUp(() {
    heard = [];
    WebViews.setHear = ({required hear}) => heard.add(hear);
  });
  tearDown(() => WebViews.setHear = before);

  Widget split() => Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: RawSplitView(
        first: const SizedBox.expand(),
        second: const SizedBox.expand(),
        dividerBuilder: (context, states, axis) => const SizedBox.expand(),
      ),
    ),
  );

  Future<TestGesture> drag(WidgetTester tester) async {
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(RawSplitView)),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(heard, [false]);
    return drag;
  }

  testWidgets('until it is let go', (tester) async {
    await tester.pumpWidget(split());
    final held = await drag(tester);
    await held.moveBy(const Offset(20, 0));
    await held.up();
    await tester.pump();
    expect(heard, [false, true]);
  });

  testWidgets('until Escape', (tester) async {
    await tester.pumpWidget(split());
    final held = await drag(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(heard, [false, true]);
    await held.up();
    expect(heard, [false, true]);
  });

  testWidgets('until the divider is gone', (tester) async {
    await tester.pumpWidget(split());
    final held = await drag(tester);
    await tester.pumpWidget(const SizedBox());
    expect(heard, [false, true]);
    await held.up();
  });
}
