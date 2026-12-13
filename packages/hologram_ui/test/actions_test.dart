// The action parts: joined keys, toggles, the segmented well, the split
// key, the link, key caps and the toolbar.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

const _marks = [
  HologramToggleOption(value: 'b', label: 'Bold'),
  HologramToggleOption(value: 'i', label: 'Italic'),
  HologramToggleOption(value: 'u', label: 'Under'),
];

void main() {
  setUpAll(loadSora);

  group('button group', () {
    testWidgets('each key presses; one turned off does not', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(
          HologramButtonGroup(
            semanticLabel: 'Clipboard',
            items: [
              HologramButtonGroupItem(
                label: 'Copy',
                onPressed: () => log.add('c'),
              ),
              const HologramButtonGroupItem(label: 'Paste', onPressed: null),
              HologramButtonGroupItem(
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
          HologramButtonGroup(
            iconsOnly: true,
            items: [
              HologramButtonGroupItem(
                label: 'Edit',
                icon: const ExcludeSemantics(child: Text('◇')),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Edit'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
    });
  });

  group('toggle group', () {
    testWidgets('any number latch on and off', (tester) async {
      var on = <String>{'b'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => HologramToggleGroup<String>(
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
            builder: (context, set) => HologramToggleGroup<String>(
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
      // The focused option is lit in its light, no ring.
      final lit = [
        for (final s in tester.widgetList<HologramSurface>(
          find.byType(HologramSurface),
        ))
          if (s.kind == HologramSurfaceKind.segment)
            s.states.contains(WidgetState.focused),
      ];
      expect(lit, [false, true, false]);
    });

    testWidgets('one at a time answers as radios', (tester) async {
      var on = <String>{'b'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => HologramToggleGroup<String>(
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
            builder: (context, set) => HologramToggleGroup<String>(
              options: const [
                HologramToggleOption(value: 'a', label: 'A'),
                HologramToggleOption(value: 'b', label: 'B', enabled: false),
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
        HologramSegmented<String>(
          options: const [
            HologramToggleOption(value: 'day', label: 'Day'),
            HologramToggleOption(value: 'week', label: 'Week'),
            HologramToggleOption(value: 'month', label: 'Month'),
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
          direction: TextDirection.rtl,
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
  });

  group('split button', () {
    testWidgets('the main half acts; the arrow half unrolls the menu', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(
          HologramSplitButton(
            label: 'Save',
            onPressed: () => log.add('save'),
            menuLabel: 'More ways to save',
            actions: [
              HologramSplitAction(
                label: 'Save a copy',
                onPressed: () => log.add('copy'),
              ),
              const HologramSplitAction(label: 'Export', onPressed: null),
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
          HologramSplitButton.primary(
            label: 'Publish',
            onPressed: () {},
            actions: [HologramSplitAction(label: 'Schedule', onPressed: () {})],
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

    testWidgets('the menu settles within a blink under Reduce Motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          reduce: true,
          HologramSplitButton(
            label: 'Save',
            onPressed: () {},
            menuLabel: 'More',
            actions: [
              HologramSplitAction(label: 'Save a copy', onPressed: () {}),
            ],
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      // Under Reduce Motion the panel is whole within 200 ms.
      expect(find.text('Save a copy'), findsOneWidget);
      final panel = tester.widget<HologramSurface>(
        find.ancestor(
          of: find.text('Save a copy'),
          matching: find.byWidgetPredicate(
            (w) => w is HologramSurface && w.kind == HologramSurfaceKind.float,
          ),
        ),
      );
      expect(panel.build?.value ?? 1, closeTo(1, 0.01));
    });
  });

  group('kbd', () {
    testWidgets('names its key', (tester) async {
      await tester.pumpWidget(
        host(const HologramKbd('Esc', semanticLabel: 'Escape')),
      );
      expect(find.bySemanticsLabel('Escape'), findsOneWidget);
    });

    testWidgets('writes a shortcut as the platform does', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => HologramKbd.shortcut(
              context,
              const SingleActivator(LogicalKeyboardKey.keyK, control: true),
            ),
          ),
        ),
      );
      expect(find.byType(HologramKbd), findsNWidgets(2));
      expect(find.text('K'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });

  group('toolbar', () {
    Widget bar({double? width, RawToolbarOverflowBuilder? overflow}) =>
        SizedBox(
          width: width,
          child: HologramToolbar(
            semanticLabel: 'Commands',
            overflowBuilder: overflow,
            children: [
              for (final name in ['Edit', 'Save', 'Flag', 'Delete'])
                HologramIconButton(
                  icon: const ExcludeSemantics(child: Text('◇')),
                  semanticLabel: name,
                  onPressed: name == 'Save' ? null : () {},
                ),
              HologramButton(onPressed: () {}, child: const Text('After')),
            ],
          ),
        );

    String? focused() => FocusManager.instance.primaryFocus?.context == null
        ? null
        : focusedName(FocusManager.instance.primaryFocus!);

    testWidgets('one tab stop; arrows move and pass a control turned off', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bar(),
              HologramButton(onPressed: () {}, child: const Text('Outside')),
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
      await tester.pumpWidget(host(direction: TextDirection.rtl, bar()));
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
              return HologramIconButton(
                icon: const ExcludeSemantics(child: Text('◇')),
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
    if (w is HologramIconButton) found = w.semanticLabel;
    if (w is Text) found = w.data;
    if (found == null) e.visitChildren(visit);
  }

  Element? host;
  node.context!.visitAncestorElements((e) {
    if (e.widget is HologramIconButton || e.widget is HologramButton) {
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
    if (w is HologramIconButton) return w.semanticLabel;
    h.visitChildren(visit);
  }
  return found;
}
