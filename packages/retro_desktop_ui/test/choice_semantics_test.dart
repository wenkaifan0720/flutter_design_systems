// Every choice control in Retro Desktop announces as ui_core's RawSegmentedButton does: one choice reads as radios in
// a group (checked, one of a mutually exclusive group), many as toggle buttons (a button that is selected or not). The
// census: RetroDesktopSegmentedButton and RetroDesktopChoices (one choice), RetroDesktopToggleGroup's one choice, its
// one-or-none and its many, and RetroDesktopChip (a filter, one of many). RetroDesktopRadioGroup is RawRadio's.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => RetroDesktopApp(
  home: Center(child: SizedBox(width: 360, child: child)),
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
}) async {
  await t.pumpWidget(
    _host(
      RawSegmentedButton<String>(
        options: _options,
        selected: const {'Day'},
        onSelectionChanged: (_) {},
        multiSelectionEnabled: multi,
        emptySelectionAllowed: empty,
        labelOf: (v) => v,
        itemBuilder: (context, value, states) => Text(value),
      ),
    ),
  );
  return {for (final v in _options) v: _said(t, v)};
}

void main() {
  testWidgets('RetroDesktopSegmentedButton reads as RawSegmentedButton', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final want = await _raw(t, multi: false, empty: false);
    await t.pumpWidget(
      _host(
        RetroDesktopSegmentedButton<String>(
          label: const Text('View'),
          value: 'Day',
          segments: [for (final v in _options) RetroDesktopButtonSegment(v, v)],
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final v in _options) {
      expect(_said(t, v), want[v], reason: v);
    }
    semantics.dispose();
  });

  testWidgets('RetroDesktopChoices reads as RawSegmentedButton', (t) async {
    final semantics = t.ensureSemantics();
    final want = await _raw(t, multi: false, empty: false);
    await t.pumpWidget(
      _host(
        RetroDesktopChoices(
          options: [for (final v in _options) RetroDesktopChoice(v)],
          value: 'Day',
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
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
    testWidgets('RetroDesktopToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final want = await _raw(t, multi: multi, empty: empty);
      await t.pumpWidget(
        _host(
          RetroDesktopToggleGroup<String>(
            values: _options,
            selected: const {'Day'},
            labelOf: (v) => v,
            multiple: multi,
            allowEmpty: empty,
            onChanged: (_) {},
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final v in _options) {
        expect(_said(t, v), want[v], reason: v);
      }
      semantics.dispose();
    });
  }

  testWidgets('a RetroDesktopChip that filters reads as one of many', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    final want = await _raw(t, multi: true, empty: true);
    await t.pumpWidget(
      _host(
        Row(
          children: [
            for (final v in _options)
              RetroDesktopChip(Text(v), selected: v == 'Day', onPressed: () {}),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final v in _options) {
      expect(_said(t, v), want[v], reason: v);
    }
    semantics.dispose();
  });
}
