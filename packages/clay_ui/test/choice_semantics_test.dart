// Every choice control in Clay announces as ui_core's
// RawSegmentedButton does: one choice reads as radios in a group (checked,
// one of a mutually exclusive group), many as toggle buttons (a button that
// is selected or not). The census: ClaySegmentedButton (one choice),
// ClayToggleGroup's one choice, its one-or-none and its many, and ClayChip
// (a filter of its own, as one of many).
import 'package:clay_ui/clay_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) => ClayHost(child: app!),
  home: Center(child: child),
);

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

const _options = ['Day', 'Week'];

Future<Map<String, String>> _raw(
  WidgetTester t, {
  required bool multi,
  required bool empty,
  List<String> options = _options,
  Set<String> selected = const {'Day'},
}) async {
  await t.pumpWidget(
    _host(
      RawSegmentedButton<String>(
        options: options,
        selected: selected,
        onSelectionChanged: (_) {},
        multiSelectionEnabled: multi,
        emptySelectionAllowed: empty,
        labelOf: (v) => v,
        itemBuilder: (context, value, states) => Text(value),
      ),
    ),
  );
  return {for (final v in options) v: _said(t, v)};
}

void main() {
  testWidgets('ClaySegmentedButton reads as RawSegmentedButton', (t) async {
    final semantics = t.ensureSemantics();
    final want = await _raw(t, multi: false, empty: false);
    await t.pumpWidget(
      _host(
        ClaySegmentedButton<String>(
          segments: [
            for (final v in _options) ClaySegment(value: v, label: Text(v)),
          ],
          selected: 'Day',
          onChanged: (_) {},
        ),
      ),
    );
    for (final v in _options) {
      expect(_said(t, v), want[v], reason: v);
    }
    semantics.dispose();
  });

  for (final (name, multi, empty) in [
    ('one choice', false, false),
    ('one choice or none', false, true),
    ('many', true, true),
  ]) {
    testWidgets('ClayToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final want = await _raw(t, multi: multi, empty: empty);
      await t.pumpWidget(
        _host(
          ClayToggleGroup<String>(
            toggles: [
              for (final v in _options) ClayToggle(value: v, label: Text(v)),
            ],
            selected: const {'Day'},
            onSelectionChanged: (_) {},
            multiSelectionEnabled: multi,
            emptySelectionAllowed: empty,
          ),
        ),
      );
      for (final v in _options) {
        expect(_said(t, v), want[v], reason: v);
      }
      semantics.dispose();
    });
  }

  testWidgets('ClayToggleGroup with many choices turns one on beside another', (
    t,
  ) async {
    Set<String>? told;
    await t.pumpWidget(
      _host(
        ClayToggleGroup<String>(
          toggles: [
            for (final v in _options) ClayToggle(value: v, label: Text(v)),
          ],
          selected: const {'Day'},
          onSelectionChanged: (next) => told = next,
        ),
      ),
    );
    await t.tap(find.text('Week'));
    expect(told, {'Day', 'Week'});
    await t.tap(find.text('Day'));
    expect(told, <String>{});
  });

  for (final on in [true, false]) {
    testWidgets('ClayChip(selected: $on) reads as one of many in a '
        'RawSegmentedButton', (t) async {
      final semantics = t.ensureSemantics();
      final want = await _raw(
        t,
        multi: true,
        empty: true,
        options: const ['In stock'],
        selected: on ? const {'In stock'} : const {},
      );
      await t.pumpWidget(
        _host(
          ClayChip(
            label: const Text('In stock'),
            selected: on,
            onSelected: (_) {},
          ),
        ),
      );
      expect(_said(t, 'In stock'), want['In stock']);
      semantics.dispose();
    });
  }
}
