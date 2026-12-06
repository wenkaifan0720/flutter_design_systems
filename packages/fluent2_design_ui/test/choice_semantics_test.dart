/// Every choice control announces its choice as ui_core's
/// RawSegmentedButton does: one choice of a set, a radio (checked or not, in
/// a mutually exclusive group); toggles of a set, buttons selected or not;
/// tags a group lets the user choose, the same as their kind of set.
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawSegmentedButton;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _app(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) => Fluent2Host(child: route!),
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.fluent2Theme.background,
      child: Center(child: SizedBox(width: 600, child: child)),
    ),
  ),
);

typedef _Flags = ({
  bool button,
  CheckedState checked,
  Tristate selected,
  bool group,
});

_Flags _flags(WidgetTester tester, String text) {
  final f = tester
      .getSemantics(find.text(text).first)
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

const _toggles = [
  Fluent2ToolbarToggle(
    0,
    icon: Fluent2Icon(Fluent2Icons.flag),
    label: 'Day',
    showLabel: true,
  ),
  Fluent2ToolbarToggle(
    1,
    icon: Fluent2Icon(Fluent2Icons.attach),
    label: 'Week',
    showLabel: true,
  ),
];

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

  final cases = <String, (Widget, ({_Flags on, _Flags off}))>{
    'Fluent2SegmentedButton': (
      Fluent2SegmentedButton<int>(
        semanticLabel: 'View',
        segments: const [
          Fluent2ButtonSegment(0, 'Day'),
          Fluent2ButtonSegment(1, 'Week'),
        ],
        value: 0,
        onChanged: (_) {},
      ),
      _radio,
    ),
    'Fluent2ToolbarToggleGroup, one choice': (
      Fluent2ToolbarToggleGroup<int>(
        semanticLabel: 'View',
        toggles: _toggles,
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      _radio,
    ),
    'Fluent2ToolbarToggleGroup, any number': (
      Fluent2ToolbarToggleGroup<int>(
        semanticLabel: 'Show',
        multiSelectionEnabled: true,
        toggles: _toggles,
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      _toggle,
    ),
    'Fluent2TagGroup, one choice': (
      Fluent2TagGroup<int>(
        semanticLabel: 'View',
        items: const [
          Fluent2TagItem(0, 'Day', dismissible: false),
          Fluent2TagItem(1, 'Week', dismissible: false),
        ],
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      _radio,
    ),
    'Fluent2TagGroup, any number': (
      Fluent2TagGroup<int>(
        semanticLabel: 'Show',
        multiple: true,
        items: const [
          Fluent2TagItem(0, 'Day', dismissible: false),
          Fluent2TagItem(1, 'Week', dismissible: false),
        ],
        selected: const {0},
        onSelectionChanged: (_) {},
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
