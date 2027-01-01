// A row lifted out of a reorderable list leaves the line above it in the list.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

/// The lines one can see.
int _lines(WidgetTester tester) => find
    .byType(GlossEngravedLine)
    .evaluate()
    .where(
      (line) =>
          line.findAncestorWidgetOfExactType<Visibility>()?.visible ?? true,
    )
    .length;

void main() {
  testWidgets('a lifted row takes no line along', (tester) async {
    await tester.pumpWidget(
      GlossApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 300,
            child: GlossReorderableList<String>(
              items: const ['Park', 'Market', 'Pier'],
              labelOf: (stop) => stop,
              onReorder: (_, _) {},
              itemBuilder: (context, stop) => Text(stop),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_lines(tester), 2);

    final row = tester.getRect(find.byKey(const ValueKey<Object>('Market')));
    final hand = await tester.startGesture(
      Offset(row.left + 24, row.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await hand.moveBy(const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(_lines(tester), 1, reason: 'the lifted row has none');
    await hand.up();
    await tester.pumpAndSettle();
    expect(_lines(tester), 2);
  });
}
