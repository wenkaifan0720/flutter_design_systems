// Every choice control in Sketch announces as ui_core's RawSegmentedButton
// does: one choice reads as radios in a group (checked, one of a mutually
// exclusive group), many as toggle buttons (a button that is selected or
// not). The census: SketchSegmentedButton (RawSegmentedButton itself, in its
// three modes) and SketchChip (a toggle of its own, one of many).
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';

// What a screen reader is told of a choice.
String _said(WidgetTester t, String label) {
  final data = t.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
  final f = data.flagsCollection;
  return [
    'button=${f.isButton}',
    'selected=${f.isSelected}',
    'checked=${f.isChecked}',
    'exclusive=${f.isInMutuallyExclusiveGroup}',
    'toggled=${f.isToggled}',
  ].join(' ');
}

const _options = ['day', 'week'];

Widget _raw({required bool multi, required bool empty}) =>
    RawSegmentedButton<String>(
      options: _options,
      selected: const {'day'},
      onSelectionChanged: (_) {},
      multiSelectionEnabled: multi,
      emptySelectionAllowed: empty,
      labelOf: (v) => v,
      itemBuilder: (context, value, states) => Text(value),
    );

void main() {
  for (final (name, multi, empty) in [
    ('one choice', false, false),
    ('one choice or none', false, true),
    ('many', true, true),
  ]) {
    testWidgets('SketchSegmentedButton, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await pumpSketch(t, _raw(multi: multi, empty: empty));
      final want = [_said(t, 'day'), _said(t, 'week')];
      await pumpSketch(
        t,
        SketchSegmentedButton<String>(
          segments: [
            for (final o in _options) SketchSegment(value: o, label: o),
          ],
          selected: const {'day'},
          onSelectionChanged: (_) {},
          multiSelectionEnabled: multi,
          emptySelectionAllowed: empty,
        ),
      );
      expect([_said(t, 'day'), _said(t, 'week')], want);
      semantics.dispose();
    });
  }

  testWidgets("SketchChip reads as one of RawSegmentedButton's many", (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await pumpSketch(t, _raw(multi: true, empty: true));
    final on = _said(t, 'day');
    final off = _said(t, 'week');
    expect(on, contains('button=true'));
    for (final selected in [true, false]) {
      await pumpSketch(
        t,
        SketchChip(
          label: const Text('day'),
          selected: selected,
          onSelected: (_) {},
        ),
      );
      expect(_said(t, 'day'), selected ? on : off);
    }
    semantics.dispose();
  });
}
