// What a screen reader finds in a field: one node for a field of one control; a
// node of its own for each control of a field that holds several.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget field) async {
    await tester.pumpWidget(host(SizedBox(width: 360, child: field)));
    await tester.pumpAndSettle();
  }

  // The node a reader stops on for [name], which says nothing else's name.
  SemanticsNode node(WidgetTester tester, String name) {
    final found = tester.getSemantics(find.bySemanticsLabel(name));
    expect(found.getSemanticsData().label, name);
    return found;
  }

  testWidgets('each part of a typed time or date is heard', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      StreamlineTimeField(
        label: 'Reminder',
        value: const StreamlineTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    );
    for (final (name, value) in [
      ('Hour', '9'),
      ('Minute', '30'),
      ('AM/PM', 'AM'),
    ]) {
      expect(
        node(tester, name),
        isSemantics(
          value: value,
          isFocusable: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
    }
    await show(
      tester,
      StreamlineDateField(
        label: 'Due',
        value: DateTime(2026, 11, 12),
        onChanged: (_) {},
      ),
    );
    for (final (name, value) in [
      ('Month', 'November'),
      ('Day', '12'),
      ('Year', '2026'),
    ]) {
      expect(node(tester, name), isSemantics(value: value, isFocusable: true));
    }
    semantics.dispose();
  });

  testWidgets('a field and the key in it are heard apart', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      StreamlineTextField(
        label: 'Code',
        trailing: StreamlineFieldButton(
          icon: const StreamlineIcon(StreamlineIcons.copy),
          semanticLabel: 'Copy',
          onPressed: () {},
        ),
      ),
    );
    expect(node(tester, 'Code'), isSemantics(isTextField: true));
    expect(
      node(tester, 'Copy'),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('a search field keeps its node as its clear key comes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const StreamlineSearchField());
    final empty = node(tester, 'Search');
    expect(empty, isSemantics(isTextField: true));
    final id = empty.id;
    await tester.enterText(find.byType(EditableText), 'Porto');
    await tester.pumpAndSettle();
    expect(
      node(tester, 'Search'),
      isSemantics(isTextField: true, value: 'Porto'),
    );
    expect(node(tester, 'Search').id, id);
    expect(node(tester, 'Clear'), isSemantics(isButton: true));
    semantics.dispose();
  });

  testWidgets('each tag is heard beside the field', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      StreamlineTagInput<String>(
        label: 'Places',
        values: const ['Sea', 'Sand'],
        onChanged: (_) {},
      ),
    );
    for (final name in ['Sea', 'Sand']) {
      expect(node(tester, name), isSemantics(isFocusable: true));
    }
    expect(node(tester, 'Places'), isSemantics(isTextField: true));
    semantics.dispose();
  });
}
