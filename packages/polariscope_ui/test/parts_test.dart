import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

void main() {
  testWidgets('a flat key turned off stays as bare as it was on', (
    tester,
  ) async {
    Mould mouldOf(bool on) {
      return tester
          .widget<Moulding>(
            find
                .descendant(
                  of: find.byKey(ValueKey(on)),
                  matching: find.byType(Moulding),
                )
                .first,
          )
          .mould;
    }

    await tester.pumpWidget(
      host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeIconButton(
              key: const ValueKey(true),
              flat: true,
              onPressed: () {},
              semanticLabel: 'Next month',
              icon: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
            ),
            const PolariscopeIconButton(
              key: ValueKey(false),
              flat: true,
              onPressed: null,
              semanticLabel: 'Previous month',
              icon: PolariscopeIcon(PolariscopeIcons.chevronStart),
            ),
          ],
        ),
      ),
    );
    expect(mouldOf(false).annealed, isFalse);
    expect(mouldOf(false).ground, mouldOf(true).ground);
  });

  group('buttons', () {
    testWidgets('press, keyboard and disabled', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeButton.primary(
                onPressed: () => n++,
                child: const Text('Start'),
              ),
              const PolariscopeButton(onPressed: null, child: Text('Off')),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(n, 1);
      await tester.tap(find.text('Off'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(n, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(n, 2);
      expect(
        tester.getSemantics(find.text('Start')),
        isSemantics(isButton: true, isEnabled: true, isFocusable: true),
      );
    });

    testWidgets('an icon button toggles and says so', (tester) async {
      var on = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeIconButton(
              icon: const PolariscopeIcon(PolariscopeIcons.star),
              semanticLabel: 'Starred',
              selected: on,
              onPressed: () => set(() => on = !on),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(PolariscopeIconButton));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      expect(
        tester.getSemantics(find.byType(PolariscopeIconButton)),
        isSemantics(label: 'Starred', isButton: true, isSelected: true),
      );
    });

    testWidgets('a letter with a name of its own is heard by that name', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeIconButton(
            icon: const Text('B', semanticsLabel: ''),
            semanticLabel: 'Bold',
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PolariscopeIconButton)),
        isSemantics(label: 'Bold', isButton: true),
      );
    });
  });

  group('choices', () {
    testWidgets('a check box runs through mixed with tristate', (tester) async {
      bool? v = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeCheckbox(
              value: v,
              tristate: true,
              label: const Text('Billable'),
              onChanged: (x) => set(() => v = x),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Billable'));
      await tester.pumpAndSettle();
      expect(v, isTrue);
      await tester.tap(find.text('Billable'));
      await tester.pumpAndSettle();
      expect(v, isNull);
      await tester.tap(find.text('Billable'));
      await tester.pumpAndSettle();
      expect(v, isFalse);
    });

    testWidgets('radios choose one', (tester) async {
      var chosen = 'Day';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in const ['Day', 'Week'])
                  PolariscopeRadio<String>(
                    value: p,
                    groupValue: chosen,
                    label: Text(p),
                    onChanged: (x) => set(() => chosen = x),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(chosen, 'Week');
      expect(
        tester.getSemantics(find.text('Week')),
        isSemantics(isChecked: true, hasCheckedState: true),
      );
    });

    testWidgets('radios in a RadioGroup: tap, arrows, one Tab stop', (
      tester,
    ) async {
      String? chosen = 'Day';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioGroup<String>(
                  groupValue: chosen,
                  onChanged: (x) => set(() => chosen = x),
                  child: const RawRadioGroupTraversal<String>(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PolariscopeRadio<String>(
                          value: 'Day',
                          label: Text('Day'),
                        ),
                        PolariscopeRadio<String>(
                          value: 'Week',
                          label: Text('Week'),
                        ),
                        PolariscopeRadio<String>(
                          value: 'Month',
                          label: Text('Month'),
                        ),
                      ],
                    ),
                  ),
                ),
                PolariscopeButton(onPressed: () {}, child: const Text('After')),
              ],
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(chosen, 'Week');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('After')),
        isSemantics(isFocused: true),
      );
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(chosen, 'Month');
      expect(
        tester.getSemantics(find.text('Month')),
        isSemantics(
          isChecked: true,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          label: 'Month',
        ),
      );
    });

    testWidgets('a switch toggles, left to right and right to left', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        var on = false;
        await tester.pumpWidget(
          host(
            StatefulBuilder(
              builder: (context, set) => PolariscopeSwitch(
                value: on,
                semanticLabel: 'Reminders',
                onChanged: (x) => set(() => on = x),
              ),
            ),
            rtl: rtl,
          ),
        );
        await tester.tap(find.byType(PolariscopeSwitch));
        await tester.pumpAndSettle();
        expect(on, isTrue);
        expect(
          tester.getSemantics(find.byType(PolariscopeSwitch)),
          isSemantics(
            label: 'Reminders',
            isToggled: true,
            hasToggledState: true,
          ),
        );
      }
    });

    testWidgets('a segmented control and a tab bar select', (tester) async {
      var seg = 0;
      var tab = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PolariscopeSegmentedButton<int>(
                    semanticLabel: 'Repeat',
                    options: const [
                      PolariscopeToggleOption(value: 0, label: 'Daily'),
                      PolariscopeToggleOption(value: 1, label: 'Weekdays'),
                    ],
                    value: seg,
                    onChanged: (v) => set(() => seg = v),
                  ),
                  PolariscopeTabBar(
                    tabs: const [
                      PolariscopeTab(label: 'Today'),
                      PolariscopeTab(label: 'Week'),
                    ],
                    selectedIndex: tab,
                    onChanged: (i) => set(() => tab = i),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Weekdays'));
      await tester.pumpAndSettle();
      expect(seg, 1);
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(tab, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a chip selects and deletes', (tester) async {
      var on = false;
      var gone = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PolariscopeChip(
                  label: 'Billable',
                  selected: on,
                  onSelected: (x) => set(() => on = x),
                ),
                PolariscopeChip(label: 'Maya', onDeleted: () => gone = true),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Billable'));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(PolariscopeChip, 'Maya'),
          matching: find.byType(PolariscopeIcon),
        ),
      );
      await tester.pumpAndSettle();
      expect(gone, isTrue);
    });

    testWidgets('a navigation bar goes to a destination', (tester) async {
      var at = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 360,
              child: PolariscopeNavigationBar(
                destinations: const [
                  PolariscopeDestination(
                    icon: PolariscopeIcon(PolariscopeIcons.sun),
                    label: 'Today',
                  ),
                  PolariscopeDestination(
                    icon: PolariscopeIcon(PolariscopeIcons.list),
                    label: 'Tasks',
                  ),
                ],
                selectedIndex: at,
                onDestinationSelected: (i) => set(() => at = i),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(at, 1);
    });
  });

  group('inputs', () {
    testWidgets('a slider follows a drag and the arrows', (tester) async {
      var v = 0.5;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 300,
              child: PolariscopeSlider(
                value: v,
                divisions: 10,
                semanticLabel: 'Volume',
                onChanged: (x) => set(() => v = x),
              ),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PolariscopeSlider));
      await tester.dragFrom(box.center, const Offset(-120, 0));
      await tester.pumpAndSettle();
      expect(v, lessThan(0.5));
      final before = v;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(v, greaterThan(before));
    });

    testWidgets('an empty field with a hint stands as tall as one with text', (
      tester,
    ) async {
      final value = TextEditingController(text: 'Maya Reed');
      addTearDown(value.dispose);
      await tester.pumpWidget(
        host(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: PolariscopeTextField(
                  key: Key('hint'),
                  hintText: 'Choose someone',
                ),
              ),
              Expanded(
                child: PolariscopeTextField(
                  key: const Key('value'),
                  controller: value,
                ),
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('hint'))).height,
        tester.getSize(find.byKey(const Key('value'))).height,
      );
    });

    testWidgets('a text field takes text and shows its error', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeTextField(
              controller: controller,
              label: 'Hours',
              hintText: 'How long?',
              errorText: 'At most 24 a day',
            ),
          ),
        ),
      );
      expect(find.text('How long?'), findsOneWidget);
      expect(find.text('At most 24 a day'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '26');
      await tester.pump();
      expect(controller.text, '26');
    });

    testWidgets('a select opens its list and takes a choice', (tester) async {
      String? v;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 320,
              child: PolariscopeSelect<String>(
                label: 'Project',
                value: v,
                hintText: 'Choose',
                onChanged: (x) => set(() => v = x),
                items: const [
                  PolariscopeSelectItem(value: 'a', label: 'Open studio'),
                  PolariscopeSelectItem(value: 'b', label: 'Field guide'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Field guide'));
      await tester.pumpAndSettle();
      expect(v, 'b');
      expect(find.text('Open studio'), findsNothing);
    });
  });

  group('overlays and feedback', () {
    testWidgets('a dialog opens and a tap outside closes it', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PolariscopeButton(
              onPressed: () => showPolariscopeDialog<void>(
                context: context,
                builder: (context) => const PolariscopeDialog(
                  title: Text('Discard changes?'),
                  content: Text('Your edits will be lost.'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
    });

    testWidgets('a toast shows its message', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PolariscopeButton(
              onPressed: () =>
                  showPolariscopeToast(context, const Text('Timer stopped')),
              child: const Text('Stop'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Stop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Timer stopped'), findsWidgets);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('a busy bar sweeps, and stands still with Reduce Motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox(width: 200, child: PolariscopeProgressBar()),
          reduce: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(
        host(const SizedBox(width: 200, child: PolariscopeProgressBar())),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a bar reports its value', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: PolariscopeProgressBar(value: 0.62, semanticLabel: 'Upload'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PolariscopeProgressBar)),
        isSemantics(label: 'Upload', value: '62'),
      );
    });
  });

  testWidgets('200% text lays out without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PolariscopeButton.primary(
                onPressed: () {},
                child: const Text('Start the timer'),
              ),
              PolariscopeCheckbox(
                value: true,
                onChanged: (_) {},
                label: const Text('Billable to the client'),
              ),
              PolariscopeSwitch(
                value: true,
                onChanged: (_) {},
                label: const Text('Reminders'),
              ),
              const PolariscopeTextField(label: 'Title', hintText: 'Task'),
              PolariscopeSegmentedButton<int>(
                options: const [
                  PolariscopeToggleOption(value: 0, label: 'Daily'),
                  PolariscopeToggleOption(value: 1, label: 'Weekdays'),
                ],
                value: 0,
                onChanged: (_) {},
              ),
              const PolariscopeCard(
                child: PolariscopeListTile(
                  title: Text('Proof the studio map'),
                  subtitle: Text('Open studio'),
                ),
              ),
              // A trailing value on a phone-wide plate wraps, not overflows.
              const SizedBox(
                width: 327,
                child: PolariscopeCard(
                  padding: EdgeInsets.zero,
                  child: PolariscopeListTile(
                    leading: PolariscopeIcon(PolariscopeIcons.user),
                    title: Text('Name'),
                    trailing: Text('Ada Lovelace'),
                  ),
                ),
              ),
            ],
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
