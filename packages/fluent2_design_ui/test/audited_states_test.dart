// What the audit of 5.0.0 found: a table's rows, a calendar's days and a
// page's numbers that did not answer the pointer on the page, the arrow over
// parts out of use where Fluent shows not-allowed, and a switch whose thumb
// turned before its track.
import 'dart:ui' show Tristate;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 800);
  addTearDown(tester.view.reset);
  // A desktop, where a pointer's highlights show from the first frame.
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      Fluent2App(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 420, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [read] draws with the pointer resting on [part], then with a press
/// held on it, that it did not draw before, and the press past the pointer.
Future<(PaintChange, PaintChange, PaintChange)> _touched(
  WidgetTester tester,
  Finder part, {
  Finder? read,
  Offset? at,
}) async {
  final seen = read ?? part;
  final where = at ?? tester.getCenter(part);
  final rest = await paintOf(tester, seen);
  final pointer = await mouse(tester);
  await pointer.moveTo(where);
  await tester.pumpAndSettle();
  final under = await paintOf(tester, seen);
  await pointer.down(where);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final held = await paintOf(tester, seen);
  // Away before letting go: nothing is chosen.
  await pointer.moveTo(const Offset(790, 790));
  await pointer.up();
  await tester.pumpAndSettle();
  return (under.since(rest), held.since(rest), held.since(under));
}

Future<MouseCursor> _cursorOver(
  WidgetTester tester,
  TestGesture pointer,
  Finder part,
) async {
  await pointer.moveTo(tester.getCenter(part));
  await tester.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
}

Widget _table() => Fluent2Table(
  columns: const [
    Fluent2TableColumn('Title', sortable: true),
    Fluent2TableColumn('Pages'),
  ],
  rows: const [
    Fluent2TableRow(cells: [Fluent2TableCell('Ink'), Fluent2TableCell('12')]),
    Fluent2TableRow(cells: [Fluent2TableCell('Paper'), Fluent2TableCell('4')]),
  ],
  selected: const {},
  onSelectionChanged: (_) {},
  onSort: (_) {},
);

Widget _calendar() => Fluent2Calendar(
  value: DateTime(2026, 11, 12),
  today: DateTime(2026, 11, 20),
  onChanged: (_) {},
);

/// The fill of the day numbered [label] as it stands on a card: its disc's
/// colour over white.
Color _discOf(WidgetTester tester, String label) {
  final disc = tester.widget<Container>(
    find.ancestor(of: find.text(label), matching: find.byType(Container)).first,
  );
  return Color.alphaBlend(
    (disc.decoration! as BoxDecoration).color!,
    const Color(0xFFFFFFFF),
  );
}

/// [token] to the nearest of a screen's 256 steps.
Matcher _is(Color token) => isA<Color>().having(
  (c) => (c.toARGB32() - token.toARGB32()).abs() & 0xFEFEFE,
  'steps from ${token.toARGB32().toRadixString(16)}',
  0,
);

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets("a table's row answers the pointer and a press ($by)", (
      tester,
    ) async {
      await _show(tester, _table(), brightness: brightness);
      final (under, held, past) = await _touched(tester, find.text('Ink'));
      expect(under.missing, isFalse, reason: 'pointer: $under');
      expect(held.missing, isFalse, reason: 'press: $held');
      expect(past.missing, isFalse, reason: 'press past the pointer: $past');
    });

    testWidgets("a table's row is under the pointer on its select cell too "
        '($by)', (tester) async {
      await _show(tester, _table(), brightness: brightness);
      // The row's name, clear of the cell the pointer rests on.
      final name = find.text('Ink');
      final (under, _, _) = await _touched(
        tester,
        name,
        read: name,
        // The select cell: at the row's start, level with its name.
        at: Offset(
          tester.getTopLeft(find.byType(Fluent2Table)).dx + 16,
          tester.getCenter(name).dy,
        ),
      );
      expect(under.missing, isFalse, reason: 'pointer: $under');
    });

    testWidgets("a page's number answers the pointer ($by)", (tester) async {
      await _show(
        tester,
        Fluent2Pagination(page: 1, pages: 5, onChanged: (_) {}),
        brightness: brightness,
      );
      final (under, held, past) = await _touched(tester, find.text('2'));
      expect(under.missing, isFalse, reason: 'pointer: $under');
      expect(held.missing, isFalse, reason: 'press: $held');
      expect(past.missing, isFalse, reason: 'press past the pointer: $past');
    });

    testWidgets("the page's own number answers the pointer too ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        Fluent2Pagination(page: 1, pages: 5, onChanged: (_) {}),
        brightness: brightness,
      );
      final (under, _, _) = await _touched(tester, find.text('1'));
      expect(under.missing, isFalse, reason: 'pointer: $under');
    });

    testWidgets("a calendar's day takes Fluent's tints under the pointer and "
        'a press ($by)', (tester) async {
      await _show(tester, _calendar(), brightness: brightness);
      final colors = tester.element(find.text('18')).fluent2Theme.colors;
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(find.text('18')));
      await tester.pumpAndSettle();
      expect(_discOf(tester, '18'), _is(colors.brandBackgroundInvertedHover));
      await pointer.down(tester.getCenter(find.text('18')));
      await tester.pump();
      expect(_discOf(tester, '18'), _is(colors.brandBackgroundInvertedPressed));
      await pointer.moveTo(const Offset(790, 790));
      await pointer.up();
      await tester.pumpAndSettle();
      // The chosen day a step deeper than the day under the pointer.
      expect(
        _discOf(tester, '12'),
        _is(colors.brandBackgroundInvertedSelected),
      );
      expect(
        colors.brandBackgroundInvertedSelected,
        isNot(colors.brandBackgroundInvertedHover),
      );
    });

    testWidgets("a calendar's day under the pointer is seen ($by)", (
      tester,
    ) async {
      await _show(tester, _calendar(), brightness: brightness);
      final (under, held, past) = await _touched(tester, find.text('18'));
      expect(under.missing, isFalse, reason: 'pointer: $under');
      expect(held.missing, isFalse, reason: 'press: $held');
      expect(past.missing, isFalse, reason: 'press past the pointer: $past');
    });

    testWidgets("a date range's day under the pointer is seen ($by)", (
      tester,
    ) async {
      final range = RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        initialMonth: DateTime(2026, 11),
        mode: RawCalendarMode.range,
      );
      addTearDown(range.dispose);
      await _show(
        tester,
        Fluent2DateRangePicker(controller: range, months: 1),
        brightness: brightness,
      );
      final (under, held, _) = await _touched(tester, find.text('18'));
      expect(under.missing, isFalse, reason: 'pointer: $under');
      expect(held.missing, isFalse, reason: 'press: $held');
    });
  }

  testWidgets("a table's row under the pointer reads the same from the right", (
    tester,
  ) async {
    await _show(tester, _table(), direction: TextDirection.rtl);
    final (under, held, _) = await _touched(tester, find.text('Ink'));
    expect(under.missing, isFalse, reason: 'pointer: $under');
    expect(held.missing, isFalse, reason: 'press: $held');
  });

  testWidgets('a button, a field, a tab and a page number out of use show '
      'not-allowed', (tester) async {
    await _show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Fluent2Button(onPressed: null, child: Text('Reset')),
          const Fluent2TextField(value: 'Kai', semanticLabel: 'Name'),
          const Fluent2TabList(
            tabs: [Text('Files'), Text('Shared')],
            selectedIndex: 0,
            onChanged: null,
          ),
          const Fluent2Pagination(page: 1, pages: 3),
          Fluent2Button(onPressed: () {}, child: const Text('Save')),
          const Fluent2Checkbox(
            value: false,
            semanticLabel: 'Off',
            onChanged: null,
          ),
        ],
      ),
    );
    const no = SystemMouseCursors.forbidden;
    final pointer = await mouse(tester);
    expect(await _cursorOver(tester, pointer, find.text('Reset')), no);
    expect(
      await _cursorOver(tester, pointer, find.byType(Fluent2TextField)),
      no,
    );
    expect(await _cursorOver(tester, pointer, find.text('Shared').first), no);
    expect(await _cursorOver(tester, pointer, find.text('2').first), no);
    // In use, the hand; a checkbox out of use keeps the arrow, as Fluent's.
    expect(
      await _cursorOver(tester, pointer, find.text('Save')),
      SystemMouseCursors.click,
    );
    expect(
      await _cursorOver(tester, pointer, find.byType(Fluent2Checkbox)),
      isNot(no),
    );
  });

  testWidgets("a switch's thumb turns with its track", (tester) async {
    var on = false;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Fluent2Switch(
          value: on,
          semanticLabel: 'Reminders',
          onChanged: (v) => setState(() => on = v),
        ),
      ),
    );
    Color thumb() {
      final box = tester
          .renderObjectList<RenderDecoratedBox>(
            find.descendant(
              of: find.byType(Fluent2Switch),
              matching: find.byType(DecoratedBox),
            ),
          )
          .last;
      return (box.decoration as BoxDecoration).color!;
    }

    final off = thumb();
    await tester.tap(find.byType(Fluent2Switch));
    await tester.pump();
    // A third of the way: neither the thumb it was nor the one it will be.
    await tester.pump(const Duration(milliseconds: 60));
    final between = thumb();
    await tester.pumpAndSettle();
    final done = thumb();
    expect(done, isNot(off));
    expect(between, isNot(off));
    expect(between, isNot(done));
  });

  testWidgets('a slider shows its ring to the keys', (tester) async {
    await _show(
      tester,
      Fluent2Slider(value: 40, onChanged: (_) {}, semanticLabel: 'Volume'),
    );
    final slider = find.byType(Fluent2Slider);
    final rest = await paintOf(tester, slider);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final keyed = (await paintOf(tester, slider)).since(rest);
    expect(keyed.drawn, isTrue, reason: '$keyed');
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          Fluent2ReorderableListView<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            shrinkWrap: true,
            itemBuilder: (context, stop) => Text(stop),
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(Fluent2ReorderableListView<String>);
        final rest = await paintOf(tester, list);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, list)).since(rest);
        // The grip is a small part of the list: its mark, not a share of it.
        expect(keyed.over24, greaterThan(40), reason: '$keyed');
      },
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets("a resizable's divider shows the keys (${brightness.name})", (
      tester,
    ) async {
      await _show(
        tester,
        const SizedBox(
          height: 160,
          child: Fluent2Resizable(
            first: SizedBox.expand(),
            second: SizedBox.expand(),
          ),
        ),
        brightness: brightness,
      );
      final part = find.byType(Fluent2Resizable);
      final rest = await paintOf(tester, part);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, part)).since(rest);
      expect(keyed.over24, greaterThan(40), reason: '$keyed');
    });
  }
  testWidgets('a slider says it takes the focus, and takes it from its node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _show(
      tester,
      Fluent2Slider(value: 40, onChanged: (_) {}, semanticLabel: 'Volume'),
    );
    final node = tester.getSemantics(find.byType(Fluent2Slider));
    // The node as a screen reader and the browser get it: merged.
    final said = node.getSemanticsData();
    expect(said.flagsCollection.isFocused, Tristate.isFalse);
    expect(said.hasAction(SemanticsAction.focus), isTrue);
    // What the browser's Tab on the node's element sends.
    tester.platformDispatcher.onSemanticsActionEvent!(
      SemanticsActionEvent(
        type: SemanticsAction.focus,
        nodeId: node.id,
        viewId: tester.view.viewId,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .getSemantics(find.byType(Fluent2Slider))
          .getSemanticsData()
          .flagsCollection
          .isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });
}
