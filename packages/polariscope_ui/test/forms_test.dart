import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';

import 'support.dart';

void main() {
  group('groups', () {
    testWidgets('a button group presses its keys, by touch and by keys', (
      tester,
    ) async {
      final hits = <String>[];
      await tester.pumpWidget(
        host(
          PolariscopeButtonGroup(
            semanticLabel: 'Clipboard',
            items: [
              PolariscopeButtonGroupItem(
                label: 'Copy',
                onPressed: () => hits.add('copy'),
              ),
              PolariscopeButtonGroupItem(
                label: 'Paste',
                onPressed: () => hits.add('paste'),
              ),
              const PolariscopeButtonGroupItem(label: 'Clear', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(hits, ['paste']);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(hits, ['paste', 'copy']);
      expect(
        tester.getSemantics(find.text('Clear')),
        isSemantics(isButton: true, isEnabled: false),
      );
    });

    testWidgets('icon-only keys are heard by their labels', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeButtonGroup(
            iconsOnly: true,
            items: [
              PolariscopeButtonGroupItem(
                label: 'Up',
                icon: const PolariscopeIcon(PolariscopeIcons.arrowUp),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Up'), findsOneWidget);
    });

    testWidgets('a toggle group toggles any number, or one', (tester) async {
      var on = <String>{'b'};
      var one = <String>{'l'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PolariscopeToggleGroup<String>(
                  options: const [
                    PolariscopeToggleOption(value: 'b', label: 'Bold'),
                    PolariscopeToggleOption(value: 'i', label: 'Italic'),
                  ],
                  selected: on,
                  onSelectionChanged: (s) => set(() => on = s),
                ),
                PolariscopeToggleGroup<String>(
                  multiSelectionEnabled: false,
                  emptySelectionAllowed: false,
                  options: const [
                    PolariscopeToggleOption(value: 'l', label: 'Left'),
                    PolariscopeToggleOption(value: 'r', label: 'Right'),
                  ],
                  selected: one,
                  onSelectionChanged: (s) => set(() => one = s),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Italic'));
      await tester.pumpAndSettle();
      expect(on, {'b', 'i'});
      await tester.tap(find.text('Bold'));
      await tester.pumpAndSettle();
      expect(on, {'i'});
      await tester.tap(find.text('Right'));
      await tester.pumpAndSettle();
      expect(one, {'r'});
      expect(
        tester.getSemantics(find.text('Italic')),
        isSemantics(isSelected: true, isButton: true),
      );
    });

    testWidgets('a split button with an icon keeps its words at 200%', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          textScale: 2,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PolariscopeSplitButton(
              label: 'Export',
              icon: const PolariscopeIcon(PolariscopeIcons.upload),
              onPressed: () {},
              actions: const [],
            ),
          ),
        ),
      );
      final words = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(PolariscopeSplitButton),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == 'Export',
          ),
        ),
      );
      expect(words.didExceedMaxLines, isFalse);
    });

    testWidgets('a toggle group too wide for its box scrolls, words whole', (
      tester,
    ) async {
      var days = {'Mon'};
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 240,
            child: StatefulBuilder(
              builder: (context, setState) => PolariscopeToggleGroup<String>(
                semanticLabel: 'Days',
                options: [
                  for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'])
                    PolariscopeToggleOption(value: d, label: d),
                ],
                selected: days,
                onSelectionChanged: (s) => setState(() => days = s),
              ),
            ),
          ),
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']) {
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(d), matching: find.byType(RichText)),
        );
        expect(text.didExceedMaxLines, isFalse, reason: d);
      }
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fri'));
      await tester.pumpAndSettle();
      expect(days, {'Mon', 'Fri'});
    });

    testWidgets('a split button runs its action and opens its menu', (
      tester,
    ) async {
      final hits = <String>[];
      await tester.pumpWidget(
        host(
          PolariscopeSplitButton.primary(
            label: 'Save',
            onPressed: () => hits.add('save'),
            menuLabel: 'More saves',
            actions: [
              PolariscopeSplitAction(
                label: 'Save as copy',
                onPressed: () => hits.add('copy'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(hits, ['save']);
      await tester.tap(find.bySemanticsLabel('More saves'));
      await tester.pumpAndSettle();
      expect(find.text('Save as copy'), findsOneWidget);
      await tester.tap(find.text('Save as copy'));
      await tester.pumpAndSettle();
      expect(hits, ['save', 'copy']);
      expect(find.text('Save as copy'), findsNothing);
    });

    testWidgets('a link presses and is heard as a link', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(PolariscopeLink(onPressed: () => n++, child: const Text('Terms'))),
      );
      await tester.tap(find.text('Terms'));
      await tester.pumpAndSettle();
      expect(n, 1);
      expect(
        tester.getSemantics(find.text('Terms')),
        isSemantics(isLink: true, label: 'Terms'),
      );
    });

    testWidgets('a checkbox group checks its options and all of them', (
      tester,
    ) async {
      var on = <String>{'Mail'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeCheckboxGroup<String>(
              legendText: 'Remind me by',
              options: const ['Mail', 'Text'],
              labelOf: (v) => v,
              value: on,
              selectAllLabel: 'All',
              onChanged: (v) => set(() => on = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Text'));
      await tester.pumpAndSettle();
      expect(on, {'Mail', 'Text'});
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(on, isEmpty);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(on, {'Mail', 'Text'});
    });

    testWidgets('a radio group chooses by tap and arrows, one Tab stop', (
      tester,
    ) async {
      var v = '5';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PolariscopeRadioGroup<String>(
                  legendText: 'Round to',
                  options: const ['5', '15', '30'],
                  labelOf: (o) => '$o min',
                  isEnabled: (o) => o != '30',
                  groupValue: v,
                  onChanged: (o) => set(() => v = o),
                ),
                PolariscopeButton(onPressed: () {}, child: const Text('Next')),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('15 min'));
      await tester.pumpAndSettle();
      expect(v, '15');
      await tester.tap(find.text('30 min'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(v, '15');
      // Tab lands on the chosen radio; the arrows move the choice.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(v, '5');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Next')),
        isSemantics(isFocused: true, isButton: true),
      );
    });
  });

  group('entries', () {
    testWidgets('a search field clears with its key', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeSearchField(
              hintText: 'Search tasks',
              onChanged: log.add,
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Clear'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'invoice');
      await tester.pumpAndSettle();
      expect(log.last, 'invoice');
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(log.last, '');
      expect(find.text('invoice'), findsNothing);
    });

    testWidgets('a password field hides until shown', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: PolariscopePasswordField(label: 'Password'),
          ),
        ),
      );
      EditableText field() =>
          tester.widget<EditableText>(find.byType(EditableText));
      expect(field().obscureText, isTrue);
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pumpAndSettle();
      expect(field().obscureText, isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    });

    testWidgets('a combobox filters and chooses', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: PolariscopeCombobox<String>(
              label: 'Client',
              options: const ['Northwind', 'Open studio', 'Lumen labs'],
              displayStringForOption: (c) => c,
              onSelected: (c) => chosen = c,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'lu');
      await tester.pumpAndSettle();
      expect(find.text('Lumen labs'), findsOneWidget);
      expect(find.text('Northwind'), findsNothing);
      await tester.tap(find.text('Lumen labs'));
      await tester.pumpAndSettle();
      expect(chosen, 'Lumen labs');
    });
  });

  group('more inputs', () {
    testWidgets('a number field steps by keys, arrows and typing', (
      tester,
    ) async {
      double? v = 2;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeNumberField(
                label: 'Hours',
                value: v,
                min: 0,
                max: 3,
                onChanged: (x) => set(() => v = x),
              ),
            ),
          ),
        ),
      );
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is PolariscopeIcon && w.icon == PolariscopeIcons.plus,
        ),
      );
      await tester.pumpAndSettle();
      expect(v, 3);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is PolariscopeIcon && w.icon == PolariscopeIcons.plus,
        ),
      );
      await tester.pumpAndSettle();
      expect(v, 3);
      await tester.tap(find.byType(EditableText));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(v, 2);
      await tester.enterText(find.byType(EditableText), '1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(v, 1);
    });

    testWidgets('a code field fills and completes', (tester) async {
      String? done;
      await tester.pumpWidget(
        host(
          PolariscopeOtpField(
            label: 'Code',
            length: 4,
            onCompleted: (c) => done = c,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '4821');
      await tester.pumpAndSettle();
      expect(done, '4821');
      expect(find.text('8'), findsOneWidget);
    });

    testWidgets('a tag input takes typed and chosen tags, and drops one', (
      tester,
    ) async {
      var tags = <String>['design'];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeTagInput<String>(
                label: 'Tags',
                values: tags,
                options: const ['billing', 'research'],
                onCreate: (t) => t.trim().isEmpty ? null : t.trim(),
                onChanged: (v) => set(() => tags = v),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'urgent,');
      await tester.pumpAndSettle();
      expect(tags, ['design', 'urgent']);
      await tester.enterText(find.byType(EditableText), 'bil');
      await tester.pumpAndSettle();
      await tester.tap(find.text('billing'));
      await tester.pumpAndSettle();
      expect(tags, ['design', 'urgent', 'billing']);
      await tester.tap(
        find.descendant(
          of: find
              .ancestor(of: find.text('design'), matching: find.byType(Row))
              .first,
          matching: find.byWidgetPredicate(
            (w) => w is PolariscopeIcon && w.icon == PolariscopeIcons.close,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tags, ['urgent', 'billing']);
    });

    testWidgets('a file box adds and removes files', (tester) async {
      var files = <String>['brief.pdf'];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeFileUpload(
                label: 'Attachments',
                buttonLabel: 'Add files',
                files: files,
                onPressed: () => set(() => files = [...files, 'b.png']),
                onRemoved: (i) => set(() => files = [...files]..removeAt(i)),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add files'));
      await tester.pumpAndSettle();
      expect(files, ['brief.pdf', 'b.png']);
      await tester.tap(find.bySemanticsLabel(RegExp('brief.pdf')).last);
      await tester.pumpAndSettle();
      expect(files, ['b.png']);
    });

    testWidgets('a rating takes a tap and the arrows', (tester) async {
      var v = 2.0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PolariscopeRating(
              value: v,
              semanticLabel: 'Rating',
              onChanged: (x) => set(() => v = x),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PolariscopeRating));
      await tester.tapAt(Offset(box.right - 20, box.center.dy));
      await tester.pumpAndSettle();
      expect(v, 5);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(v, 4);
    });

    testWidgets('a range slider moves the nearer pin and keys the focused', (
      tester,
    ) async {
      var r = const PolariscopeRangeValues(0.2, 0.8);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: StatefulBuilder(
              builder: (context, set) => PolariscopeRangeSlider(
                values: r,
                divisions: 10,
                onChanged: (x) => set(() => r = x),
              ),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PolariscopeRangeSlider));
      await tester.tapAt(
        Offset(box.left + 16 + (box.width - 32) * 0.9, box.center.dy),
      );
      await tester.pumpAndSettle();
      expect(r.end, closeTo(0.9, 1e-9));
      expect(r.start, closeTo(0.2, 1e-9));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(r.end, closeTo(0.8, 1e-9));
    });

    testWidgets(
      'a range slider shows the press on the down, at the nearer pin',
      (tester) async {
        await tester.pumpWidget(
          host(
            SizedBox(
              width: 300,
              child: PolariscopeRangeSlider(
                values: const PolariscopeRangeValues(0.2, 0.8),
                onChanged: (_) {},
              ),
            ),
          ),
        );
        Moulding mould() => tester.widget<Moulding>(
          find.descendant(
            of: find.byType(PolariscopeRangeSlider),
            matching: find.byType(Moulding),
          ),
        );
        expect(mould().pressed, isFalse);
        final box = tester.getRect(find.byType(PolariscopeRangeSlider));
        final end = Offset(
          box.left + 16 + (box.width - 32) * 0.8,
          box.center.dy,
        );
        // Down on the end pin, not yet past the touch slop: no drag has begun.
        final g = await tester.startGesture(end + const Offset(4, 0));
        await tester.pump();
        expect(mould().pressed, isTrue);
        final at = mould().focusBox!.center;
        expect(at.dx, greaterThan(150), reason: 'the end pin, not the start');
        await g.up();
        await tester.pump();
        expect(mould().pressed, isFalse);
      },
    );
  });

  for (final (name, scale, rtl) in [
    ('200% text', 2.0, false),
    ('right to left', 1.0, true),
  ]) {
    testWidgets('the form parts lay out at $name', (tester) async {
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PolariscopeButtonGroup(
                  items: [
                    PolariscopeButtonGroupItem(label: 'Copy', onPressed: () {}),
                    PolariscopeButtonGroupItem(
                      label: 'Paste',
                      onPressed: () {},
                    ),
                  ],
                ),
                PolariscopeToggleGroup<int>(
                  options: const [
                    PolariscopeToggleOption(value: 0, label: 'Bold'),
                    PolariscopeToggleOption(value: 1, label: 'Italic'),
                  ],
                  selected: const {0},
                  onSelectionChanged: (_) {},
                ),
                PolariscopeSplitButton(
                  label: 'Export',
                  onPressed: () {},
                  actions: const [],
                ),
                PolariscopeLink(onPressed: () {}, child: const Text('Terms')),
                const PolariscopeSearchField(hintText: 'Search'),
                const PolariscopePasswordField(label: 'Password'),
                PolariscopeCheckboxGroup<int>(
                  legendText: 'Remind me by',
                  options: const [0, 1],
                  labelOf: (v) => 'Channel $v',
                  value: const {0},
                  errorText: 'Choose one more.',
                  onChanged: (_) {},
                ),
                PolariscopeRadioGroup<int>(
                  legendText: 'Week starts',
                  direction: Axis.horizontal,
                  options: const [0, 1],
                  labelOf: (v) => v == 0 ? 'Monday' : 'Sunday',
                  groupValue: 0,
                  onChanged: (_) {},
                ),
                PolariscopeCombobox<String>(
                  label: 'Client',
                  options: const ['Northwind'],
                  displayStringForOption: (c) => c,
                  onSelected: (_) {},
                ),
                PolariscopeNumberField(
                  label: 'Hours',
                  value: 7.5,
                  errorText: 'Too many',
                  onChanged: (_) {},
                ),
                const PolariscopeOtpField(label: 'Code', errorText: 'Expired'),
                PolariscopeTagInput<String>(
                  label: 'Tags',
                  values: const ['design', 'research and review'],
                  onChanged: (_) {},
                ),
                PolariscopeFileUpload(
                  label: 'Files',
                  message: 'PDF or PNG, up to 10 MB',
                  buttonLabel: 'Add files',
                  files: const ['a-very-long-file-name-for-the-receipt.pdf'],
                  onPressed: () {},
                  onRemoved: (_) {},
                ),
                PolariscopeRating(value: 3, onChanged: (_) {}),
                PolariscopeRangeSlider(
                  values: const PolariscopeRangeValues(0.2, 0.6),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
          textScale: scale,
          rtl: rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
