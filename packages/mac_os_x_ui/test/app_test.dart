import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  Widget rows(int count, {bool shrinkWrap = false}) => ListView(
    shrinkWrap: shrinkWrap,
    children: [
      for (var i = 0; i < count; i++)
        SizedBox(height: 20, child: Text('Row $i')),
    ],
  );

  testWidgets('a page is there at once, and gone at once', (tester) async {
    await tester.pumpWidget(
      MacOsXApp(
        home: Builder(
          builder: (context) => MacOsXButton(
            onPressed: () => Navigator.push(
              context,
              MacOsXPageRoute<void>(
                builder: (context) => MacOsXButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ),
            ),
            child: const Text('Next'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Next'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.text('Back'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Back'), findsNothing);
    expect(find.text('Next'), findsOneWidget);
  }, variant: desktop);

  testWidgets('a list on a desktop has a bar beside it while it scrolls', (
    tester,
  ) async {
    Widget page(int count) => MacOsXApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 200, height: 100, child: rows(count)),
      ),
    );
    await tester.pumpWidget(page(4));
    expect(tester.getSize(find.byType(Viewport)).width, 200);
    await tester.pumpWidget(page(10));
    await tester.pump();
    expect(tester.getSize(find.byType(Viewport)).width, 185);
    expect(
      tester.getRect(find.byType(MacOsXScrollbar).first),
      const Rect.fromLTWH(185, 0, 15, 100),
    );
    await tester.tapAt(const Offset(192, 92));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      16,
    );
  }, variant: desktop);

  testWidgets('a list is as high as its rows with shrinkWrap', (tester) async {
    Widget page(int count) => MacOsXApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200, maxHeight: 100),
          child: rows(count, shrinkWrap: true),
        ),
      ),
    );
    await tester.pumpWidget(page(3));
    expect(tester.getSize(find.byType(ListView)), const Size(200, 60));
    await tester.pumpWidget(page(10));
    await tester.pump();
    expect(tester.getSize(find.byType(ListView)), const Size(200, 100));
    expect(tester.getSize(find.byType(MacOsXScrollbar).first).height, 100);
  }, variant: desktop);

  testWidgets('a list has no bar where there is a finger', (tester) async {
    await tester.pumpWidget(MacOsXApp(home: rows(100)));
    expect(find.byType(MacOsXScrollbar), findsNothing);
  }, variant: phone);

  testWidgets('the app gives its theme and its behaviour', (tester) async {
    await tester.pumpWidget(
      MacOsXApp(
        theme: const MacOsXThemeData.light().copyWith(
          tooltipStyle: const MacOsXStyle(
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
          ),
        ),
        home: const Text('Here'),
      ),
    );
    final context = tester.element(find.text('Here'));
    expect(MacOsXTheme.of(context).tooltipStyle, isNotNull);
    expect(ScrollConfiguration.of(context), isA<MacOsXScrollBehavior>());
    expect(find.byType(MacOsXGround), findsOneWidget);
  });
}
