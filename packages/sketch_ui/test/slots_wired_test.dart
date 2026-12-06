// 2.0 wires every theme slot and every style slot a part draws with: the
// seven slots 0.3 left unread reach their parts, and sizes and room reach
// the parts that had none.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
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
    SketchThemeData Function(SketchThemeData theme, _Probe probe) put,
    Widget part,
  ) async {
    final probe = _Probe();
    await pumpSketch(tester, part, theme: put(SketchThemeData.light(), probe));
    return probe.reads;
  }

  testWidgets('buttonGroupStyle reaches the button group', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(buttonGroupStyle: p),
      SketchButtonGroup(
        items: [
          SketchButtonGroupItem(label: 'Day', onPressed: () {}),
          SketchButtonGroupItem(label: 'Week', onPressed: () {}),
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
      SketchSplitButton(
        label: const Text('Save'),
        onPressed: () {},
        actions: [SketchSplitAction(label: 'Save a copy', onPressed: () {})],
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
      SketchLink(const Text('Forgot your password?'), onPressed: () {}),
    );
    expect(got, containsAll(['foregroundColor', 'sideColor', 'textStyle']));
  });

  testWidgets('checkboxStyle reaches the checkbox', (tester) async {
    final got = await reads(
      tester,
      (t, p) => t.copyWith(checkboxStyle: p),
      SketchCheckbox(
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
          SketchSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
          SketchSwitchListTile(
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
      const SketchSheet(title: Text('Sort by'), child: Text('Title')),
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
    await pumpSketch(
      tester,
      Builder(
        builder: (context) => SketchButton(
          onPressed: () => showSketchActionSheet<String>(
            context: context,
            title: const Text('Middlemarch'),
            actions: const [
              SketchSheetAction(label: 'Move to shelf', value: 'move'),
            ],
          ),
          child: const Text('Open'),
        ),
      ),
      theme: SketchThemeData.light().copyWith(actionSheetStyle: probe),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      probe.reads,
      containsAll(['backgroundColor', 'sideColor', 'foregroundColor']),
    );
  });

  testWidgets('a key takes the fixed size its style gives', (tester) async {
    await pumpSketch(
      tester,
      Center(
        child: SketchButton(
          onPressed: () {},
          style: const RawStyle(
            fixedSize: WidgetStatePropertyAll(Size(200, 52)),
          ),
          child: const Text('Go'),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SketchButton)), const Size(200, 52));
  });

  testWidgets('a tag takes the least height and room its style gives', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const Center(
        child: SketchTag(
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
    final tag = tester.getRect(find.byType(SketchTag));
    final words = tester.getRect(find.text('Reading'));
    expect(tag.height, 48);
    expect(tag.right - words.right, greaterThanOrEqualTo(30));
  });

  testWidgets('a chip and a tab bar read their room', (tester) async {
    await pumpSketch(
      tester,
      Column(
        children: [
          SketchChip(
            label: const Text('Unread'),
            selected: false,
            onSelected: (_) {},
            style: const RawStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 40),
              ),
            ),
          ),
          SketchTabBar<String>(
            tabs: const [
              SketchSegment(value: 'a', label: 'Notes'),
              SketchSegment(value: 'b', label: 'Quotes'),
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
    final chip = tester.getRect(find.byType(SketchChip));
    final unread = tester.getRect(find.text('Unread'));
    expect(unread.left - chip.left, greaterThanOrEqualTo(40));
    final notes = tester.getRect(find.text('Notes'));
    final quotes = tester.getRect(find.text('Quotes'));
    expect(quotes.left - notes.right, greaterThanOrEqualTo(80));
  });
}
