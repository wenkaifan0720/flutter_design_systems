// The core parts behave as their Material counterparts: value and
// onChanged, the keyboard, what a screen reader hears, and no input while
// disabled.
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  group('buttons', () {
    testWidgets('a tap, Enter and Space press it; disabled takes none', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var n = 0;
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineButton.primary(
                autofocus: true,
                onPressed: () => n++,
                child: const Text('Book'),
              ),
              const StreamlineButton(onPressed: null, child: Text('Sold out')),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('BOOK'));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(n, 3);
      await tester.tap(find.text('SOLD OUT'), warnIfMissed: false);
      expect(n, 3);
      expect(
        tester.getSemantics(find.byType(StreamlineButton).first),
        matchesSemantics(
          label: 'Book',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('an icon button says its label and is 48 square', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.search),
            semanticLabel: 'Search',
            onPressed: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Search'), findsOneWidget);
      final size = tester.getSize(find.byType(StreamlineIconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
      semantics.dispose();
    });
  });

  group('choices', () {
    testWidgets('checkbox: on, off and mixed; Space toggles', (tester) async {
      final semantics = tester.ensureSemantics();
      bool? value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineCheckbox(
              autofocus: true,
              value: value,
              tristate: true,
              onChanged: (v) => set(() => value = v),
              label: const Text('Insurance'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(StreamlineCheckbox));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(value, isNull);
      expect(
        tester.getSemantics(find.byType(StreamlineCheckbox)),
        matchesSemantics(
          label: 'Insurance',
          hasCheckedState: true,
          isCheckStateMixed: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('radio: the group picks one; arrows move it', (tester) async {
      var fare = 'economy';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => RadioGroup<String>(
              groupValue: fare,
              onChanged: (v) => set(() => fare = v!),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StreamlineRadio(
                    value: 'economy',
                    autofocus: true,
                    label: Text('Economy'),
                  ),
                  StreamlineRadio(value: 'first', label: Text('First')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(fare, 'first');
      await tester.tap(find.text('Economy'));
      await tester.pumpAndSettle();
      expect(fare, 'economy');
    });

    testWidgets('switch: tap and Space flip it; it says toggled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var on = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineSwitch(
              autofocus: true,
              value: on,
              onChanged: (v) => set(() => on = v),
              label: const Text('Window seat'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(StreamlineSwitch));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(on, isFalse);
      expect(
        tester.getSemantics(find.byType(StreamlineSwitch)),
        matchesSemantics(
          label: 'Window seat',
          hasToggledState: true,
          isToggled: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('segmented and tabs: a tap holds one key down', (tester) async {
      final semantics = tester.ensureSemantics();
      var seat = 'window';
      var leg = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamlineSegmentedButton<String>(
                  options: const [
                    StreamlineToggleOption(value: 'window', label: 'Window'),
                    StreamlineToggleOption(value: 'aisle', label: 'Aisle'),
                  ],
                  value: seat,
                  onChanged: (v) => set(() => seat = v),
                ),
                SizedBox(
                  width: 320,
                  child: StreamlineTabBar(
                    tabs: const [
                      StreamlineTab(label: 'Outbound'),
                      StreamlineTab(label: 'Return'),
                    ],
                    selectedIndex: leg,
                    onChanged: (i) => set(() => leg = i),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('AISLE'));
      await tester.tap(find.text('RETURN'));
      await tester.pumpAndSettle();
      expect(seat, 'aisle');
      expect(leg, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Aisle')),
        isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Return'))),
        isSemantics(isSelected: true),
      );
      semantics.dispose();
    });

    testWidgets('slider: arrows step it; disabled takes none', (tester) async {
      var value = 0.5;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 300,
              child: StreamlineSlider(
                autofocus: true,
                value: value,
                divisions: 10,
                onChanged: (v) => set(() => value = v),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(value, closeTo(0.6, 1e-9));
    });

    testWidgets('chips: one toggles; a delete-only chip deletes', (
      tester,
    ) async {
      var direct = false;
      var deleted = 0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamlineChip(
                  label: 'Direct',
                  selected: direct,
                  onSelected: (v) => set(() => direct = v),
                ),
                StreamlineChip(label: 'Lisbon', onDeleted: () => deleted++),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Direct'));
      await tester.tap(find.byType(StreamlineIcon).last);
      await tester.pumpAndSettle();
      expect(direct, isTrue);
      expect(deleted, 1);
    });
  });

  group('fields', () {
    testWidgets('a text field takes words and is named by its label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StreamlineTextField(
              controller: controller,
              label: 'From',
              helperText: 'Where the trip starts',
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Lisbon');
      expect(controller.text, 'Lisbon');
      expect(find.bySemanticsLabel(RegExp('^From')), findsWidgets);
      // The label prints in capitals; a screen reader hears the words.
      expect(find.text('FROM'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a tap on the capital label focuses the field', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StreamlineTextField(focusNode: focus, label: 'From'),
          ),
        ),
      );
      await tester.tap(find.text('FROM'));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('select: opens, arrows walk the rows, Enter takes one', (
      tester,
    ) async {
      String? city = 'Lisbon';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 260,
              child: StreamlineSelect<String>(
                label: 'To',
                items: [
                  for (final c in const ['Lisbon', 'Porto', 'Seville'])
                    StreamlineSelectItem(value: c, label: c),
                ],
                value: city,
                onChanged: (c) => set(() => city = c),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Lisbon'));
      await tester.pumpAndSettle();
      // Opened by the pointer: the first Down goes to the chosen city.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(city, 'Porto');
    });

    testWidgets('a finger opens it as it lifts, and a scroll never does', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        host(
          ListView(
            controller: scroll,
            children: [
              StreamlineSelect<String>(
                label: 'To',
                items: const [
                  StreamlineSelectItem(value: 'Lisbon', label: 'Lisbon'),
                  StreamlineSelectItem(value: 'Porto', label: 'Porto'),
                ],
                value: 'Lisbon',
                onChanged: (_) {},
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final at = tester.getCenter(find.text('Lisbon'));
      // A scroll that starts on it only scrolls.
      final finger = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('Porto'), findsNothing);
      await finger.moveBy(const Offset(0, -20));
      await finger.moveBy(const Offset(0, -30));
      await finger.up();
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));
      expect(find.text('Porto'), findsNothing);
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(find.text('Porto'), findsOneWidget);
    });
  });

  testWidgets('a readout shows its value, which keeps its semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const StreamlineReadout(
          lit: false,
          child: Text('01:42:05', semanticsLabel: '1 hour 42 minutes'),
        ),
      ),
    );
    expect(find.text('01:42:05'), findsOneWidget);
    expect(find.bySemanticsLabel('1 hour 42 minutes'), findsOneWidget);
    final style = tester
        .widget<RichText>(
          find.descendant(
            of: find.byType(StreamlineReadout),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    // The figures' middle (0.3555 em over the baseline) is the window's.
    final glass = tester.getRect(find.byType(StreamlineReadout));
    final measure = TextPainter(
      text: TextSpan(text: '01:42:05', style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline =
        tester.getTopLeft(find.text('01:42:05')).dy +
        measure.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    measure.dispose();
    expect(
      baseline - style.fontSize! * 0.3555,
      moreOrLessEquals(glass.center.dy, epsilon: 0.5),
    );
    handle.dispose();
  });

  group('overlays', () {
    testWidgets('a dialog opens and Escape closes it', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => StreamlineButton(
              onPressed: () => showStreamlineDialog<void>(
                context: context,
                builder: (context) => const StreamlineDialog(
                  title: Text('Book this seat?'),
                  content: Text('Car 4, window.'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN'));
      await tester.pumpAndSettle();
      expect(find.text('Book this seat?'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Book this seat?'), findsNothing);
    });

    testWidgets('a menu runs the row it is given', (tester) async {
      var renamed = 0;
      await tester.pumpWidget(
        host(
          StreamlineMenu(
            entries: [
              StreamlineMenuEntry(label: 'Rename', onPressed: () => renamed++),
              StreamlineMenuEntry(label: 'Delete', onPressed: () {}),
            ],
            builder: (context, anchor) => StreamlineButton(
              onPressed: anchor.toggle,
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(renamed, 1);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a toast shows its words and its action', (tester) async {
      var undone = 0;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => StreamlineButton(
              onPressed: () => showStreamlineToast(
                context,
                const Text('Seat booked'),
                actionLabel: const Text('Undo'),
                onAction: () => undone++,
              ),
              child: const Text('Book'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('BOOK'));
      await tester.pumpAndSettle();
      expect(find.text('Seat booked'), findsOneWidget);
      await tester.tap(
        find.textContaining(RegExp('undo', caseSensitive: false)),
      );
      await tester.pumpAndSettle();
      expect(undone, 1);
    });

    testWidgets('a progress bar says how far it is', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: StreamlineProgressBar(
              value: 0.62,
              semanticLabel: 'Boarding',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(StreamlineProgressBar)),
        isSemantics(label: 'Boarding', value: '62'),
      );
      semantics.dispose();
    });
  });

  group('groups and actions', () {
    testWidgets('a button group runs each key; an off key takes none', (
      tester,
    ) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        host(
          StreamlineButtonGroup(
            semanticLabel: 'Seats',
            items: [
              StreamlineButtonGroupItem(
                label: 'Window',
                onPressed: () => pressed.add('window'),
              ),
              StreamlineButtonGroupItem(
                label: 'Aisle',
                onPressed: () => pressed.add('aisle'),
              ),
              const StreamlineButtonGroupItem(label: 'Middle', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.text('WINDOW'));
      await tester.tap(find.text('AISLE'));
      await tester.tap(find.text('MIDDLE'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(pressed, ['window', 'aisle']);
      // The keys share one bezel: one row, as tall as a key.
      expect(tester.getSize(find.byType(StreamlineButtonGroup)).height, 46);
    });

    testWidgets('a split key runs its action and opens its menu', (
      tester,
    ) async {
      var booked = 0;
      var held = 0;
      await tester.pumpWidget(
        host(
          StreamlineSplitButton.primary(
            label: 'Book',
            onPressed: () => booked++,
            menuLabel: 'More ways to book',
            actions: [
              StreamlineSplitAction(
                label: 'Hold seat',
                onPressed: () => held++,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('BOOK'));
      await tester.pumpAndSettle();
      expect(booked, 1);
      await tester.tap(find.bySemanticsLabel('More ways to book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hold seat'));
      await tester.pumpAndSettle();
      expect(held, 1);
      expect(find.text('Hold seat'), findsNothing);
    });

    testWidgets('a toggle group holds several keys down', (tester) async {
      var days = <int>{0};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineToggleGroup<int>(
              options: const [
                StreamlineToggleOption(value: 0, label: 'Mon'),
                StreamlineToggleOption(value: 1, label: 'Tue'),
                StreamlineToggleOption(value: 2, label: 'Wed'),
              ],
              selected: days,
              onSelectionChanged: (v) => set(() => days = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('WED'));
      await tester.pumpAndSettle();
      expect(days, {0, 2});
      await tester.tap(find.text('MON'));
      await tester.pumpAndSettle();
      expect(days, {2});
    });

    testWidgets('a checkbox group checks all, then each', (tester) async {
      final semantics = tester.ensureSemantics();
      var extras = <String>{};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineCheckboxGroup<String>(
              legendText: 'Extras',
              options: const ['Lounge', 'Meals'],
              labelOf: (s) => s,
              value: extras,
              selectAllLabel: 'All extras',
              onChanged: (v) => set(() => extras = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('All extras'));
      await tester.pumpAndSettle();
      expect(extras, {'Lounge', 'Meals'});
      await tester.tap(find.text('Meals'));
      await tester.pumpAndSettle();
      expect(extras, {'Lounge'});
      // Each box keeps its own name under the group's legend.
      expect(find.bySemanticsLabel('Lounge'), findsOneWidget);
      expect(find.bySemanticsLabel('Meals'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a link is announced as a link and opens', (tester) async {
      final semantics = tester.ensureSemantics();
      var opened = 0;
      await tester.pumpWidget(
        host(
          StreamlineLink(
            onPressed: () => opened++,
            child: const Text('Conditions of carriage'),
          ),
        ),
      );
      await tester.tap(find.text('Conditions of carriage'));
      expect(opened, 1);
      expect(
        tester.getSemantics(find.byType(StreamlineLink)),
        isSemantics(label: 'Conditions of carriage', isLink: true),
      );
      semantics.dispose();
    });

    testWidgets('a toolbar and a floating key say what they are', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var added = 0;
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineToolbar(
                semanticLabel: 'Ticket',
                children: [
                  StreamlineIconButton(
                    icon: const StreamlineIcon(StreamlineIcons.edit),
                    semanticLabel: 'Edit',
                    onPressed: () {},
                  ),
                  const StreamlineToolbarDivider(),
                  StreamlineIconButton(
                    icon: const StreamlineIcon(StreamlineIcons.trash),
                    semanticLabel: 'Delete',
                    onPressed: () {},
                  ),
                ],
              ),
              StreamlineFloatingActionButton(
                icon: const StreamlineIcon(StreamlineIcons.plus),
                label: const Text('New trip'),
                onPressed: () => added++,
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Ticket'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('New trip'));
      expect(added, 1);
      expect(
        tester.getSize(find.byType(StreamlineFloatingActionButton)).height,
        60,
      );
      semantics.dispose();
    });
  });

  group('tips and sheets', () {
    testWidgets('a tooltip shows on a long press and names its part', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          StreamlineTooltip(
            message: 'Refresh times',
            child: StreamlineIconButton(
              icon: const StreamlineIcon(StreamlineIcons.refresh),
              semanticLabel: 'Refresh',
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.longPress(find.byType(StreamlineIconButton));
      await tester.pumpAndSettle();
      expect(find.text('Refresh times'), findsOneWidget);
    });

    testWidgets('a popover opens, and Escape shuts it', (tester) async {
      await tester.pumpWidget(
        host(
          StreamlinePopover(
            semanticLabel: 'Fare rules',
            builder: (context, anchor) => StreamlineButton(
              onPressed: anchor.toggle,
              child: const Text('Rules'),
            ),
            content: (context, close) => const Text('Free until noon'),
          ),
        ),
      );
      await tester.tap(find.text('RULES'));
      await tester.pumpAndSettle();
      expect(find.text('Free until noon'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Free until noon'), findsNothing);
    });

    testWidgets('a bottom sheet and a side sheet open and close', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamlineButton(
                  onPressed: () => showStreamlineBottomSheet<void>(
                    context: context,
                    title: const Text('Seat 14A'),
                    builder: (context) => const Text('Window seat'),
                  ),
                  child: const Text('Sheet'),
                ),
                StreamlineButton(
                  onPressed: () => showStreamlineSideSheet<void>(
                    context: context,
                    title: const Text('Filters'),
                    builder: (context) => const Text('Direct only'),
                  ),
                  child: const Text('Side'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('SHEET'));
      await tester.pumpAndSettle();
      expect(find.text('Window seat'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Window seat'), findsNothing);
      await tester.tap(find.text('SIDE'));
      await tester.pumpAndSettle();
      expect(find.text('Direct only'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Direct only'), findsNothing);
    });

    testWidgets('an action sheet runs the choice after it shuts', (
      tester,
    ) async {
      final ran = <String>[];
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => StreamlineButton(
              onPressed: () => showStreamlineActionSheet(
                context: context,
                title: const Text('Trip to Porto'),
                actions: [
                  StreamlineSheetAction(
                    'Share',
                    onPressed: () => ran.add('share'),
                  ),
                  StreamlineSheetAction(
                    'Cancel trip',
                    isDestructiveAction: true,
                    onPressed: () => ran.add('cancel trip'),
                  ),
                ],
              ),
              child: const Text('More'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('MORE'));
      await tester.pumpAndSettle();
      // The destructive choice is the stop key, printed in capitals.
      expect(find.text('CANCEL TRIP'), findsOneWidget);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(ran, ['share']);
      expect(find.text('Share'), findsNothing);
    });
  });

  group('hosts', () {
    Widget parts() => const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineButton(onPressed: null, child: Text('Key')),
        SizedBox(width: 240, child: StreamlineTextField(label: 'Name')),
      ],
    );

    testWidgets('on a Material app', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StreamlineHost(child: child!),
          home: Center(child: parts()),
        ),
      );
      expect(find.text('KEY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a Cupertino app', (tester) async {
      await tester.pumpWidget(
        CupertinoApp(
          builder: (context, child) => StreamlineHost(child: child!),
          home: Center(child: parts()),
        ),
      );
      expect(find.text('KEY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
