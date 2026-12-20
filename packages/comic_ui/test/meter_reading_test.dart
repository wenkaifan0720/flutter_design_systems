// A meter's figure: the reader's own digits, never a long run of decimals,
// and a reading of its own (the value against its goal) in place of it.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

Widget _app(Widget meter) => ComicApp(
  home: Center(child: SizedBox(width: 320, child: meter)),
);

void main() {
  testWidgets('a meter says a reading of its own in place of its figure', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const ComicMeter(
          label: Text('Hours used'),
          value: 118,
          max: 160,
          unit: 'h',
          valueLabel: Text('118 h of 160 h'),
        ),
      ),
    );
    expect(find.text('118 h of 160 h'), findsOneWidget);
    expect(find.text('118 h'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hours used')),
      isSemantics(label: 'Hours used', value: '118 h of 160 h'),
    );
    semantics.dispose();
  });

  testWidgets('a meter writes a fraction as a figure, not its float', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ComicMeter(
          label: Text('Hours used'),
          value: 118 + 1 / 3,
          max: 160,
          unit: 'h',
        ),
      ),
    );
    expect(find.textContaining('118.3333'), findsNothing);
    expect(find.textContaining(RegExp(r'^118\.3 ?\d* h$')), findsOneWidget);
  });
}
