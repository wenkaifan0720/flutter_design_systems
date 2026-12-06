// Every choice control in Cyberdeck announces as ui_core's
// RawSegmentedButton does: one choice reads as radios in a group (checked,
// one of a mutually exclusive group), many as toggle buttons (a button that
// is selected or not). The census: CyberdeckToggleGroup (RawSegmentedButton
// itself), CyberdeckSegmentedButton (one choice, its own group radios) and
// CyberdeckChip (a toggle of its own, one of many). The switch and checkbox
// rows read as one switch or checkbox named by the row's words, as Material's
// SwitchListTile and CheckboxListTile.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CyberdeckHost(child: Center(child: child)),
);

// What a screen reader is told of a choice.
String _said(WidgetTester t, Pattern label) {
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
    testWidgets('CyberdeckToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(_host(_raw(multi: multi, empty: empty)));
      final want = [_said(t, 'day'), _said(t, 'week')];
      await t.pumpWidget(
        _host(
          CyberdeckToggleGroup<String>(
            options: _options,
            selected: const {'day'},
            onSelectionChanged: (_) {},
            multiSelectionEnabled: multi,
            emptySelectionAllowed: empty,
            labelOf: (v) => v,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect([_said(t, 'day'), _said(t, 'week')], want);
      semantics.dispose();
    });
  }

  testWidgets('CyberdeckSegmentedButton reads as RawSegmentedButton\'s one '
      'choice', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(_host(_raw(multi: false, empty: false)));
    final want = [_said(t, 'day'), _said(t, 'week')];
    expect(want.first, contains('checked=CheckedState.isTrue'));
    expect(want.first, contains('exclusive=true'));
    await t.pumpWidget(
      _host(
        CyberdeckSegmentedButton<String>(
          segments: const [
            CyberdeckSegment(value: 'day', label: Text('day')),
            CyberdeckSegment(value: 'week', label: Text('week')),
          ],
          value: 'day',
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect([_said(t, 'day'), _said(t, 'week')], want);
    semantics.dispose();
  });

  testWidgets('CyberdeckChip reads as one of RawSegmentedButton\'s many', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(_host(_raw(multi: true, empty: true)));
    final on = _said(t, 'day');
    final off = _said(t, 'week');
    expect(on, contains('button=true'));
    for (final selected in [true, false]) {
      await t.pumpWidget(
        _host(
          CyberdeckChip(
            label: const Text('day'),
            selected: selected,
            onSelected: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(_said(t, 'day'), selected ? on : off);
    }
    semantics.dispose();
  });

  testWidgets('a switch row is one switch named by its title and subtitle', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        SizedBox(
          width: 360,
          child: CyberdeckSwitchListTile(
            title: const Text('Sync to the cloud'),
            subtitle: const Text('Every 15 minutes'),
            value: true,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final node = t.getSemantics(find.bySemanticsLabel(RegExp('Sync to the')));
    final data = node.getSemanticsData();
    expect(data.label, 'Sync to the cloud\nEvery 15 minutes');
    final f = data.flagsCollection;
    expect(f.isToggled, Tristate.isTrue);
    expect(find.bySemanticsLabel(RegExp('Every 15')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a checkbox row is one checkbox named by its title', (t) async {
    final semantics = t.ensureSemantics();
    for (final value in [true, false]) {
      await t.pumpWidget(
        _host(
          SizedBox(
            width: 360,
            child: CyberdeckCheckboxListTile(
              title: const Text('Lent out'),
              value: value,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final node = t.getSemantics(find.bySemanticsLabel('Lent out'));
      expect(
        node.getSemanticsData().flagsCollection.isChecked,
        value ? CheckedState.isTrue : CheckedState.isFalse,
      );
    }
    semantics.dispose();
  });
}
