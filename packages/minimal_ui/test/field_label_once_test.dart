// A control in a labelled form field that names itself in the label's words
// is heard saying them once: the field adds no name of its own.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    MaterialApp(
      builder: (context, app) => MinimalHost(child: app!),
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
      MinimalFormField(
        labelText: 'Depth',
        child: MinimalSlider(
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
      MinimalFormField(
        labelText: 'Alerts',
        child: MinimalSwitch(
          label: const Text('Alerts'),
          value: true,
          onChanged: (_) {},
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
      MinimalFormField(
        labelText: 'Score',
        child: MinimalRating(
          semanticLabel: 'Score',
          value: 3,
          onChanged: (_) {},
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
      MinimalFormField(
        labelText: 'Layout',
        child: MinimalSegmentedButton<String>(
          segments: [
            const MinimalButtonSegment('grid', Text('Grid')),
            const MinimalButtonSegment('list', Text('List')),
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

  testWidgets('a required slider named as its field is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      MinimalFormField(
        labelText: 'Depth',
        required: true,
        child: MinimalSlider(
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

  testWidgets(
    'a labelled date picker is heard saying its label on its pills only',
    (t) async {
      final handle = t.ensureSemantics();
      await _pump(
        t,
        MinimalDatePicker(
          labelText: 'Due date',
          value: DateTime(2026, 11, 28),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      );
      final heard = _heard(t);
      expect(
        heard.where((name) => name.trim() == 'Due date'),
        isEmpty,
        reason: '$heard',
      );
      handle.dispose();
    },
  );
}
