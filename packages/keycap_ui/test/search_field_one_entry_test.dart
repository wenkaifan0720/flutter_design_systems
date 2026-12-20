// A search field is one text node, named and saying it takes typing. The
// node round the field and its clear key said it was a text field too: a
// second one, which on the web is a disabled input over the field.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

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
  testWidgets('a search field is one text node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: keycapPages,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: (context, app) =>
            KeycapHost(brightness: Brightness.light, child: app!),
        home: const Padding(
          padding: EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topCenter,
            child: KeycapSearchField(
              semanticLabel: 'Search tasks',
              hintText: 'Title or ID',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final entries = _entries(tester);
    expect(entries, hasLength(1));
    expect(entries.single.label, 'Search tasks');
    expect(entries.single.flagsCollection.isEnabled, Tristate.isTrue);
    semantics.dispose();
  });
}
