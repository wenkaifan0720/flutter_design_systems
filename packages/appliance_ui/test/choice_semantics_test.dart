// Every choice control in Appliance announces as ui_core's
// RawSegmentedButton does: one choice reads as radios in a group (checked,
// one of a mutually exclusive group), many as toggle buttons (a button that
// is selected or not). The census: ApplianceSegmentedButton (one choice),
// ApplianceToggleGroup's one choice, its one-or-none and its many,
// ApplianceChip (a latching key of its own, as one of many), and the time
// picker's morning and afternoon keys (one choice of two, by day and by
// night, in either reading direction).
import 'package:appliance_ui/appliance_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) => ApplianceHost(child: app!),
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
  testWidgets('ApplianceSegmentedButton reads as RawSegmentedButton', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final want = await _raw(t, multi: false, empty: false);
    await t.pumpWidget(
      _host(
        ApplianceSegmentedButton<String>(
          segments: [
            for (final v in _options)
              ApplianceSegment(value: v, label: Text(v)),
          ],
          value: 'Day',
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
    testWidgets('ApplianceToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final want = await _raw(t, multi: multi, empty: empty);
      await t.pumpWidget(
        _host(
          ApplianceToggleGroup<String>(
            options: [
              for (final v in _options)
                ApplianceToggleOption(value: v, label: Text(v)),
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

  for (final on in [true, false]) {
    testWidgets('ApplianceChip(selected: $on) reads as one of many in a '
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
          ApplianceChip(
            const Text('In stock'),
            selected: on,
            onSelected: (_) {},
          ),
        ),
      );
      expect(_said(t, 'In stock'), want['In stock']);
      semantics.dispose();
    });
  }

  for (final (hour, chosen, other) in const [
    (9, 'AM', 'PM'),
    (18, 'PM', 'AM'),
  ]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'ApplianceTimePicker at $hour:30 (${direction.name}): $chosen '
        'reads chosen and $other not, as one choice in a RawSegmentedButton',
        (t) async {
          final semantics = t.ensureSemantics();
          final want = await _raw(
            t,
            multi: false,
            empty: false,
            options: [chosen, other],
            selected: {chosen},
          );
          await t.pumpWidget(
            _host(
              Directionality(
                textDirection: direction,
                child: ApplianceTimePicker(
                  value: RawTimeOfDay(hour: hour, minute: 30),
                  twentyFourHour: false,
                  onChanged: (_) {},
                ),
              ),
            ),
          );
          expect(_said(t, chosen), want[chosen], reason: chosen);
          expect(_said(t, other), want[other], reason: other);
          expect(_said(t, chosen), contains('checked=CheckedState.isTrue'));
          expect(_said(t, other), contains('checked=CheckedState.isFalse'));
          semantics.dispose();
        },
      );
    }
  }
}
