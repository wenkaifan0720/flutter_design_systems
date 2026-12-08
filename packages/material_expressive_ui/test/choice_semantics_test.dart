/// Every choice control announces its choice as ui_core's
/// RawSegmentedButton does: one choice of a set, a radio (checked or not, in
/// a mutually exclusive group); toggles of a set, buttons selected or not; a
/// filter chip or a multi-choice tile, checked or not (as Flutter's own chips
/// say it on the web), never a bare "selected" a browser reads as current.
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

final _theme = ExpressiveThemeData.baseline(Brightness.light);

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  home: ExpressiveHost(
    theme: _theme,
    brightness: Brightness.light,
    child: Center(child: SizedBox(width: 600, child: child)),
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

const _segments = [
  ExpressiveButtonSegment(0, Text('Day')),
  ExpressiveButtonSegment(1, Text('Week')),
];
const _options = [
  ExpressiveChoiceOption(value: 0, title: Text('Day')),
  ExpressiveChoiceOption(value: 1, title: Text('Week')),
];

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

/// A filter chip, a multi-choice tile: checked or not, on its own.
const _check = (
  on: (
    button: false,
    checked: CheckedState.isTrue,
    selected: Tristate.none,
    group: false,
  ),
  off: (
    button: false,
    checked: CheckedState.isFalse,
    selected: Tristate.none,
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
      labelOf: (v) => v == 0 ? 'Day' : 'Week',
      itemBuilder: (c, v, s) => Text(v == 0 ? 'Day' : 'Week'),
    );
    expect(await read(tester, raw(multi: false)), _radio);
    expect(await read(tester, raw(multi: true)), _toggle);
    h.dispose();
  });

  final cases = <String, (Widget, ({_Flags on, _Flags off}))>{
    'ExpressiveSegmentedButton': (
      ExpressiveSegmentedButton<int>(
        segments: _segments,
        value: 0,
        onChanged: (_) {},
      ),
      _radio,
    ),
    'ExpressiveToggleGroup': (
      ExpressiveToggleGroup<int>(
        segments: _segments,
        value: 0,
        onChanged: (_) {},
      ),
      _radio,
    ),
    'ExpressiveChoiceGroup.single': (
      ExpressiveChoiceGroup<int>.single(
        options: _options,
        value: 0,
        onChanged: (_) {},
      ),
      _radio,
    ),
    'ExpressiveChoiceTile': (
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveChoiceTile(
            title: const Text('Day'),
            selected: true,
            onPressed: () {},
          ),
          ExpressiveChoiceTile(title: const Text('Week'), onPressed: () {}),
        ],
      ),
      _radio,
    ),
    'ExpressiveMultiChoiceSegmentedButton': (
      ExpressiveMultiChoiceSegmentedButton<int>(
        segments: _segments,
        value: const {0},
        onChanged: (_) {},
      ),
      _toggle,
    ),
    'ExpressiveToggleGroup.multiple': (
      ExpressiveToggleGroup<int>.multiple(
        segments: _segments,
        values: const {0},
        onChanged: (_) {},
      ),
      _toggle,
    ),
    'ExpressiveButtonGroup of ExpressiveToggleButtons': (
      ExpressiveButtonGroup(
        children: [
          ExpressiveToggleButton(
            value: true,
            onChanged: (_) {},
            label: const Text('Day'),
          ),
          ExpressiveToggleButton(
            value: false,
            onChanged: (_) {},
            label: const Text('Week'),
          ),
        ],
      ),
      _toggle,
    ),
    'ExpressiveChip.filter': (
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveChip.filter(
            const Text('Day'),
            selected: true,
            onPressed: () {},
          ),
          ExpressiveChip.filter(
            const Text('Week'),
            selected: false,
            onPressed: () {},
          ),
        ],
      ),
      _check,
    ),
    'ExpressiveChip.input': (
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveChip.input(
            const Text('Day'),
            selected: true,
            onPressed: () {},
          ),
          ExpressiveChip.input(const Text('Week'), onPressed: () {}),
        ],
      ),
      _check,
    ),
    'ExpressiveChoiceGroup.multi': (
      ExpressiveChoiceGroup<int>.multi(
        options: _options,
        values: const {0},
        onChanged: (_) {},
      ),
      _check,
    ),
    'ExpressiveChoiceTile.multi': (
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveChoiceTile.multi(
            title: const Text('Day'),
            selected: true,
            onPressed: () {},
          ),
          ExpressiveChoiceTile.multi(
            title: const Text('Week'),
            onPressed: () {},
          ),
        ],
      ),
      _check,
    ),
  };
  for (final MapEntry(:key, value: (widget, expected)) in cases.entries) {
    testWidgets('$key announces its choice', (tester) async {
      final h = tester.ensureSemantics();
      expect(await read(tester, widget), expected);
      h.dispose();
    });
  }
}
