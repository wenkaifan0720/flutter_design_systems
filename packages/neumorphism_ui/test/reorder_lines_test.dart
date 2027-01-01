// One line between two rows of a reorderable list, also when the rows are list tiles, and none in the row that is lifted.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/ornaments.dart'
    show NeumorphicEngraved;

import 'support.dart';

/// The lines one can see.
int _lines(WidgetTester tester) => find
    .byType(NeumorphicEngraved)
    .evaluate()
    .where(
      (line) =>
          line.findAncestorWidgetOfExactType<Visibility>()?.visible ?? true,
    )
    .length;

void main() {
  for (final (name, row) in <(String, Widget Function(String))>[
    (
      'list tiles',
      (stop) => NeumorphicListTile(title: Text(stop), onPressed: () {}),
    ),
    ('texts', Text.new),
  ]) {
    testWidgets('a reorderable list of $name', (tester) async {
      await tester.pumpWidget(
        neumorphicApp(
          SizedBox(
            height: 300,
            child: NeumorphicReorderableListView<String>(
              items: const ['Park', 'Market', 'Pier'],
              labelOf: (stop) => stop,
              onReorder: (_, _) {},
              itemBuilder: (context, stop) => row(stop),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_lines(tester), 2);
      expect(
        tester
            .widgetList<NeumorphicRuled>(find.byType(NeumorphicRuled))
            .where((tile) => tile.rule),
        isEmpty,
        reason: 'a tile draws no line of its own',
      );

      final hand = await tester.startGesture(
        tester.getCenter(find.text('Market')),
      );
      await tester.pump(const Duration(seconds: 1));
      await hand.moveBy(const Offset(0, 20));
      await tester.pumpAndSettle();
      expect(_lines(tester), 1, reason: 'the lifted row has none');
      await hand.up();
      await tester.pumpAndSettle();
      expect(_lines(tester), 2);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
