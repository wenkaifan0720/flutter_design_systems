// A select or a date picker in a labelled field, named in the label's words,
// is heard saying them once: the field adds no name of its own.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/plain_page.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: keycapPages,
      builder: (context, app) => KeycapHost(child: app!),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 360,
            child: Semantics(key: _at, container: true, child: child),
          ),
        ),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 600));
}

// The names a screen reader hears under [_at]: a merged node's whole label,
// else each node's own.
List<String> _heard(WidgetTester t) {
  final heard = <String>[];
  void walk(SemanticsNode node) {
    if (node.mergeAllDescendantsIntoThisNode) {
      final label = node.getSemanticsData().label;
      if (label.isNotEmpty) heard.add(label);
      return;
    }
    if (node.label.isNotEmpty) heard.add(node.label);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(t.getSemantics(find.byKey(_at)));
  return heard;
}

int _times(List<String> heard, String words) => heard.fold(
  0,
  (n, name) =>
      n +
      RegExp(
        RegExp.escape(words),
        caseSensitive: false,
      ).allMatches(name).length,
);

void main() {
  testWidgets('a select named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      KeycapField(
        labelText: 'Format',
        child: KeycapSelect<String>(
          items: const [
            KeycapSelectItem(value: 'print', label: Text('Print')),
            KeycapSelectItem(value: 'ebook', label: Text('Ebook')),
          ],
          value: 'print',
          onChanged: (_) {},
          semanticLabel: 'Format',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a date picker named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      KeycapField(
        labelText: 'Due date',
        child: KeycapDatePicker(
          value: DateTime(2026, 11, 28),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          semanticLabel: 'Due date',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Due date'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a required select named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      KeycapField(
        labelText: 'Format',
        required: true,
        child: KeycapSelect<String>(
          items: const [
            KeycapSelectItem(value: 'print', label: Text('Print')),
            KeycapSelectItem(value: 'ebook', label: Text('Ebook')),
          ],
          value: 'print',
          onChanged: (_) {},
          semanticLabel: 'Format',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });
}
