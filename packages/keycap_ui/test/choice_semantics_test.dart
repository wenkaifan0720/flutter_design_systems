/// Every choice control announces its choice as ui_core's
/// RawSegmentedButton does: one choice of a set, a radio (checked or not, in
/// a mutually exclusive group); toggles of a set, buttons selected or not.
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, route) =>
          KeycapTheme(data: KeycapThemeData.of(brightness), child: route!),
      home: Material(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 320, child: child),
          ),
        ),
      ),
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
      labelOf: (v) => v == 0 ? 'Day' : 'Week',
      itemBuilder: (c, v, s) => Text(v == 0 ? 'Day' : 'Week'),
    );
    expect(await read(tester, raw(multi: false)), _radio);
    expect(await read(tester, raw(multi: true)), _toggle);
    h.dispose();
  });

  const segments = [
    KeycapSegment(value: 'd', label: Text('Day')),
    KeycapSegment(value: 'w', label: Text('Week')),
  ];
  const options = [
    KeycapToggleOption(value: 'd', label: Text('Day')),
    KeycapToggleOption(value: 'w', label: Text('Week')),
  ];
  final cases = <String, (Widget, ({_Flags on, _Flags off}))>{
    'KeycapSegmentedButton, one choice': (
      KeycapSegmentedButton<String>(
        segments: segments,
        selected: const {'d'},
        semanticLabel: 'View',
        onSelectionChanged: (_) {},
      ),
      _radio,
    ),
    'KeycapSegmentedButton, any number': (
      KeycapSegmentedButton<String>(
        segments: segments,
        selected: const {'d'},
        multiSelectionEnabled: true,
        emptySelectionAllowed: true,
        semanticLabel: 'Show',
        onSelectionChanged: (_) {},
      ),
      _toggle,
    ),
    'KeycapToggleGroup, one choice': (
      KeycapToggleGroup<String>(
        options: options,
        selected: const {'d'},
        multiSelectionEnabled: false,
        semanticLabel: 'View',
        onSelectionChanged: (_) {},
      ),
      _radio,
    ),
    'KeycapToggleGroup, any number': (
      KeycapToggleGroup<String>(
        options: options,
        selected: const {'d'},
        semanticLabel: 'Show',
        onSelectionChanged: (_) {},
      ),
      _toggle,
    ),
    'KeycapRadioGroup': (
      KeycapRadioGroup<String>(
        options: const ['d', 'w'],
        groupValue: 'd',
        labelOf: (v) => v == 'd' ? 'Day' : 'Week',
        onChanged: (_) {},
      ),
      _radio,
    ),
    'KeycapChip, one by one': (
      Row(
        children: [
          KeycapChip(const Text('Day'), selected: true, onSelected: (_) {}),
          KeycapChip(const Text('Week'), onSelected: (_) {}),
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
