// Every choice control in Lacquer announces as ui_core's RawSegmentedButton
// does: one choice reads as radios in a group (checked, one of a mutually
// exclusive group), many as toggle buttons (a button that is selected or
// not). The census: LacquerToggleGroup (RawSegmentedButton itself),
// LacquerSegmentedButton (one choice, its own group radios) and LacquerChip
// (a toggle of its own, one of many).
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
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
    testWidgets('LacquerToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await pumpLacquer(t, _raw(multi: multi, empty: empty));
      final want = [_said(t, 'day'), _said(t, 'week')];
      await pumpLacquer(
        t,
        LacquerToggleGroup<String>(
          toggles: [
            for (final o in _options) LacquerToggle(value: o, label: Text(o)),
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

  testWidgets("LacquerSegmentedButton reads as RawSegmentedButton's one "
      'choice', (t) async {
    final semantics = t.ensureSemantics();
    await pumpLacquer(t, _raw(multi: false, empty: false));
    final want = [_said(t, 'day'), _said(t, 'week')];
    expect(want.first, contains('exclusive=true'));
    await pumpLacquer(
      t,
      LacquerSegmentedButton<String>(
        segments: [
          for (final o in _options) LacquerSegment(value: o, label: Text(o)),
        ],
        value: 'day',
        onChanged: (_) {},
      ),
    );
    expect([_said(t, 'day'), _said(t, 'week')], want);
    semantics.dispose();
  });

  testWidgets("LacquerChip reads as one of RawSegmentedButton's many", (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await pumpLacquer(t, _raw(multi: true, empty: true));
    final on = _said(t, 'day');
    final off = _said(t, 'week');
    expect(on, contains('button=true'));
    for (final selected in [true, false]) {
      await pumpLacquer(
        t,
        LacquerChip(
          label: const Text('day'),
          selected: selected,
          onSelected: (_) {},
        ),
      );
      expect(_said(t, 'day'), selected ? on : off);
    }
    semantics.dispose();
  });

  testWidgets('a switch row takes a Widget title and subtitle, set in the '
      "row's faces and heard as its name", (t) async {
    final semantics = t.ensureSemantics();
    await pumpLacquer(
      t,
      LacquerSwitchListTile(
        title: const Text('Sync to the cloud'),
        subtitle: const Text('Every 15 minutes'),
        value: true,
        onChanged: (_) {},
      ),
    );
    final data = t
        .getSemantics(find.byType(LacquerSwitchListTile))
        .getSemanticsData();
    expect(data.label, 'Sync to the cloud\nEvery 15 minutes');
    expect(data.flagsCollection.isToggled, Tristate.isTrue);
    final theme = LacquerTheme.of(t.element(find.text('Sync to the cloud')));
    expect(
      DefaultTextStyle.of(t.element(find.text('Sync to the cloud')))
          .style
          .color,
      theme.colors.text,
    );
    expect(
      DefaultTextStyle.of(t.element(find.text('Every 15 minutes')))
          .style
          .fontSize,
      theme.textTheme.secondary.fontSize,
    );
    semantics.dispose();
  });

  testWidgets('a checkbox row takes a Widget title, heard as its name and '
      'checked', (t) async {
    final semantics = t.ensureSemantics();
    await pumpLacquer(
      t,
      LacquerCheckboxListTile(
        title: const Text('Count audiobooks as read'),
        value: true,
        onChanged: (_) {},
      ),
    );
    final data = t
        .getSemantics(find.byType(LacquerCheckboxListTile))
        .getSemanticsData();
    expect(data.label, 'Count audiobooks as read');
    expect(data.flagsCollection.isChecked, CheckedState.isTrue);
    semantics.dispose();
  });
}
