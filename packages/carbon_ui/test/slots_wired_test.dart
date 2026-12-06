// 2.0 wires every theme slot and every style slot a part draws with: the
// seven slots 0.3 left unread reach their parts, and sizes and room reach
// the parts that had none.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';

// A style that notes each slot a part asks it for, and gives none.
class _Probe extends RawStyle {
  _Probe();

  final reads = <String>{};

  @override
  WidgetStateProperty<Color?>? get backgroundColor {
    reads.add('backgroundColor');
    return null;
  }

  @override
  WidgetStateProperty<Color?>? get sideColor {
    reads.add('sideColor');
    return null;
  }

  @override
  WidgetStateProperty<Color?>? get foregroundColor {
    reads.add('foregroundColor');
    return null;
  }

  @override
  WidgetStateProperty<TextStyle?>? get textStyle {
    reads.add('textStyle');
    return null;
  }

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}

void main() {
  Future<Set<String>> reads(
    WidgetTester tester,
    CarbonThemeData Function(CarbonThemeData theme, _Probe probe) put,
    Widget part,
  ) async {
    final probe = _Probe();
    await pumpCarbon(tester, part, theme: put(CarbonThemeData.light(), probe));
    return probe.reads;
  }

  testWidgets('buttonGroupStyle reaches the button group', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(buttonGroupStyle: p),
      CarbonButtonGroup(
        items: [
          CarbonButtonGroupItem(label: 'Day', onPressed: () {}),
          CarbonButtonGroupItem(label: 'Week', onPressed: () {}),
        ],
      ),
    );
    expect(
      got,
      containsAll(['backgroundColor', 'sideColor', 'foregroundColor']),
    );
  });

  testWidgets('splitButtonStyle reaches the split button', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(splitButtonStyle: p),
      CarbonSplitButton(
        label: const Text('Save'),
        onPressed: () {},
        actions: [CarbonSplitAction(label: 'Save a copy', onPressed: () {})],
      ),
    );
    expect(
      got,
      containsAll(['backgroundColor', 'sideColor', 'foregroundColor']),
    );
  });

  testWidgets('linkStyle reaches the link', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(linkStyle: p),
      CarbonLink(const Text('Forgot your password?'), onPressed: () {}),
    );
    expect(got, containsAll(['foregroundColor', 'textStyle']));
  });

  testWidgets('checkboxStyle reaches the checkbox', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(checkboxStyle: p),
      CarbonCheckbox(
        value: true,
        onChanged: (_) {},
        label: const Text('Remember me'),
      ),
    );
    expect(
      got,
      containsAll([
        'backgroundColor',
        'sideColor',
        'foregroundColor',
        'textStyle',
      ]),
    );
  });

  testWidgets('switchStyle reaches the switch and a switch row', (
    tester,
  ) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(switchStyle: p),
      Column(
        children: [
          CarbonSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
          CarbonSwitchListTile(
            title: const Text('Reminders'),
            value: false,
            onChanged: (_) {},
          ),
        ],
      ),
    );
    expect(got, containsAll(['backgroundColor', 'sideColor']));
  });

  testWidgets('sheetStyle reaches the sheet', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(sheetStyle: p),
      const CarbonSheet(title: Text('Sort by'), child: Text('Title')),
    );
    expect(
      got,
      containsAll([
        'backgroundColor',
        'sideColor',
        'foregroundColor',
        'textStyle',
      ]),
    );
  });

  testWidgets('actionSheetStyle reaches the action sheet', (tester) async {
    final probe = _Probe();
    await pumpCarbon(
      tester,
      Builder(
        builder: (context) => CarbonButton(
          onPressed: () => showCarbonActionSheet<String>(
            context: context,
            title: const Text('Middlemarch'),
            actions: const [
              CarbonSheetAction(label: 'Move to shelf', value: 'move'),
            ],
          ),
          child: const Text('Open'),
        ),
      ),
      theme: CarbonThemeData.light().copyWith(actionSheetStyle: probe),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      probe.reads,
      containsAll(['backgroundColor', 'sideColor', 'foregroundColor']),
    );
  });

  testWidgets('a key takes the fixed size its style gives', (tester) async {
    await pumpCarbon(
      tester,
      Center(
        child: CarbonButton(
          onPressed: () {},
          style: const RawStyle(
            fixedSize: WidgetStatePropertyAll(Size(200, 52)),
          ),
          child: const Text('Go'),
        ),
      ),
    );
    expect(tester.getSize(find.byType(CarbonButton)), const Size(200, 52));
  });

  testWidgets('a tag takes the least height and room its style gives', (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      const Center(
        child: CarbonTag(
          label: Text('Reading'),
          style: RawStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, 48)),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 30),
            ),
          ),
        ),
      ),
    );
    final tag = tester.getRect(find.byType(CarbonTag));
    final words = tester.getRect(find.text('Reading'));
    expect(tag.height, 48);
    expect(tag.right - words.right, greaterThanOrEqualTo(30));
  });

  testWidgets('a chip and a tab bar read their room', (tester) async {
    await pumpCarbon(
      tester,
      Column(
        children: [
          CarbonChip(
            label: const Text('Unread'),
            selected: false,
            onSelected: (_) {},
            style: const RawStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 40),
              ),
            ),
          ),
          CarbonTabBar<String>(
            tabs: const [
              CarbonSegment(value: 'a', label: 'Notes'),
              CarbonSegment(value: 'b', label: 'Quotes'),
            ],
            value: 'a',
            onChanged: (_) {},
            style: const RawStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 40),
              ),
            ),
          ),
        ],
      ),
    );
    final chip = tester.getRect(find.byType(CarbonChip));
    final unread = tester.getRect(find.text('Unread'));
    expect(unread.left - chip.left, greaterThanOrEqualTo(40));
    final notes = tester.getRect(find.text('Notes'));
    final quotes = tester.getRect(find.text('Quotes'));
    expect(quotes.left - notes.right, greaterThanOrEqualTo(80));
  });
}
