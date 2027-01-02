// What the audit of 5.0.1 found missing: the pointer and a press on a select's
// and a date's field, a day, a page's dot, a stepper and a place of the bar;
// the keys on a page's dot; a typed-in field's line; the hand on a chip's
// remove.
import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.dark,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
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
      CyberdeckApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws under a resting pointer, then under a press held on
/// it, that it did not draw before, and the press past the pointer.
Future<(PaintChange, PaintChange, PaintChange)> _touched(
  WidgetTester tester,
  Finder part,
) async {
  final rest = await paintOf(tester, part);
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part);
  await pointer.down(tester.getCenter(part));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final held = await paintOf(tester, part);
  // Away before letting go: nothing is chosen.
  await pointer.moveTo(const Offset(690, 690));
  await pointer.up();
  await tester.pumpAndSettle();
  return (under.since(rest), held.since(rest), held.since(under));
}

Widget _dots() =>
    CyberdeckPageDots(count: 3, selectedIndex: 0, onChanged: (_) {});

/// A table of two books, sorted by its one heading. The controller is the
/// test's: it is thrown away with it.
class _Table extends StatefulWidget {
  const _Table();

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _controller = RawDataTableController<String>(
    rows: const ['Piranesi', 'Ink'],
    columns: [RawDataColumn(id: 'title', label: 'Title', sortKey: (r) => r)],
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CyberdeckDataTable<String>(
    controller: _controller,
    cellBuilder: (context, row, col) => Text(row),
  );
}

Widget _tags() => CyberdeckTagInput<String>(
  labelText: 'Labels',
  options: const ['Work', 'Home'],
  values: const ['Work'],
  onChanged: (_) {},
);

/// The parts that showed nothing, each with where the pointer rests.
final _parts = <String, (Widget Function(), Finder Function())>{
  "a select's field": (
    () => CyberdeckSelect<String>(
      labelText: 'Paper size',
      value: 'A4',
      items: const [
        CyberdeckSelectItem(value: 'A4', label: Text('A4')),
        CyberdeckSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
    () => find.byType(RawTapTargetPadding),
  ),
  "a date's field": (
    () => CyberdeckDatePicker(
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      labelText: 'Due date',
      value: DateTime(2026, 11, 12),
      onChanged: (_) {},
    ),
    () => find.byType(RawTapTargetPadding),
  ),
  "a date range's field": (
    () => CyberdeckDateRangePicker(
      labelText: 'Stay',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
    ),
    () => find.byType(RawTapTargetPadding),
  ),
  'a day': (
    () => CyberdeckCalendar(
      selectedDate: DateTime(2026, 11, 12),
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (_) {},
    ),
    () => find
        .ancestor(
          of: find.text('18'),
          matching: find.byType(RawTapTargetPadding),
        )
        .first,
  ),
  "a page's dot": (_dots, () => find.byType(RawTapTargetPadding).at(1)),
  'a stepper': (
    () => CyberdeckNumberField(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
    ),
    () => find.byType(RawTapTargetPadding).last,
  ),
  "a table's row": (
    () => const _Table(),
    () => find
        .ancestor(of: find.text('Ink'), matching: find.byType(DecoratedBox))
        .first,
  ),
  'a radio': (
    () => CyberdeckRadioGroup<String>(
      semanticLabel: 'Delivery',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (name) => name,
      onChanged: (_) {},
    ),
    () => find.byType(CyberdeckRadioIndicator).last,
  ),
};

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final MapEntry(key: name, value: (build, find)) in _parts.entries) {
      testWidgets('the pointer and a press show on $name ($by)', (
        tester,
      ) async {
        await _show(tester, build(), brightness: brightness);
        final (under, held, past) = await _touched(tester, find());
        expect(under.drawn, isTrue, reason: 'pointer: $under');
        expect(held.drawn, isTrue, reason: 'press: $held');
        expect(past.missing, isFalse, reason: 'press past the pointer: $past');
      });
    }

    testWidgets('a field being typed in takes the line and the pips ($by)', (
      tester,
    ) async {
      await _show(
        tester,
        CyberdeckTextField(labelText: 'Draft title', onChanged: (_) {}),
        brightness: brightness,
      );
      final field = find.byType(CyberdeckTextField);
      final rest = await paintOf(tester, field);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, field)).since(rest);
      expect(keyed.drawn, isTrue, reason: '$keyed');
    });

    testWidgets("the keys' pips stand round a page's dot ($by)", (
      tester,
    ) async {
      await _show(tester, _dots(), brightness: brightness);
      final dot = find.byType(RawTapTargetPadding).first;
      final rest = await paintOf(tester, dot);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, dot)).since(rest);
      expect(keyed.drawn, isTrue, reason: '$keyed');
    });
  }

  testWidgets("a table's heading answers the pointer and the keys", (
    tester,
  ) async {
    await _show(tester, const _Table());
    final heading = find.ancestor(
      of: find.textContaining(RegExp('title', caseSensitive: false)),
      matching: find.byType(CyberdeckPips),
    );
    final (under, held, past) = await _touched(tester, heading.first);
    expect(under.drawn, isTrue, reason: 'pointer: $under');
    expect(held.drawn, isTrue, reason: 'press: $held');
    expect(past.missing, isFalse, reason: 'press past the pointer: $past');
    final rest = await paintOf(tester, heading.first);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final keyed = (await paintOf(tester, heading.first)).since(rest);
    expect(keyed.drawn, isTrue, reason: 'keys: $keyed');
  });

  testWidgets('a place of the bar is outlined under the pointer', (
    tester,
  ) async {
    await _show(
      tester,
      SizedBox(
        height: 280,
        child: CyberdeckScaffold(
          modeForWidth: (_) => RawNavigationMode.bar,
          destinations: const [
            CyberdeckDestination(icon: Text('h'), label: Text('Home')),
            CyberdeckDestination(icon: Text('s'), label: Text('Search')),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(),
        ),
      ),
    );
    final place = find.ancestor(
      of: find.textContaining(RegExp('search', caseSensitive: false)),
      matching: find.byType(RawTapTargetPadding),
    );
    // The place's block: its cut box, over its name.
    final block = find.descendant(
      of: place.first,
      matching: find.byType(CyberdeckSurface),
    );
    final (under, held, _) = await _touched(tester, block.first);
    expect(under.drawn, isTrue, reason: 'pointer: $under');
    expect(held.drawn, isTrue, reason: 'press: $held');
  });

  testWidgets("a select's field under the pointer reads the same from the "
      'right', (tester) async {
    await _show(
      tester,
      CyberdeckSelect<String>(
        labelText: 'Paper size',
        value: 'A4',
        items: const [CyberdeckSelectItem(value: 'A4', label: Text('A4'))],
        onChanged: (_) {},
      ),
      direction: TextDirection.rtl,
    );
    final (under, held, _) = await _touched(
      tester,
      find.byType(RawTapTargetPadding),
    );
    expect(under.drawn, isTrue, reason: 'pointer: $under');
    expect(held.drawn, isTrue, reason: 'press: $held');
  });

  testWidgets("a chip's remove shows the hand", (tester) async {
    await _show(tester, _tags());
    final pointer = await mouse(tester);
    await pointer.moveTo(tester.getCenter(find.byType(GestureDetector).last));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets("a wheel picker's band shows the keys (${brightness.name})", (
      tester,
    ) async {
      await _show(
        tester,
        CyberdeckWheelPicker(
          semanticLabel: 'Copies',
          items: const [Text('1'), Text('2'), Text('3'), Text('4'), Text('5')],
          selectedIndex: 2,
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final wheel = find.byType(CyberdeckWheelPicker);
      final rest = await paintOf(tester, wheel);
      await tab(tester);
      final keyed = (await paintOf(tester, wheel)).since(rest);
      expect(keyed.over24, greaterThan(40), reason: '$keyed');
    });

    testWidgets("a calendar's day is pipped while the grid holds the keys, "
        'not at rest (${brightness.name})', (tester) async {
      await _show(
        tester,
        CyberdeckCalendar(
          firstDate: DateTime(2026, 10),
          lastDate: DateTime(2026, 12, 31),
          selectedDate: DateTime(2026, 11, 12),
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final day = find.text('12');
      final rest = await paintOf(tester, day, around: 16);
      // The month's name and its arrows come first, then the grid: one Tab stop.
      await tab(tester, 4);
      final keyed = (await paintOf(tester, day, around: 16)).since(rest);
      expect(keyed.over24, greaterThan(20), reason: '$keyed');
    });
  }
  group('a field takes the tint under the pointer', () {
    final fields = <String, (Widget Function(), Finder Function())>{
      "a number field's number": (
        () => CyberdeckNumberField(value: 1, onChanged: (_) {}),
        () => find.descendant(
          of: find.byType(CyberdeckNumberField),
          matching: find.byType(RawTextEntryBox),
        ),
      ),
      'a field with add-ons': (
        () => const SizedBox(
          width: 280,
          child: CyberdeckInputGroup(
            hintText: 'Parcel weight',
            suffix: Text('kg'),
          ),
        ),
        () => find.byType(CyberdeckInputGroup),
      ),
      "a code's boxes": (
        () => const CyberdeckOtpField(length: 4),
        () => find
            .descendant(
              of: find.byType(CyberdeckOtpField),
              matching: find.byType(CyberdeckSurface),
            )
            .first,
      ),
    };
    for (final brightness in Brightness.values) {
      for (final MapEntry(key: name, value: (build, at)) in fields.entries) {
        testWidgets('$name (${brightness.name})', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final rest = await paintOf(tester, at());
          final pointer = await mouse(tester);
          await pointer.moveTo(tester.getCenter(at()));
          await tester.pumpAndSettle();
          final under = (await paintOf(tester, at())).since(rest);
          expect(under.missing, isFalse, reason: '$under');
        });
      }
    }
  });
  for (final brightness in Brightness.values) {
    testWidgets("a carousel's frame is pipped while the keys hold its slides "
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: CyberdeckCarousel(
            itemCount: 3,
            height: 120,
            semanticLabel: 'Rooms',
            itemBuilder: (context, index) => Center(child: Text('Room $index')),
          ),
        ),
        brightness: brightness,
      );
      final slides = find.byType(RawCarousel);
      final rest = await paintOf(tester, slides);
      // The slides are the carousel's first Tab stop: the arrows move them.
      await tab(tester);
      final keyed = (await paintOf(tester, slides)).since(rest);
      expect(keyed.over24, greaterThan(20), reason: '$keyed');
    });
  }
  for (final brightness in Brightness.values) {
    testWidgets("a reorderable row's grip is pipped while the keys hold it "
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        CyberdeckReorderableList<String>(
          items: const ['Park', 'Market'],
          labelOf: (item) => item,
          onReorder: (from, to) {},
        ),
        brightness: brightness,
      );
      final list = find.byType(CyberdeckReorderableList<String>);
      // How far down the picture the keys' mark reaches.
      int reach(StatePaint now, StatePaint rest) {
        int? first, last;
        for (var i = 0; i < now.rgba.length; i += 4) {
          var moved = 0;
          for (var k = 0; k < 3; k++) {
            final d = (now.rgba[i + k] - rest.rgba[i + k]).abs();
            if (d > moved) moved = d;
          }
          if (moved > 24) {
            final row = i ~/ 4 ~/ now.width;
            first ??= row;
            last = row;
          }
        }
        return first == null ? 0 : last! - first + 1;
      }

      final rest = await paintOf(tester, list);
      // The first Tab stop is the first row's grip. Its dots stand 18 high:
      // the pips stand outside them.
      await tab(tester);
      expect(reach(await paintOf(tester, list), rest), greaterThan(20));
    });
  }
  for (final brightness in Brightness.values) {
    testWidgets('a scroll area is pipped at its corners and lights its thumb '
        'while the keys hold it (${brightness.name})', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await _show(
        tester,
        SizedBox(
          height: 150,
          child: CyberdeckScrollArea(
            controller: scroll,
            child: ListView(
              controller: scroll,
              children: [
                for (var stop = 1; stop <= 12; stop++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Stop $stop'),
                  ),
              ],
            ),
          ),
        ),
        brightness: brightness,
      );
      final area = find.byType(CyberdeckScrollArea);
      final rest = await paintOf(tester, area);
      // The bar's track, then its thumb.
      final thumb = find
          .descendant(of: area, matching: find.byType(ColoredBox))
          .last;
      final dim = await paintOf(tester, thumb, around: 0);
      await tab(tester);
      final keyed = (await paintOf(tester, area)).since(rest);
      expect(keyed.over24, greaterThan(40), reason: '$keyed');
      final lit = (await paintOf(tester, thumb, around: 0)).since(dim);
      expect(lit.drawn, isTrue, reason: '$lit');
    });
  }
}
