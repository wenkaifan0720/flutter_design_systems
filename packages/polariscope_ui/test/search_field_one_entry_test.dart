// A search field is one text node: named, with its hint, and saying it
// takes typing. A node round it saying it was a text field too was a second
// one, which on the web is a disabled input over the field.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

List<SemanticsData> _entries(WidgetTester tester) {
  final out = <SemanticsData>[];
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isTextField) out.add(data);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  var root = tester.getSemantics(find.byType(EditableText).first);
  while (root.parent != null) {
    root = root.parent!;
  }
  walk(root);
  return out;
}

void main() {
  for (final (name, field, said) in [
    (
      'named',
      const PolariscopeSearchField(
        semanticLabel: 'Search tasks',
        hintText: 'Title or ID',
      ),
      'Search tasks',
    ),
    (
      'unnamed',
      const PolariscopeSearchField(hintText: 'Title or ID'),
      'Search',
    ),
  ]) {
    testWidgets('a search field is one text node, $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(SizedBox(width: 360, child: field)));
      await tester.pumpAndSettle();
      final entries = _entries(tester);
      expect(entries, hasLength(1));
      final entry = entries.single;
      expect(entry.label, contains(said));
      expect(entry.label, contains('Title or ID'));
      expect(entry.flagsCollection.isEnabled, Tristate.isTrue);
      semantics.dispose();
    });
  }
}
