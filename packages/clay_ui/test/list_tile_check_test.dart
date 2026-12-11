// A checkbox row's tick: at its end by default; a row that shows its check
// at its start (a to-do list) turns the end tick off with showChevron: false,
// and a screen reader still hears one checkbox.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ClayApp(
      debugShowCheckedModeBanner: false,
      home: Align(alignment: Alignment.topCenter, child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a checkbox row draws its tick at its end by default', (
    tester,
  ) async {
    await _pump(
      tester,
      ClayListTile(
        title: const Text('Pack the tent'),
        checked: true,
        onTap: () {},
      ),
    );
    expect(find.byType(ClayCheckMark), findsOneWidget);
    final row = tester.getRect(find.byType(ClayListTile));
    expect(
      tester.getCenter(find.byType(ClayCheckMark)).dx,
      greaterThan(row.center.dx),
    );
  });

  testWidgets('showChevron: false leaves the check to the row\'s start', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      ClayListTile(
        title: const Text('Pack the tent'),
        checked: true,
        showChevron: false,
        leading: const ClayCheckMark(
          key: ValueKey('lead'),
          value: true,
          states: <WidgetState>{},
        ),
        onTap: () {},
      ),
    );
    expect(find.byType(ClayCheckMark), findsOneWidget);
    expect(find.byKey(const ValueKey('lead')), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ClayListTile)),
      isSemantics(
        label: 'Pack the tent',
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    semantics.dispose();
  });
}
