// Round 2 of the state audit (A3): what a finger, the night and a tap left
// faint or stuck in Civic, each as a person meets it.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    stage(
      CivicApp(
        brightness: brightness,
        home: Align(
          alignment: Alignment.topCenter,
          child: Builder(
            // On the page's own colour (white by day), as the docs show it.
            builder: (context) => ColoredBox(
              color: context.civicTheme.background,
              child: Padding(padding: const EdgeInsets.all(40), child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A finger held on [of] for [held]: what it paints then, against before.
Future<PaintChange> _held(
  WidgetTester tester,
  Finder of,
  Finder on, {
  Duration held = const Duration(milliseconds: 300),
}) async {
  final rest = await paintOf(tester, of);
  final finger = await tester.startGesture(
    tester.getCenter(on),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(held);
  final down = await paintOf(tester, of);
  await finger.up();
  await tester.pumpAndSettle();
  return down.since(rest);
}

class _Stock extends StatefulWidget {
  const _Stock();
  @override
  State<_Stock> createState() => _StockState();
}

class _StockState extends State<_Stock> {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    columns: [
      RawDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      RawDataColumn(id: 'units', label: 'Units', sortKey: (item) => item.$2),
    ],
  );
  @override
  void dispose() {
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 520,
    height: 400,
    child: SingleChildScrollView(
      child: CivicTable<(String, int)>(
        controller: stock,
        selectable: true,
        cellBuilder: (context, item, column) =>
            Text(column.id == 'item' ? item.$1 : '${item.$2}'),
      ),
    ),
  );
}

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets('a finger held on a table row greys it, as a mouse press '
        'does ($by)', (tester) async {
      await _show(tester, const _Stock(), brightness: brightness);
      final change = await _held(
        tester,
        find.byType(CivicTable<(String, int)>),
        find.text('Paper'),
      );
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets('a tap on a file upload leaves its button at rest ($by)', (
      tester,
    ) async {
      await _show(
        tester,
        SizedBox(
          width: 400,
          child: CivicFileUpload(
            labelText: 'Attachment',
            onChoose: () {},
            chooseLabel: 'Choose',
            emptyLabel: 'No file',
          ),
        ),
        brightness: brightness,
      );
      final button = find.byType(CivicButton);
      final rest = await paintOf(tester, button);
      for (final on in [find.text('Choose'), find.text('No file')]) {
        final finger = await tester.startGesture(
          tester.getCenter(on),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 800));
        await finger.up();
        // The web sends a touch's last place as a hover once it lifts.
        await finger.moveTo(tester.getCenter(on));
        await tester.pumpAndSettle();
        final after = (await paintOf(tester, button)).since(rest);
        expect(after.missing, isTrue, reason: 'after a tap on $on: $after');
      }
    });
  }

  /// How far [act] moves [of]'s paint by day and by night.
  Future<(double, double)> dayAndNight(
    WidgetTester tester,
    Widget child,
    Finder of,
    Future<void> Function() act,
  ) async {
    final means = <Brightness, double>{};
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await _show(tester, child, brightness: brightness);
      final rest = await paintOf(tester, of);
      await act();
      means[brightness] = (await paintOf(tester, of)).since(rest).mean;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    return (means[Brightness.light]!, means[Brightness.dark]!);
  }

  testWidgets("a list row's press holds by night as by day", (tester) async {
    TestGesture? finger;
    final (day, night) = await dayAndNight(
      tester,
      SizedBox(
        width: 400,
        child: CivicListRow(title: const Text('Settings'), onTap: () {}),
      ),
      find.byType(CivicListRow),
      () async {
        await finger?.up();
        finger = await tester.startGesture(
          tester.getCenter(find.text('Settings')),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
    await finger?.up();
    expect(day, greaterThan(4));
    expect(night, greaterThanOrEqualTo(0.75 * day), reason: '$day / $night');
  });

  testWidgets("a select's option row lifts under the pointer by night as by "
      'day', (tester) async {
    final pointer = await mouse(tester);
    // The popup's rows only stand while it is open: measure there.
    final means = <double>[];
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await _show(
        tester,
        SizedBox(
          width: 300,
          child: CivicSelect<int>(
            value: 1,
            onChanged: (_) {},
            items: const [
              CivicSelectItem(value: 1, label: 'One'),
              CivicSelectItem(value: 2, label: 'Two'),
              CivicSelectItem(value: 3, label: 'Three'),
            ],
          ),
        ),
        brightness: brightness,
      );
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      final row = find.text('Three').last;
      await pointer.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      final rest = await paintOf(tester, row, around: 12);
      await pointer.moveTo(tester.getCenter(row));
      await tester.pumpAndSettle();
      means.add((await paintOf(tester, row, around: 12)).since(rest).mean);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    expect(means[0], greaterThan(4));
    expect(
      means[1],
      greaterThanOrEqualTo(0.75 * means[0]),
      reason: '${means[0]} / ${means[1]}',
    );
  });
}
