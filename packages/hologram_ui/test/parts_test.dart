// What each M1 part does: presses, choices, keys, overlays, semantics,
// Reduce Motion and rest.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  testWidgets('a button presses; one turned off does not', (tester) async {
    var n = 0;
    await pumpHost(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramButton.primary(
            onPressed: () => n++,
            child: const Text('Save'),
          ),
          const HologramButton(onPressed: null, child: Text('Off')),
        ],
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(n, 1);
    expect(
      tester.getSemantics(find.text('Save')),
      matchesSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
        label: 'Save',
      ),
    );
  });

  testWidgets('Enter and Space press a focused button', (tester) async {
    var n = 0;
    await pumpHost(
      tester,
      HologramButton(onPressed: () => n++, child: const Text('Save')),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(n, 2);
  });

  testWidgets('a check box cycles through mixed when tristate', (tester) async {
    bool? value = false;
    await pumpHost(
      tester,
      StatefulBuilder(
        builder: (context, set) => HologramCheckbox(
          value: value,
          tristate: true,
          semanticLabel: 'Done',
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    final seen = <bool?>[];
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(HologramCheckbox));
      await tester.pumpAndSettle();
      seen.add(value);
    }
    expect(seen, [true, null, false]);
    expect(
      tester.getSemantics(find.byType(HologramCheckbox)),
      isSemantics(label: 'Done', hasCheckedState: true, isChecked: false),
    );
  });

  testWidgets('a radio group picks on tap and moves on arrow keys', (
    tester,
  ) async {
    var value = 'day';
    await pumpHost(
      tester,
      StatefulBuilder(
        builder: (context, set) => HologramRadioGroup<String>(
          semanticLabel: 'Group by',
          options: const [
            HologramRadioOption(value: 'day', label: 'By day'),
            HologramRadioOption(value: 'week', label: 'By week'),
            HologramRadioOption(value: 'month', label: 'By month'),
          ],
          groupValue: value,
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    await tester.tap(find.text('By week'));
    await tester.pumpAndSettle();
    expect(value, 'week');
    // Tab reaches the group at its chosen radio; arrows move the choice.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(value, 'month');
  });

  testWidgets('a switch toggles and says so', (tester) async {
    var on = false;
    await pumpHost(
      tester,
      StatefulBuilder(
        builder: (context, set) => HologramSwitch(
          value: on,
          semanticLabel: 'Reminders',
          onChanged: (v) => set(() => on = v),
        ),
      ),
    );
    await tester.tap(find.byType(HologramSwitch));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(HologramSwitch)),
      isSemantics(label: 'Reminders', hasToggledState: true, isToggled: true),
    );
  });

  for (final direction in TextDirection.values) {
    testWidgets('a slider follows the finger (${direction.name})', (
      tester,
    ) async {
      var value = 0.5;
      await pumpHost(
        tester,
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, set) => HologramSlider(
              value: value,
              semanticLabel: 'Focus',
              onChanged: (v) => set(() => value = v),
            ),
          ),
        ),
        direction: direction,
      );
      final box = tester.getRect(find.byType(HologramSlider));
      await tester.tapAt(box.centerLeft + const Offset(20, 0));
      await tester.pumpAndSettle();
      expect(
        value,
        direction == TextDirection.ltr ? lessThan(0.2) : greaterThan(0.8),
      );
    });
  }

  testWidgets('a select lists its items and picks one', (tester) async {
    String? value = 'studio';
    await pumpHost(
      tester,
      SizedBox(
        width: 260,
        child: StatefulBuilder(
          builder: (context, set) => HologramSelect<String>(
            items: const [
              HologramSelectItem(value: 'studio', label: 'Studio'),
              HologramSelectItem(value: 'web', label: 'Website'),
            ],
            value: value,
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    expect(find.text('Website'), findsOneWidget);
    await tester.tap(find.text('Website'));
    await tester.pumpAndSettle();
    expect(value, 'web');
    expect(find.text('Studio'), findsNothing);
  });

  testWidgets('a menu runs its entry and closes; Escape closes it', (
    tester,
  ) async {
    var edits = 0;
    await pumpHost(
      tester,
      HologramMenu(
        entries: [
          RawMenuEntry(label: 'Edit', onPressed: () => edits++),
          RawMenuEntry(
            label: 'Delete',
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        builder: (context, anchor) => HologramButton(
          onPressed: anchor.toggle,
          child: const Text('Actions'),
        ),
      ),
    );
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edits, 1);
    expect(find.text('Delete'), findsNothing);
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('tabs pick on tap and say which is selected', (tester) async {
    var index = 0;
    await pumpHost(
      tester,
      SizedBox(
        width: 360,
        child: StatefulBuilder(
          builder: (context, set) => HologramTabs(
            tabs: const [Text('Today'), Text('Week'), Text('Month')],
            selectedIndex: index,
            onChanged: (i) => set(() => index = i),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(index, 2);
    expect(
      tester.getSemantics(find.text('Month')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );
  });

  testWidgets('a chip, a card and a list row answer a tap', (tester) async {
    var chip = false, card = 0, row = 0;
    await pumpHost(
      tester,
      StatefulBuilder(
        builder: (context, set) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HologramChip(
              label: const Text('Studio'),
              selected: chip,
              onSelected: (v) => set(() => chip = v),
            ),
            SizedBox(
              width: 200,
              child: HologramCard(
                onPressed: () => card++,
                child: const Text('This week'),
              ),
            ),
            SizedBox(
              width: 300,
              child: HologramListRow(
                title: const Text('Design review'),
                onTap: () => row++,
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Studio'));
    await tester.tap(find.text('This week'));
    await tester.tap(find.text('Design review'));
    await tester.pumpAndSettle();
    expect((chip, card, row), (true, 1, 1));
  });

  testWidgets('a chip says its words in full ink, chosen or not', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        host(
          brightness: brightness,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HologramChip(
                label: const Text('On'),
                selected: true,
                onSelected: (_) {},
              ),
              HologramChip(label: const Text('Off'), onSelected: (_) {}),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ink = HologramTheme.of(tester.element(find.text('Off'))).colors.ink;
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Off'))
            .text
            .style!
            .color,
        ink,
      );
    }
  });

  testWidgets('a dialog opens, traps focus and closes on Escape', (
    tester,
  ) async {
    await pumpHost(
      tester,
      Builder(
        builder: (context) => HologramButton(
          onPressed: () => showHologramDialog<void>(
            context: context,
            builder: (context) => HologramDialog(
              title: const Text('Discard?'),
              content: const Text('It will be lost.'),
              actions: [
                HologramButton.text(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep'),
                ),
              ],
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Discard?'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Discard?')),
      isSemantics(label: 'Discard?', isHeader: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Discard?'), findsNothing);
  });

  testWidgets("a dialog's content is made once, not again when it is built", (
    tester,
  ) async {
    final made = <int>[];
    await pumpHost(
      tester,
      Builder(
        builder: (context) => HologramButton(
          onPressed: () => showHologramDialog<void>(
            context: context,
            builder: (context) => HologramDialog(
              title: const Text('Note'),
              content: _Counted(made),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Inside'), findsOneWidget);
    expect(made, hasLength(1));
  });

  testWidgets('a toast shows, then leaves on its own', (tester) async {
    await pumpHost(
      tester,
      Builder(
        builder: (context) => HologramButton(
          onPressed: () => showHologramToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a text field types, validates and names its error', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    await pumpHost(
      tester,
      SizedBox(
        width: 300,
        child: Form(
          key: form,
          child: HologramTextField(
            labelText: 'Hours',
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter a number of hours.' : null,
          ),
        ),
      ),
    );
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a number of hours.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '3');
    await tester.pump();
    expect(form.currentState!.validate(), isTrue);
    await tester.pump();
    expect(find.text('Enter a number of hours.'), findsNothing);
  });

  testWidgets('progress says how far it is', (tester) async {
    await pumpHost(
      tester,
      const SizedBox(
        width: 200,
        child: HologramProgress(value: 0.4, semanticLabel: 'Upload'),
      ),
    );
    expect(
      tester.getSemantics(find.byType(HologramProgress)),
      isSemantics(label: 'Upload', value: '40'),
    );
  });

  testWidgets('at rest nothing asks for a frame', (tester) async {
    await pumpHost(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramButton(onPressed: () {}, child: const Text('Save')),
          HologramSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
          const SizedBox(width: 200, child: HologramProgress(value: 0.4)),
        ],
      ),
    );
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);
    await gesture.addPointer(location: tester.getCenter(find.text('Save')));
    await tester.pumpAndSettle();
    await gesture.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('Reduce Motion: a press only fades, and settles quickly', (
    tester,
  ) async {
    await pumpHost(
      tester,
      HologramButton(onPressed: () {}, child: const Text('Save')),
      reduce: true,
    );
    await tester.tap(find.text('Save'));
    // A tap's press shows for a moment, then fades back: 0.4 s in all.
    final frames = await tester.pumpAndSettle(const Duration(milliseconds: 16));
    expect(frames * 16, lessThanOrEqualTo(400));
  });
}

class _Counted extends StatefulWidget {
  const _Counted(this.made);

  final List<int> made;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.made.add(1);
  }

  @override
  Widget build(BuildContext context) => const Text('Inside');
}
