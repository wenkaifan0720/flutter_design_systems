// A pointer or a press over a chosen row keeps it apart from one that is not
// chosen: its wash lies with the choice's, as Material's state layers do.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';
import 'support/pixels.dart';

typedef _Day = ({String name});

const _days = ['Yesterday', 'Today', 'Tomorrow'];

// The row [name]'s ground beside its words, as the screen shows it.
Future<Color> _ground(
  WidgetTester tester,
  GlobalKey stage,
  Finder row,
  String name,
) async {
  final shot = await Shot.of(tester, stage);
  final words = tester.getRect(
    find.descendant(of: row, matching: find.text(name)).first,
  );
  final origin = tester.getTopLeft(find.byKey(stage));
  final at = Offset(words.center.dx, words.top - 4) - origin;
  return shot.at(at.dx.round(), at.dy.round());
}

void main() {
  setUpAll(sketchLoadFonts);

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      Future<void> check(
        WidgetTester tester,
        Widget list,
        Finder Function(String name) row,
      ) async {
        final stage = GlobalKey();
        await pumpSketch(
          tester,
          RepaintBoundary(key: stage, child: list),
          brightness: brightness,
          direction: direction,
        );
        Future<Color> ground(String name) =>
            _ground(tester, stage, row(name), name);
        final plain = await ground('Tomorrow');
        final chosen = await ground('Today');
        expect(apart(chosen, plain), greaterThan(4), reason: 'chosen at rest');

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Tomorrow').first));
        await tester.pumpAndSettle();
        final plainHovered = await ground('Tomorrow');
        await mouse.moveTo(tester.getCenter(find.text('Today').first));
        await tester.pumpAndSettle();
        final chosenHovered = await ground('Today');
        expect(
          apart(chosenHovered, plainHovered),
          greaterThan(4),
          reason: 'a chosen row under the pointer is still the chosen one',
        );
        expect(
          apart(chosenHovered, chosen),
          greaterThan(1),
          reason: 'and it still answers the pointer',
        );
        await mouse.down(tester.getCenter(find.text('Today').first));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 400));
        final chosenPressed = await ground('Today');
        await mouse.cancel();
        await tester.pumpAndSettle();
        expect(
          apart(chosenPressed, plainHovered),
          greaterThan(4),
          reason: 'and under a press',
        );
      }

      testWidgets('a list row, ${brightness.name}, ${direction.name}', (
        tester,
      ) async {
        await check(
          tester,
          Column(
            children: [
              for (final day in _days)
                SketchListTile(
                  title: Text(day),
                  selected: day == 'Today',
                  onTap: () {},
                ),
            ],
          ),
          (name) => find.widgetWithText(SketchListTile, name),
        );
      });

      testWidgets('a data table row, ${brightness.name}, ${direction.name}', (
        tester,
      ) async {
        final days = SketchTableController<_Day>(
          rows: [for (final day in _days) (name: day)],
          columns: [
            SketchDataColumn(id: 'name', label: 'Day', sortKey: (d) => d.name),
          ],
        );
        addTearDown(days.dispose);
        days.toggle((name: 'Today'));
        await check(
          tester,
          SketchDataTable<_Day>(
            controller: days,
            cell: (day, column) => day.name,
          ),
          (name) => find.byType(SketchDataTable<_Day>),
        );
      });
    }
  }
}
