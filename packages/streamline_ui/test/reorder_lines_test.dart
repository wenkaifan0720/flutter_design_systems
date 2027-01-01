// The line between two rows of a reorderable list stays in the list as a row is taken up.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

/// The lines one can see.
int _lines() => find
    .byType(StreamlineDivider)
    .evaluate()
    .where(
      (line) =>
          line.findAncestorWidgetOfExactType<Visibility>()?.visible ?? true,
    )
    .length;

void main() {
  testWidgets('a row that is taken up has no line', (tester) async {
    await tester.pumpWidget(
      StreamlineApp(
        home: StreamlineReorderableList<String>(
          items: const ['Park', 'Market', 'Pier'],
          labelOf: (stop) => stop,
          onReorder: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_lines(), 2);
    final hand = await tester.startGesture(
      tester.getCenter(find.text('Market')),
    );
    await tester.pump(const Duration(seconds: 1));
    await hand.moveBy(const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(_lines(), 1);
    await hand.up();
    await tester.pumpAndSettle();
    expect(_lines(), 2);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
