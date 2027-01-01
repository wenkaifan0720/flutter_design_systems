// A context menu of choices: the one in force is checked in Fluent's check
// column, which every row then keeps; a menu without choices has none.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/menu/menu.dart'
    show Fluent2MenuRowSurface;

Future<List<Fluent2MenuRowSurface>> _open(
  WidgetTester tester,
  List<RawMenuEntry> entries,
) async {
  await tester.pumpWidget(
    Fluent2App(
      key: UniqueKey(),
      home: Align(
        alignment: Alignment.topLeft,
        child: Fluent2ContextMenu(
          entries: entries,
          child: const SizedBox(width: 60, height: 40),
        ),
      ),
    ),
  );
  await tester.tapAt(const Offset(30, 20), buttons: kSecondaryButton);
  await tester.pumpAndSettle();
  return tester
      .widgetList<Fluent2MenuRowSurface>(find.byType(Fluent2MenuRowSurface))
      .toList();
}

void main() {
  testWidgets('the chosen row', (tester) async {
    final rows = await _open(tester, [
      for (final name in ['System', 'Light', 'Dark'])
        RawMenuEntry(label: name, checked: name == 'Light', onPressed: () {}),
      RawMenuEntry(label: 'Rename', onPressed: () {}),
    ]);
    expect([for (final row in rows) row.checks], everyElement(isTrue));
    expect([for (final row in rows) row.checked], [false, true, false, false]);
    final edges = {
      for (final name in ['System', 'Light', 'Dark', 'Rename'])
        tester.getTopLeft(find.text(name)).dx,
    };
    expect(edges, hasLength(1));
  });

  testWidgets('a submenu has its own columns', (tester) async {
    await _open(tester, [
      RawMenuEntry(
        label: 'Rename',
        leading: const Fluent2Icon(Fluent2Icons.edit),
        onPressed: () {},
      ),
      RawMenuEntry(
        label: 'Move to',
        children: [RawMenuEntry(label: 'Inbox', onPressed: () {})],
      ),
    ]);
    await tester.tap(find.text('Move to'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    Fluent2MenuRowSurface row(String label) => tester.widget(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(Fluent2MenuRowSurface),
      ),
    );
    expect(row('Move to').icons, isTrue);
    expect(row('Inbox').icons, isFalse);
  });

  testWidgets('a menu without choices', (tester) async {
    final rows = await _open(tester, [
      RawMenuEntry(label: 'Copy', onPressed: () {}),
      RawMenuEntry(label: 'Rename', onPressed: () {}),
    ]);
    expect([for (final row in rows) row.checks], everyElement(isFalse));
  });
}
