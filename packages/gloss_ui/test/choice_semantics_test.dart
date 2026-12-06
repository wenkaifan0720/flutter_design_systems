/// Every choice control announces its choice as ui_core's
/// RawSegmentedButton does: one choice of a set, a radio (checked or not, in
/// a mutually exclusive group); toggles of a set, buttons selected or not.
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawSegmentedButton;
import 'package:gloss_ui/gloss_ui.dart';

Widget _app(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) => GlossHost(child: route!),
  home: Center(child: SizedBox(width: 390, child: child)),
);

typedef _Flags = ({
  bool button,
  CheckedState checked,
  Tristate selected,
  bool group,
});

_Flags _flags(WidgetTester tester, String label) {
  final f = tester
      .getSemantics(find.bySemanticsLabel(label).first)
      .getSemanticsData()
      .flagsCollection;
  return (
    button: f.isButton,
    checked: f.isChecked,
    selected: f.isSelected,
    group: f.isInMutuallyExclusiveGroup,
  );
}

/// One choice of a set: a radio.
const _radio = (
  on: (
    button: false,
    checked: CheckedState.isTrue,
    selected: Tristate.none,
    group: true,
  ),
  off: (
    button: false,
    checked: CheckedState.isFalse,
    selected: Tristate.none,
    group: true,
  ),
);

/// Toggles of a set: buttons, selected or not.
const _toggle = (
  on: (
    button: true,
    checked: CheckedState.none,
    selected: Tristate.isTrue,
    group: false,
  ),
  off: (
    button: true,
    checked: CheckedState.none,
    selected: Tristate.isFalse,
    group: false,
  ),
);

void main() {
  Future<({_Flags on, _Flags off})> read(WidgetTester tester, Widget w) async {
    await tester.pumpWidget(_app(w));
    await tester.pumpAndSettle();
    return (on: _flags(tester, 'Day'), off: _flags(tester, 'Week'));
  }

  testWidgets('RawSegmentedButton, the reference, says what this test holds '
      'the look to', (tester) async {
    final h = tester.ensureSemantics();
    Widget raw({required bool multi}) => RawSegmentedButton<int>(
      options: const [0, 1],
      selected: const {0},
      multiSelectionEnabled: multi,
      onSelectionChanged: (_) {},
      labelOf: (int v) => v == 0 ? 'Day' : 'Week',
      itemBuilder: (c, int v, s) => Text(v == 0 ? 'Day' : 'Week'),
    );
    expect(await read(tester, raw(multi: false)), _radio);
    expect(await read(tester, raw(multi: true)), _toggle);
    h.dispose();
  });

  const toggles = [
    GlossToggle(value: 'd', label: Text('Day')),
    GlossToggle(value: 'w', label: Text('Week')),
  ];
  final cases = <String, (Widget, ({_Flags on, _Flags off}))>{
    'GlossSegmentedButton': (
      GlossSegmentedButton<String>(
        segments: const [
          GlossSegment(value: 'd', label: Text('Day')),
          GlossSegment(value: 'w', label: Text('Week')),
        ],
        selected: 'd',
        semanticLabel: 'View',
        onChanged: (_) {},
      ),
      _radio,
    ),
    'GlossToggleGroup, one choice': (
      GlossToggleGroup<String>(
        semanticLabel: 'View',
        toggles: toggles,
        multiSelectionEnabled: false,
        selected: const {'d'},
        onSelectionChanged: (_) {},
      ),
      _radio,
    ),
    'GlossToggleGroup, any number': (
      GlossToggleGroup<String>(
        semanticLabel: 'Show',
        toggles: toggles,
        selected: const {'d'},
        onSelectionChanged: (_) {},
      ),
      _toggle,
    ),
    'GlossRadioGroup': (
      GlossRadioGroup<String>(
        options: const ['d', 'w'],
        groupValue: 'd',
        labelOf: (v) => v == 'd' ? 'Day' : 'Week',
        onChanged: (_) {},
      ),
      _radio,
    ),
    'GlossChip, one by one': (
      Row(
        children: [
          GlossChip(
            label: const Text('Day'),
            selected: true,
            onSelected: (_) {},
          ),
          GlossChip(
            label: const Text('Week'),
            selected: false,
            onSelected: (_) {},
          ),
        ],
      ),
      _toggle,
    ),
  };
  for (final MapEntry(key: name, value: (widget, expected)) in cases.entries) {
    testWidgets('$name announces as RawSegmentedButton does', (tester) async {
      final h = tester.ensureSemantics();
      final got = await read(tester, widget);
      // ignore: avoid_print
      print('CENSUS $name on=${got.on} off=${got.off}');
      expect(got, expected);
      h.dispose();
    });
  }
}
