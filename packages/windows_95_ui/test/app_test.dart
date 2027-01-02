import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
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
      Win95App(
        home: Builder(
          builder: (context) => Win95Button(
            onPressed: () => Navigator.push(
              context,
              Win95PageRoute<void>(
                builder: (context) => Win95Button(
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
    Widget page(int count) => Win95App(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 200, height: 100, child: rows(count)),
      ),
    );
    await tester.pumpWidget(page(4));
    expect(tester.getSize(find.byType(Viewport)).width, 200);
    await tester.pumpWidget(page(10));
    await tester.pump();
    expect(tester.getSize(find.byType(Viewport)).width, 184);
    expect(
      tester.getRect(find.byType(Win95Scrollbar).first),
      const Rect.fromLTWH(184, 0, 16, 100),
    );
    await tester.tapAt(const Offset(192, 92));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      16,
    );
  }, variant: desktop);

  testWidgets('a list is as high as its rows with shrinkWrap', (tester) async {
    Widget page(int count) => Win95App(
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
    expect(tester.getSize(find.byType(Win95Scrollbar).first).height, 100);
  }, variant: desktop);

  testWidgets('a list has no bar where there is a finger', (tester) async {
    await tester.pumpWidget(Win95App(home: rows(100)));
    expect(find.byType(Win95Scrollbar), findsNothing);
  }, variant: phone);

  testWidgets('a text field of several lines has a bar at its edge', (
    tester,
  ) async {
    final text = TextEditingController(text: 'One\nTwo');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      Win95App(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: Win95TextField(controller: text, minLines: 3, maxLines: 3),
          ),
        ),
      ),
    );
    Rect bar() => tester.getRect(find.byType(Win95Scrollbar).first);
    final field = tester.getRect(find.byType(Win95Paint).first);
    expect(bar().isEmpty, isTrue);
    text.text = List.filled(8, 'A line').join('\n');
    await tester.pump();
    await tester.pump();
    expect(bar(), Rect.fromLTWH(field.right - 18, 2, 16, field.height - 4));
    expect(tester.getRect(find.byType(Win95Paint).first), field);
    expect(find.byType(Win95Scrollbar), findsOneWidget);
    await tester.tapAt(const Offset(20, 10), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    final caret = text.selection;
    await tester.tapAt(
      bar().bottomCenter - const Offset(0, 8),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(seconds: 1));
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    expect(state.widget.scrollController!.offset, 16);
    expect(text.selection, caret);
    expect(state.widget.focusNode.hasFocus, isTrue);
  }, variant: desktop);

  testWidgets('the app gives its theme and its behaviour', (tester) async {
    await tester.pumpWidget(
      Win95App(
        theme: Win95ThemeData(year: Win95Year.y1995),
        home: const Text('Here'),
      ),
    );
    final context = tester.element(find.text('Here'));
    expect(Win95Theme.of(context).year, Win95Year.y1995);
    expect(ScrollConfiguration.of(context), isA<Win95ScrollBehavior>());
  });
}
