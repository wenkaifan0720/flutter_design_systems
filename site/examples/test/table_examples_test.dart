// Liquid Glass's table shows its first column alone on a phone. Its examples
// put what the other columns say under the name there, and sort by a menu.
import 'package:design_system_examples/components/data-table/liquid_glass/arrange_columns.dart';
import 'package:design_system_examples/components/data-table/liquid_glass/open_order.dart';
import 'package:design_system_examples/components/data-table/liquid_glass/sort_stock.dart';
import 'package:design_system_examples/components/table/liquid_glass/compare_costs.dart';
import 'package:design_system_examples/liquid_glass/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget example, double width) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrapLook(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        Center(child: example),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  final phone = TargetPlatformVariant.only(TargetPlatform.iOS),
      mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  double top(WidgetTester tester, String words) =>
      tester.getTopLeft(find.text(words)).dy;

  testWidgets('on a phone the costs stand under the names', (tester) async {
    await show(tester, const CompareCosts(), 358);
    expect(top(tester, '£4'), greaterThan(top(tester, 'Paper')));
    expect(find.text('Cost'), findsNothing);
  }, variant: phone);

  testWidgets('on a phone the stock shows its units and a menu sorts it', (
    tester,
  ) async {
    await show(tester, const SortStock(), 358);
    for (final (item, units) in [('Ink', 12), ('Paper', 4), ('Pens', 8)]) {
      expect(top(tester, '$units units'), greaterThan(top(tester, item)));
    }
    expect(top(tester, 'Ink'), lessThan(top(tester, 'Paper')));
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Units').last);
    await tester.pumpAndSettle();
    expect(top(tester, 'Paper'), lessThan(top(tester, 'Pens')));
    expect(top(tester, 'Pens'), lessThan(top(tester, 'Ink')));
  }, variant: phone);

  testWidgets('on a phone an order shows its total and opens', (tester) async {
    await show(tester, const OpenOrder(), 358);
    for (final (order, total) in [('A-104', 48), ('A-105', 12)]) {
      expect(top(tester, '\$$total'), greaterThan(top(tester, order)));
    }
    await tester.tap(find.text('A-104'));
    await tester.pumpAndSettle();
    expect(
      find.text('Two field guides and a tote bag').hitTestable(),
      findsOneWidget,
    );
  }, variant: phone);

  testWidgets('on a Mac the figures have a column, and its title sorts', (
    tester,
  ) async {
    await show(tester, const OpenOrder(), 1000);
    expect(top(tester, '\$48'), top(tester, 'A-104'));
    await show(tester, const SortStock(), 1000);
    expect(find.text('Sort by'), findsNothing);
    expect(top(tester, '12'), top(tester, 'Ink'));
    await tester.tap(find.text('Units'));
    await tester.pumpAndSettle();
    expect(top(tester, 'Paper'), lessThan(top(tester, 'Ink')));
  }, variant: mac);

  testWidgets('on a Mac the columns move, and Reset brings them back', (
    tester,
  ) async {
    double left(String words) => tester.getTopLeft(find.text(words)).dx;
    for (final width in [1000.0, 358.0]) {
      await show(tester, const ArrangeColumns(), width);
      final size = left('Size'), kind = left('Kind');
      expect(kind, greaterThan(size));
      await tester.drag(
        find.text('Size'),
        const Offset(120, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(left('Kind'), lessThan(left('Size')));
      expect(left('Sheet'), left('Kind'));
      await tester.tap(find.text('Reset columns'));
      await tester.pumpAndSettle();
      expect((left('Size'), left('Kind')), (size, kind));
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: mac);

  testWidgets('on a Mac a right click hides a column and shows another', (
    tester,
  ) async {
    await show(tester, const ArrangeColumns(), 1000);
    expect(find.text('Folder'), findsNothing);
    Future<void> choose(String row) async {
      await tester.tap(
        find.text('Size'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(row).last, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
    }

    await choose('Folder');
    expect(top(tester, 'Home'), top(tester, 'Floor plan'));
    await choose('Hide “Size”');
    expect(find.text('Size'), findsNothing);
    expect(find.text('48 KB'), findsNothing);
    await tester.tap(find.text('Reset columns'));
    await tester.pumpAndSettle();
    expect(find.text('Size'), findsOneWidget);
    expect(find.text('Folder'), findsNothing);
  }, variant: mac);

  testWidgets('on a phone a file shows its date and size under its name', (
    tester,
  ) async {
    await show(tester, const ArrangeColumns(), 358);
    expect(top(tester, '12 May, 48 KB'), greaterThan(top(tester, 'Budget')));
    expect(find.text('Reset columns'), findsNothing);
  }, variant: phone);
}
