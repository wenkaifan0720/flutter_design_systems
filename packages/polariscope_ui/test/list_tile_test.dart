import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    PolariscopeApp(
      theme: PolariscopeThemeData.day(),
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 360, child: child),
        ),
      ),
    );

void main() {
  testWidgets('a tile can be measured: rows of tiles stand as tall', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PolariscopeListTile(
                  title: const Text('Open tasks'),
                  subtitle: const Text('12'),
                  onTap: () {},
                ),
              ),
              const Expanded(
                child: PolariscopeListTile(
                  title: Text('Hours this week, a label long enough to wrap'),
                  trailing: Text('31h'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final tiles = find.byType(PolariscopeListTile);
    expect(
      tester.getSize(tiles.first).height,
      tester.getSize(tiles.last).height,
    );
  });

  testWidgets('the value stands at the row end, in either direction', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _app(
          const PolariscopeListTile(
            leading: PolariscopeIcon(PolariscopeIcons.bell),
            title: Text('Reminders'),
            trailing: Text('Weekdays'),
          ),
          direction: direction,
        ),
      );
      final row = tester.getRect(find.byType(PolariscopeListTile));
      final title = tester.getRect(find.text('Reminders'));
      final value = tester.getRect(find.text('Weekdays'));
      final icon = tester.getRect(find.byType(PolariscopeIcon));
      if (direction == TextDirection.ltr) {
        expect(icon.left, lessThan(title.left));
        expect(value.right, closeTo(row.right - 16, 0.5));
      } else {
        expect(icon.right, greaterThan(title.right));
        expect(value.left, closeTo(row.left + 16, 0.5));
      }
      expect(value.center.dy, closeTo(title.center.dy, 4));
    }
  });

  testWidgets('a pressed tile takes the press anywhere on its row', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(
      _app(
        PolariscopeListTile(
          title: const Text('Reminders'),
          trailing: const Text('Weekdays'),
          onTap: () => pressed++,
        ),
      ),
    );
    await tester.tap(find.text('Weekdays'));
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(pressed, 2);
  });

  testWidgets('a tile reached by Tab shows the focus tint over its row', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        PolariscopeCard(
          child: PolariscopeListTile(
            title: const Text('Brand refresh'),
            onTap: () {},
          ),
        ),
      ),
    );
    Iterable<BoxDecoration> tints() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(PolariscopeListTile),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => b.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.color != null);
    expect(tints(), isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tints(), hasLength(1));
    expect(tints().single.borderRadius, BorderRadius.circular(9));
    // Inside the row by a print's inset, clear of a group's rims.
    final row = tester.getRect(find.byType(PolariscopeListTile));
    final plate = tester.getRect(
      find
          .descendant(
            of: find.byType(PolariscopeListTile),
            matching: find.byWidgetPredicate(
              (w) => w is DecoratedBox && w.decoration is BoxDecoration,
            ),
          )
          .first,
    );
    expect(plate, row.deflate(3));
  });

  testWidgets('a chevron keeps to the row end at large text on a phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _app(
          PolariscopeListTile(
            leading: const PolariscopeIcon(PolariscopeIcons.bell),
            title: const Text('Plan'),
            subtitle: const Text('Renews on 1 January'),
            trailing: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
            onTap: () {},
          ),
        ),
      ),
    );
    final row = tester.getRect(find.byType(PolariscopeListTile));
    final title = tester.getRect(find.text('Plan'));
    final mark = tester.getRect(find.byType(PolariscopeIcon).last);
    expect(mark.right, closeTo(row.right - 16, 0.5));
    expect(mark.left, greaterThan(title.left));
    expect(mark.center.dy, closeTo(row.center.dy, 1));
  });

  testWidgets('a tile measures dry, by baseline and at an unbounded width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Row(
          key: Key('row'),
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('9'),
            Expanded(
              child: PolariscopeListTile(
                title: Text('Hours this week'),
                subtitle: Text('Studio'),
                trailing: Text('31h'),
              ),
            ),
          ],
        ),
      ),
    );
    final row = tester.renderObject<RenderBox>(find.byKey(const Key('row')));
    // A baseline row's dry layout asks each child for its dry baseline.
    expect(row.getDryLayout(const BoxConstraints(maxWidth: 360)), row.size);
    final tile = tester.renderObject<RenderBox>(
      find.byType(PolariscopeListTile),
    );
    expect(tile.getMaxIntrinsicHeight(double.infinity), greaterThan(0));
    expect(
      tile.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(tile.getMaxIntrinsicWidth(double.infinity)),
    );
  });
}
