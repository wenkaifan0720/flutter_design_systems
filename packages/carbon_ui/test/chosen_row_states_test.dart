// A pointer or a press over a chosen row keeps it apart from one that is not
// chosen: its wash lies with the choice's, as Material's state layers do.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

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
  setUpAll(carbonLoadFonts);

  for (final brightness in Brightness.values) {
    testWidgets('an open select\'s option, ${brightness.name}', (tester) async {
      await pumpCarbon(
        tester,
        CarbonSelect<String>(
          items: [
            for (final day in _days) CarbonSelectItem(value: day, label: day),
          ],
          value: 'Today',
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      final c = CarbonTheme.of(tester.element(find.text('Tomorrow'))).colors;
      // The wash under an open option's words.
      Color? wash(String day) =>
          (tester
                      .widgetList<DecoratedBox>(
                        find.ancestor(
                          of: find.text(day).last,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .first
                      .decoration
                  as BoxDecoration)
              .color;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Tomorrow')));
      await tester.pumpAndSettle();
      expect(wash('Tomorrow'), c.layerHover01);
      expect(wash('Today'), c.layerSelected01);
      await mouse.moveTo(tester.getCenter(find.text('Today').last));
      await tester.pumpAndSettle();
      expect(wash('Today'), c.layerSelectedHover01);
    });
  }

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      Future<void> check(
        WidgetTester tester,
        Widget list,
        Finder Function(String name) row,
      ) async {
        final stage = GlobalKey();
        await pumpCarbon(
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
                CarbonListTile(
                  title: Text(day),
                  selected: day == 'Today',
                  onTap: () {},
                ),
            ],
          ),
          (name) => find.widgetWithText(CarbonListTile, name),
        );
      });

      testWidgets('a data table row, ${brightness.name}, ${direction.name}', (
        tester,
      ) async {
        final days = CarbonTableController<_Day>(
          rows: [for (final day in _days) (name: day)],
          columns: [
            CarbonDataColumn(id: 'name', label: 'Day', sortKey: (d) => d.name),
          ],
        );
        addTearDown(days.dispose);
        days.toggle((name: 'Today'));
        await check(
          tester,
          CarbonDataTable<_Day>(
            controller: days,
            cell: (day, column) => day.name,
          ),
          (name) => find.byType(CarbonDataTable<_Day>),
        );
      });
    }
  }
}
