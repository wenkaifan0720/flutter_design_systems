// The action parts: joined keys, toggles, the segmented well, the split
// key, the link, key caps and the toolbar.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

const _marks = [
  PixelToggleOption(value: 'b', label: 'Bold'),
  PixelToggleOption(value: 'i', label: 'Italic'),
  PixelToggleOption(value: 'u', label: 'Under'),
];

void main() {
  setUpAll(pixelLoadFonts);

  group('button group', () {
    testWidgets('each key presses; one turned off does not', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(
          PixelButtonGroup(
            semanticLabel: 'Clipboard',
            items: [
              PixelButtonGroupItem(
                label: 'Copy',
                onPressed: () => log.add('c'),
              ),
              const PixelButtonGroupItem(label: 'Paste', onPressed: null),
              PixelButtonGroupItem(
                label: 'Share',
                onPressed: () => log.add('s'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Copy'));
      await tester.tap(find.text('Paste'));
      await tester.tap(find.text('Share'));
      expect(log, ['c', 's']);
      expect(
        tester.getSemantics(find.text('Copy')),
        isSemantics(isButton: true, isEnabled: true, label: 'Copy'),
      );
      expect(
        tester.getSemantics(find.text('Paste')),
        isSemantics(isButton: true, isEnabled: false, label: 'Paste'),
      );
    });

    testWidgets('icons alone keep their names for a screen reader', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PixelButtonGroup(
            iconsOnly: true,
            items: [
              PixelButtonGroupItem(
                label: 'Edit',
                icon: const PixelIcon(PixelIcons.edit),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Edit'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
    });

    testWidgets('the keys touch, and mirror right to left', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            PixelButtonGroup(
              items: [
                PixelButtonGroupItem(label: 'One', onPressed: () {}),
                PixelButtonGroupItem(label: 'Two', onPressed: () {}),
              ],
            ),
          ),
        );
        final one = tester.getRect(find.byType(RawButton).first);
        final two = tester.getRect(find.byType(RawButton).last);
        if (rtl) {
          expect(two.right, one.left);
        } else {
          expect(one.right, two.left);
        }
      }
    });

    testWidgets('sits on whole art pixels at every density, at 200% too', (
      tester,
    ) async {
      for (final dpr in dprs) {
        for (final scale in [1.0, 2.0]) {
          setView(tester, dpr);
          await tester.pumpWidget(
            host(
              textScale: scale,
              PixelButtonGroup(
                items: [
                  PixelButtonGroupItem(label: 'Copy', onPressed: () {}),
                  PixelButtonGroupItem(label: 'Share', onPressed: () {}),
                ],
              ),
            ),
          );
          expectWholeArt(tester, find.byType(PixelButtonGroup), dpr);
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('toggle group', () {
    testWidgets('any number latch on and off', (tester) async {
      var on = <String>{'b'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PixelToggleGroup<String>(
              options: _marks,
              selected: on,
              semanticLabel: 'Marks',
              onSelectionChanged: (next) => set(() => on = next),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Italic'));
      await tester.pump();
      expect(on, {'b', 'i'});
      await tester.tap(find.text('Bold'));
      await tester.pump();
      expect(on, {'i'});
      expect(
        tester.getSemantics(find.bySemanticsLabel('Italic')),
        isSemantics(isButton: true, isSelected: true),
      );
    });

    testWidgets('one tab stop; arrows move, Space toggles', (tester) async {
      var on = <String>{};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PixelToggleGroup<String>(
              options: _marks,
              selected: on,
              onSelectionChanged: (next) => set(() => on = next),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(on, {'i'});
      // The focused key shows the brackets, no ring.
      final marks = tester
          .widgetList<PixelFocusMark>(find.byType(PixelFocusMark))
          .toList();
      expect([for (final m in marks) m.shown], [false, true, false]);
    });

    testWidgets('one at a time answers as radios', (tester) async {
      var on = <String>{'b'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PixelToggleGroup<String>(
              options: _marks,
              selected: on,
              multiSelectionEnabled: false,
              emptySelectionAllowed: false,
              onSelectionChanged: (next) => set(() => on = next),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Under'));
      await tester.pump();
      expect(on, {'u'});
      await tester.tap(find.text('Under'));
      await tester.pump();
      expect(on, {'u'});
      expect(
        tester.getSemantics(find.bySemanticsLabel('Under')),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
    });

    testWidgets('an option turned off is passed over', (tester) async {
      var on = <String>{};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => PixelToggleGroup<String>(
              options: const [
                PixelToggleOption(value: 'a', label: 'A'),
                PixelToggleOption(value: 'b', label: 'B', enabled: false),
              ],
              selected: on,
              onSelectionChanged: (next) => set(() => on = next),
            ),
          ),
        ),
      );
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(on, isEmpty);
    });
  });

  group('segmented', () {
    Widget segmented(ValueChanged<String> onChanged, String value) =>
        PixelSegmentedButton<String>(
          options: const [
            PixelToggleOption(value: 'day', label: 'Day'),
            PixelToggleOption(value: 'week', label: 'Week'),
            PixelToggleOption(value: 'month', label: 'Month'),
          ],
          value: value,
          semanticLabel: 'Span',
          onChanged: onChanged,
        );

    testWidgets('a tap chooses; the arrows move the choice', (tester) async {
      var value = 'day';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) =>
                segmented((v) => set(() => value = v), value),
          ),
        ),
      );
      await tester.tap(find.text('Month'));
      await tester.pump();
      expect(value, 'month');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, 'week');
    });

    testWidgets('right to left, the arrows mirror', (tester) async {
      var value = 'week';
      await tester.pumpWidget(
        host(
          rtl: true,
          StatefulBuilder(
            builder: (context, set) =>
                segmented((v) => set(() => value = v), value),
          ),
        ),
      );
      expect(
        tester.getCenter(find.text('Day')).dx,
        greaterThan(tester.getCenter(find.text('Month')).dx),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, 'month');
    });

    testWidgets('on whole art pixels at every density and at 200%', (
      tester,
    ) async {
      for (final dpr in dprs) {
        for (final scale in [1.0, 2.0]) {
          setView(tester, dpr);
          await tester.pumpWidget(
            host(textScale: scale, segmented((_) {}, 'week')),
          );
          expectWholeArt(
            tester,
            find.byType(PixelSegmentedButton<String>),
            dpr,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });

  group('split button', () {
    testWidgets('the main half acts; the arrow half unrolls the menu', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(
          PixelSplitButton(
            label: 'Save',
            onPressed: () => log.add('save'),
            menuLabel: 'More ways to save',
            actions: [
              PixelSplitAction(
                label: 'Save a copy',
                onPressed: () => log.add('copy'),
              ),
              const PixelSplitAction(label: 'Export', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      expect(log, ['save']);
      expect(find.text('Save a copy'), findsNothing);
      await tester.tap(find.bySemanticsLabel('More ways to save'));
      await tester.pumpAndSettle();
      expect(find.text('Save a copy'), findsOneWidget);
      await tester.tap(find.text('Save a copy'));
      await tester.pumpAndSettle();
      expect(log, ['save', 'copy']);
      expect(find.text('Save a copy'), findsNothing);
    });

    testWidgets('Down opens the menu and Escape closes it', (tester) async {
      await tester.pumpWidget(
        host(
          PixelSplitButton.primary(
            label: 'Publish',
            onPressed: () {},
            actions: [PixelSplitAction(label: 'Schedule', onPressed: () {})],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Schedule'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Schedule'), findsNothing);
    });

    testWidgets('the menu lands at once under Reduce Motion', (tester) async {
      await tester.pumpWidget(
        host(
          reduce: true,
          PixelSplitButton(
            label: 'Save',
            onPressed: () {},
            menuLabel: 'More',
            actions: [PixelSplitAction(label: 'Save a copy', onPressed: () {})],
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pump();
      await tester.pump();
      final reveal = tester.widget<PixelReveal>(find.byType(PixelReveal));
      expect(reveal.fraction, 1);
    });
  });

  group('link', () {
    testWidgets('is a link to a screen reader and presses', (tester) async {
      var n = 0;
      await tester.pumpWidget(
        host(PixelLink(const Text('Open the guide'), onPressed: () => n++)),
      );
      await tester.tap(find.text('Open the guide'));
      expect(n, 1);
      expect(
        tester.getSemantics(find.text('Open the guide')),
        isSemantics(isLink: true, label: 'Open the guide'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(n, 2);
      expect(
        tester.widget<PixelFocusMark>(find.byType(PixelFocusMark)).shown,
        isTrue,
      );
    });

    testWidgets('turned off, it does nothing', (tester) async {
      await tester.pumpWidget(
        host(const PixelLink(Text('Open'), onPressed: null)),
      );
      await tester.tap(find.text('Open'));
      expect(
        tester.getSemantics(find.text('Open')),
        isSemantics(isEnabled: false),
      );
    });
  });

  group('kbd', () {
    testWidgets('names its key', (tester) async {
      await tester.pumpWidget(
        host(const PixelKbd('Esc', semanticLabel: 'Escape')),
      );
      expect(find.bySemanticsLabel('Escape'), findsOneWidget);
    });

    testWidgets('writes a shortcut as the platform does', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => PixelKbd.shortcut(
              context,
              const SingleActivator(LogicalKeyboardKey.keyK, control: true),
            ),
          ),
        ),
      );
      expect(find.byType(PixelKbd), findsNWidgets(2));
      expect(find.text('K'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('caps are whole art pixels at every density', (tester) async {
      for (final dpr in dprs) {
        setView(tester, dpr);
        await tester.pumpWidget(host(const PixelKbd('Shift')));
        expectWholeArt(tester, find.byType(PixelKbd), dpr);
      }
    });
  });

  group('toolbar', () {
    Widget bar({double? width, RawToolbarOverflowBuilder? overflow}) =>
        SizedBox(
          width: width,
          child: PixelToolbar(
            semanticLabel: 'Commands',
            overflowBuilder: overflow,
            children: [
              for (final name in ['Edit', 'Save', 'Flag', 'Delete'])
                PixelIconButton(
                  icon: const PixelIcon(PixelIcons.edit),
                  semanticLabel: name,
                  onPressed: name == 'Save' ? null : () {},
                ),
              PixelButton(onPressed: () {}, child: const Text('After')),
            ],
          ),
        );

    String? focused() => FocusManager.instance.primaryFocus?.context == null
        ? null
        : focusedName(FocusManager.instance.primaryFocus!);

    testWidgets('an icon button says whether it is on', (tester) async {
      for (final on in [true, false]) {
        await tester.pumpWidget(
          host(
            PixelIconButton(
              icon: const PixelIcon(PixelIcons.edit),
              semanticLabel: 'Bold',
              isSelected: on,
              onPressed: () {},
            ),
          ),
        );
        expect(
          tester.getSemantics(find.byType(PixelIconButton)),
          isSemantics(
            label: 'Bold',
            isButton: true,
            hasSelectedState: true,
            isSelected: on,
          ),
        );
      }
    });

    testWidgets('one tab stop; arrows move and pass a control turned off', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bar(),
              PixelButton(onPressed: () {}, child: const Text('Outside')),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focused(), 'Edit');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focused(), 'Flag');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(focused(), 'After');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focused(), 'Outside');
      expect(find.bySemanticsLabel('Commands'), findsOneWidget);
    });

    testWidgets('right to left, Left moves on', (tester) async {
      await tester.pumpWidget(host(rtl: true, bar()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(focused(), 'Flag');
    });

    testWidgets('controls that do not fit fold into the more key', (
      tester,
    ) async {
      List<int>? hidden;
      await tester.pumpWidget(
        host(
          bar(
            width: 150,
            overflow: (BuildContext context, List<int> h) {
              hidden = h;
              return PixelIconButton(
                icon: const PixelIcon(PixelIcons.more),
                semanticLabel: 'More',
                onPressed: () {},
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(hidden, isNotNull);
      expect(hidden, isNotEmpty);
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

// The name of the control that holds the focus: its semantics label, else
// its words.
String? focusedName(FocusNode node) {
  String? found;
  void visit(Element e) {
    if (found != null) return;
    final w = e.widget;
    if (w is PixelIconButton) found = w.semanticLabel;
    if (w is Text) found = w.data;
    if (found == null) e.visitChildren(visit);
  }

  Element? host;
  node.context!.visitAncestorElements((e) {
    if (e.widget is PixelIconButton || e.widget is PixelButton) {
      host = e;
      return false;
    }
    return true;
  });
  final h = host;
  if (h == null) {
    (node.context! as Element).visitChildren(visit);
  } else {
    final w = h.widget;
    if (w is PixelIconButton) return w.semanticLabel;
    h.visitChildren(visit);
  }
  return found;
}
