// Choice semantics (family item 2c): every control that picks one of a few
// announces as ui_core's RawSegmentedButton does for a single choice (the
// chosen one checked, every one in a mutually exclusive group), and every
// control that latches several as its multi-select does (each one selected
// or not). A radio group's rows are Flutter's radios: checked, in a group.
// The census lines (CENSUS|...) are the READY's table.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

Widget _app(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: StudioTheme(
    data: StudioThemeData.light(),
    child: Center(child: child),
  ),
);

typedef _Flags = ({
  Tristate selected,
  CheckedState checked,
  bool exclusive,
  bool button,
});

_Flags _flagsOf(WidgetTester tester, String label) {
  final data = tester
      .getSemantics(find.bySemanticsLabel(RegExp('^$label\$')).first)
      .getSemanticsData();
  final f = data.flagsCollection;
  return (
    selected: f.isSelected,
    checked: f.isChecked,
    exclusive: f.isInMutuallyExclusiveGroup,
    button: f.isButton,
  );
}

String _say(_Flags f) =>
    'selected ${f.selected.name}, checked ${f.checked.name}, '
    'group ${f.exclusive}, button ${f.button}';

// The chosen and the other option's flags in [control].
Future<(_Flags, _Flags)> _read(
  WidgetTester tester,
  String name,
  Widget control,
) async {
  await tester.pumpWidget(_app(control));
  final on = _flagsOf(tester, 'Day');
  final off = _flagsOf(tester, 'Week');
  debugPrint('CENSUS|$name|on: ${_say(on)}|off: ${_say(off)}');
  return (on, off);
}

Widget _raw({required bool multi}) => RawSegmentedButton<String>(
  options: const ['Day', 'Week'],
  selected: const {'Day'},
  multiSelectionEnabled: multi,
  onSelectionChanged: (_) {},
  itemBuilder: (context, value, states) => Text(value),
);

void main() {
  late (_Flags, _Flags) single;
  late (_Flags, _Flags) multi;

  Future<void> reference(WidgetTester tester) async {
    single = await _read(tester, 'RawSegmentedButton', _raw(multi: false));
    multi = await _read(
      tester,
      'RawSegmentedButton (multi)',
      _raw(multi: true),
    );
  }

  // Both choices announce as the reference does, the chosen and the other.
  void same((_Flags, _Flags) got, (_Flags, _Flags) want, String name) {
    for (final (i, (g, w)) in [(got.$1, want.$1), (got.$2, want.$2)].indexed) {
      final which = i == 0 ? 'chosen' : 'other';
      expect(g.selected, w.selected, reason: '$name $which selected');
      expect(g.checked, w.checked, reason: '$name $which checked');
      expect(g.exclusive, w.exclusive, reason: '$name $which group');
    }
  }

  testWidgets('a segmented button picks one as RawSegmentedButton does', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await reference(tester);
    final got = await _read(
      tester,
      'StudioSegmentedButton',
      StudioSegmentedButton<String>(
        semanticLabel: 'Range',
        segments: const [
          StudioSegment(value: 'Day', label: Text('Day')),
          StudioSegment(value: 'Week', label: Text('Week')),
        ],
        value: 'Day',
        onChanged: (_) {},
      ),
    );
    same(got, single, 'StudioSegmentedButton');
    handle.dispose();
  });

  testWidgets('a toggle bank picks one, or latches several, as '
      'RawSegmentedButton does', (tester) async {
    final handle = tester.ensureSemantics();
    await reference(tester);
    final one = await _read(
      tester,
      'StudioToggleBank (single)',
      StudioToggleBank<String>(
        options: const ['Day', 'Week'],
        selected: const {'Day'},
        multiSelectionEnabled: false,
        labelOf: (s) => s,
        onSelectionChanged: (_) {},
      ),
    );
    same(one, single, 'StudioToggleBank (single)');
    final several = await _read(
      tester,
      'StudioToggleBank (multi)',
      StudioToggleBank<String>(
        options: const ['Day', 'Week'],
        selected: const {'Day'},
        labelOf: (s) => s,
        onSelectionChanged: (_) {},
      ),
    );
    same(several, multi, 'StudioToggleBank (multi)');
    handle.dispose();
  });

  testWidgets('choice chips latch as RawSegmentedButton\'s multi-select does', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await reference(tester);
    final got = await _read(
      tester,
      'StudioChip',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioChip(
            label: const Text('Day'),
            selected: true,
            onSelected: (_) {},
          ),
          StudioChip(
            label: const Text('Week'),
            selected: false,
            onSelected: (_) {},
          ),
        ],
      ),
    );
    same(got, multi, 'StudioChip');
    handle.dispose();
  });

  testWidgets(
    'a radio group\'s rows are radios: the chosen checked, in a group',
    (tester) async {
      final handle = tester.ensureSemantics();
      final (on, off) = await _read(
        tester,
        'StudioRadioGroup',
        StudioRadioGroup<String>(
          options: const ['Day', 'Week'],
          value: 'Day',
          labelOf: (s) => s,
          onChanged: (_) {},
        ),
      );
      expect(on.checked, CheckedState.isTrue);
      expect(off.checked, CheckedState.isFalse);
      expect(on.exclusive && off.exclusive, isTrue);
      handle.dispose();
    },
  );
}
