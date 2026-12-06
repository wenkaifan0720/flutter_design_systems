// A control in a labelled form field is named once, as a select or a date
// picker with its own label is: the drawn words are silent.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    MaterialApp(
      builder: (context, app) => CyberdeckHost(child: app!),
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
  testWidgets('a slider in a labelled field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckFormField(
        labelText: 'Depth',
        child: CyberdeckSlider(value: .5, onChanged: (_) {}),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Depth'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a slider named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckFormField(
        labelText: 'Depth',
        child: CyberdeckSlider(
          value: .5,
          onChanged: (_) {},
          semanticLabel: 'Depth',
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
      CyberdeckFormField(
        labelText: 'Alerts',
        child: CyberdeckSwitch(
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Alerts',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Alerts'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a rating named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckFormField(
        labelText: 'Score',
        child: CyberdeckRating(
          value: 3,
          onChanged: (_) {},
          semanticLabel: 'Score',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Score'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a segmented button named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckFormField(
        labelText: 'Layout',
        child: CyberdeckSegmentedButton<String>(
          segments: const [
            CyberdeckSegment(value: 'grid', label: Text('Grid')),
            CyberdeckSegment(value: 'list', label: Text('List')),
          ],
          value: 'grid',
          onChanged: (_) {},
          semanticLabel: 'Layout',
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Layout'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a select in a labelled field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckFormField(
        labelText: 'Format',
        child: CyberdeckSelect<String>(
          items: const [
            CyberdeckSelectItem(value: 'print', label: Text('Print')),
            CyberdeckSelectItem(value: 'ebook', label: Text('Ebook')),
          ],
          value: 'print',
          onChanged: (_) {},
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled select is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckSelect<String>(
        items: const [
          CyberdeckSelectItem(value: 'print', label: Text('Print')),
          CyberdeckSelectItem(value: 'ebook', label: Text('Ebook')),
        ],
        value: 'print',
        onChanged: (_) {},
        labelText: 'Format',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled date picker is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckDatePicker(
        value: DateTime(2026, 11, 28),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        labelText: 'Due date',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Due date'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled date range picker is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckDateRangePicker(
        value: RawDateRange(DateTime(2026, 11, 2), DateTime(2026, 11, 9)),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        labelText: 'Trip',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Trip'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled time picker is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckTimePicker(
        value: const RawTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
        labelText: 'Reminder',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Reminder'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled number field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckNumberField(value: 12, onChanged: (_) {}, labelText: 'Copies'),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Copies'), 1, reason: '$heard');
    handle.dispose();
  });

  // The tag input's own field takes no name from the label: the drawn label
  // is the one it is heard by, and stays heard.
  testWidgets('a labelled tag input is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      CyberdeckTagInput<String>(
        values: const ['sci-fi'],
        onChanged: (_) {},
        options: const ['sci-fi', 'essays'],
        labelText: 'Tags',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Tags'), 1, reason: '$heard');
    handle.dispose();
  });
}
