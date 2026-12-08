// A control that names itself in its field's words, and a compact date
// picker, are heard saying their label once.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      builder: (context, app) => LedgerHost(currency: 'USD', child: app!),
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
  testWidgets('a slider named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      LedgerField(
        labelText: 'Depth',
        child: LedgerSlider(
          label: const Text('Depth'),
          showLabel: false,
          value: .5,
          onChanged: (_) {},
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Depth'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a switch named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      LedgerField(
        labelText: 'Alerts',
        child: LedgerSwitch(
          semanticLabel: 'Alerts',
          value: true,
          onChanged: (_) {},
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Alerts'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a compact date picker is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      LedgerDatePicker(
        labelText: 'Due date',
        value: DateTime(2026, 11, 28),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Due date'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a compact date picker with none chosen is heard once', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      LedgerDatePicker(
        labelText: 'Due date',
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Due date'), 1, reason: '$heard');
    handle.dispose();
  });
}
