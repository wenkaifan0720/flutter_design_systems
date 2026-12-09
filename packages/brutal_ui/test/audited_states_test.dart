// What the audit of 5.0.0 found missing, each as a person meets it: the
// pointer resting on a part, a press held on a date field, on a table's page
// box and on a page's dot, and a switch that faded through a grey on its way
// from one ink to the other.
import 'package:brutal_ui/brutal_parts.dart';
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
  tester.view.physicalSize = const Size(700, 600);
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
      BrutalApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(40), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws under a resting pointer that it did not draw before.
Future<PaintChange> _pointed(
  WidgetTester tester,
  Finder part, {
  double around = 10,
}) async {
  final rest = await paintOf(tester, part, around: around);
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part, around: around);
  return under.since(rest);
}

/// What [part] draws while a press is held on it that it did not draw
/// before.
Future<PaintChange> _held(
  WidgetTester tester,
  Finder part, {
  double around = 10,
}) async {
  final rest = await paintOf(tester, part, around: around);
  final press = await tester.startGesture(tester.getCenter(part));
  await tester.pumpAndSettle();
  final held = await paintOf(tester, part, around: around);
  await press.up();
  await tester.pumpAndSettle();
  return held.since(rest);
}

/// The pixels of [now] in a colour neither [from] nor [to] paints
/// anywhere: what a fade paints on its way between two states.
int _between(StatePaint now, StatePaint from, StatePaint to) {
  final inks = <int>{};
  for (final paint in [from, to]) {
    for (var i = 0; i < paint.rgba.length; i += 4) {
      inks.add(
        paint.rgba[i] << 16 | paint.rgba[i + 1] << 8 | paint.rgba[i + 2],
      );
    }
  }
  bool near(int r, int g, int b) => inks.any(
    (ink) =>
        ((ink >> 16) - r).abs() <= 24 &&
        ((ink >> 8 & 255) - g).abs() <= 24 &&
        ((ink & 255) - b).abs() <= 24,
  );
  var count = 0;
  for (var i = 0; i < now.rgba.length; i += 4) {
    if (!near(now.rgba[i], now.rgba[i + 1], now.rgba[i + 2])) count++;
  }
  return count;
}

const _glyph = SizedBox.square(dimension: 20, child: Center(child: Text('+')));

/// The parts the pointer found nothing on, each with where it rests.
final _parts = <String, (Widget Function(), Finder Function())>{
  'a framed button': (
    () => BrutalButton(onPressed: () {}, child: const Text('Reset')),
    () => find.byType(BrutalButton),
  ),
  'a filled button': (
    () => BrutalButton.filled(onPressed: () {}, child: const Text('Save')),
    () => find.byType(BrutalButton),
  ),
  'a text button': (
    () => BrutalButton.text(onPressed: () {}, child: const Text('Cancel')),
    () => find.byType(BrutalButton),
  ),
  'a framed icon button': (
    () => BrutalIconButton(icon: _glyph, tooltip: 'Add', onPressed: () {}),
    () => find.byType(BrutalIconButton),
  ),
  'a plain icon button': (
    () =>
        BrutalIconButton.plain(icon: _glyph, tooltip: 'Add', onPressed: () {}),
    () => find.byType(BrutalIconButton),
  ),
  'a link': (
    () => BrutalLink(const Text('Reading guide'), onPressed: () {}),
    () => find.byType(BrutalLink),
  ),
  'a checkbox': (
    () => BrutalCheckbox(
      semanticLabel: 'Email receipt',
      value: false,
      onChanged: (_) {},
    ),
    () => find.byType(BrutalCheckbox),
  ),
  'a checked checkbox': (
    () => BrutalCheckbox(
      semanticLabel: 'Email receipt',
      value: true,
      onChanged: (_) {},
    ),
    () => find.byType(BrutalCheckbox),
  ),
  'a radio': (
    () => BrutalRadio<String>(
      value: 'Courier',
      groupValue: 'Pickup',
      onChanged: (_) {},
      semanticLabel: 'Courier',
    ),
    () => find.byType(BrutalRadio<String>),
  ),
  'a switch': (
    () => BrutalSwitch(
      semanticLabel: 'Reminders',
      value: false,
      onChanged: (_) {},
    ),
    () => find.byType(BrutalSwitch),
  ),
  'a switch that is on': (
    () => BrutalSwitch(
      semanticLabel: 'Reminders',
      value: true,
      onChanged: (_) {},
    ),
    () => find.byType(BrutalSwitch),
  ),
  'a chip': (
    () => BrutalChip(
      label: const Text('Saved'),
      selected: false,
      onSelected: (_) {},
    ),
    () => find.byType(BrutalChip),
  ),
  'a chosen chip': (
    () => BrutalChip(
      label: const Text('Saved'),
      selected: true,
      onSelected: (_) {},
    ),
    () => find.byType(BrutalChip),
  ),
  'a segment': (
    () => SizedBox(
      width: 320,
      child: BrutalSegmentedButton<String>(
        segments: const [
          BrutalSegment(value: 'Week', label: Text('Week')),
          BrutalSegment(value: 'Month', label: Text('Month')),
        ],
        semanticLabel: 'Reporting period',
        value: 'Week',
        onChanged: (_) {},
      ),
    ),
    () => find.text('Month'),
  ),
  'a tab': (
    () => BrutalTabBar(
      tabs: const [Text('Overview'), Text('Activity')],
      selectedIndex: 0,
      onTap: (_) {},
    ),
    () => find.text('Activity'),
  ),
  'a list row': (
    () => SizedBox(
      width: 400,
      child: BrutalListTile(title: const Text('Route change'), onTap: () {}),
    ),
    () => find.byType(BrutalListTile),
  ),
  'a navigation destination': (
    () => SizedBox(
      width: 400,
      child: BrutalNavigationBar(
        destinations: const [
          BrutalDestination(icon: _glyph, label: Text('Home')),
          BrutalDestination(icon: _glyph, label: Text('Search')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
    () => find.byType(RawButton).last,
  ),
  'a text field': (
    () => const SizedBox(
      width: 300,
      child: BrutalTextField(labelText: 'Draft title'),
    ),
    () => find.byType(RawTextField),
  ),
  'a select': (
    () => SizedBox(
      width: 300,
      child: BrutalSelect<String>(
        labelText: 'Paper size',
        value: 'A4',
        items: const [
          BrutalSelectItem(value: 'A4', label: Text('A4')),
          BrutalSelectItem(value: 'A5', label: Text('A5')),
        ],
        onChanged: (_) {},
      ),
    ),
    () => find.descendant(
      of: find.byType(BrutalSelect<String>),
      matching: find.byType(RawButton),
    ),
  ),
  'a date field': (
    () => SizedBox(
      width: 300,
      child: BrutalDatePicker(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        labelText: 'Due date',
        value: DateTime(2026, 11, 12),
        onChanged: (_) {},
        currentDate: DateTime(2026, 11, 12),
      ),
    ),
    () => find.descendant(
      of: find.byType(BrutalDatePicker),
      matching: find.byType(RawButton),
    ),
  ),
  "a calendar's day": (
    () => SizedBox(
      width: 360,
      child: BrutalCalendar(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        selectedDate: DateTime(2026, 11, 12),
        onDateChanged: (_) {},
      ),
    ),
    () => find.text('18'),
  ),
  "a page's dot": (
    () => BrutalPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
    () => find.byType(RawButton).at(1),
  ),
};

void main() {
  setUpAll(brutalLoadFonts);

  for (final brightness in Brightness.values) {
    final by = brightness.name;

    for (final MapEntry(key: name, value: (build, find)) in _parts.entries) {
      testWidgets('$name answers a resting pointer ($by)', (tester) async {
        await _show(tester, build(), brightness: brightness);
        final change = await _pointed(tester, find());
        expect(change.drawn, isTrue, reason: '$change');
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('a button slides half way into its shadow under a pointer '
          'and home under a press ($by, ${direction.name})', (tester) async {
        await _show(
          tester,
          BrutalButton(onPressed: () {}, child: const Text('Reset')),
          brightness: brightness,
          direction: direction,
        );
        final button = find.byType(BrutalButton);
        final words = find.text('Reset');
        final rest = tester.getTopLeft(words);
        final pointer = await mouse(tester);
        await pointer.moveTo(tester.getCenter(button));
        await tester.pumpAndSettle();
        final under = tester.getTopLeft(words);
        await pointer.down(tester.getCenter(button));
        await tester.pumpAndSettle();
        final held = tester.getTopLeft(words);
        await pointer.up();
        await tester.pumpAndSettle();
        // The shadow falls toward the end: the face slides that way.
        final way = direction == TextDirection.ltr ? 1.0 : -1.0;
        expect(under - rest, Offset(2 * way, 2));
        expect(held - rest, Offset(4 * way, 4));
      });
    }

    testWidgets('a held date field turns its glyph over ($by)', (tester) async {
      final (build, find) = _parts['a date field']!;
      await _show(tester, build(), brightness: brightness);
      final change = await _held(tester, find());
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a held dot is the current page's block ($by)", (tester) async {
      final (build, find) = _parts["a page's dot"]!;
      await _show(tester, build(), brightness: brightness);
      final change = await _held(tester, find());
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a table's held page box turns over ($by)", (tester) async {
      final stock = BrutalTableController<(String, int)>(
        rows: const [('Ink', 12), ('Paper', 4)],
        rowKey: (item) => item.$1,
        columns: [
          BrutalDataColumn(
            id: 'item',
            label: 'Item',
            sortKey: (item) => item.$1,
          ),
        ],
      );
      addTearDown(stock.dispose);
      await _show(
        tester,
        SizedBox(
          width: 400,
          child: BrutalDataTable<(String, int)>(
            controller: stock,
            selectable: true,
            cell: (item, column) => item.$1,
          ),
        ),
        brightness: brightness,
      );
      final box = find
          .byWidgetPredicate((w) => w is RawButton && w.checked != null)
          .first;
      final rest = await paintOf(tester, box);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(box));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, box);
      await pointer.down(tester.getCenter(box));
      await tester.pumpAndSettle();
      final held = await paintOf(tester, box);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');
      expect(held.since(rest).drawn, isTrue, reason: '${held.since(rest)}');
    });

    testWidgets('a tapped switch cuts to its other ink at once and only its '
        'thumb moves ($by)', (tester) async {
      var on = false;
      await _show(
        tester,
        StatefulBuilder(
          builder: (context, setState) => BrutalSwitch(
            semanticLabel: 'Reminders',
            value: on,
            onChanged: (next) => setState(() => on = next),
          ),
        ),
        brightness: brightness,
      );
      final part = find.byType(BrutalSwitch);
      final off = await paintOf(tester, part, around: 0);
      await tester.tap(part);
      await tester.pump();
      // Past the moment a quick tap is shown held, and past the slide.
      final frames = <StatePaint>[];
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 32));
        frames.add(await paintOf(tester, part, around: 0));
      }
      await tester.pumpAndSettle();
      final lit = await paintOf(tester, part, around: 0);
      for (final frame in frames) {
        // No pixel stands at a grey that is neither state's, but along the
        // moving thumb's two edges.
        expect(_between(frame, off, lit), lessThan(100));
        // Its track has turned already: what is left to change is the
        // thumb's place.
        expect(frame.since(lit).over24, lessThan(frame.since(off).over24));
      }
      expect(lit.since(off).drawn, isTrue);
    });

    testWidgets('a tapped checkbox turns over once ($by)', (tester) async {
      var on = false;
      await _show(
        tester,
        StatefulBuilder(
          builder: (context, setState) => BrutalCheckbox(
            semanticLabel: 'Email receipt',
            value: on,
            onChanged: (next) => setState(() => on = next ?? false),
          ),
        ),
        brightness: brightness,
      );
      final part = find.byType(BrutalCheckbox);
      final off = await paintOf(tester, part, around: 0);
      await tester.tap(part);
      await tester.pump();
      final frames = <StatePaint>[];
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 32));
        frames.add(await paintOf(tester, part, around: 0));
      }
      await tester.pumpAndSettle();
      final lit = await paintOf(tester, part, around: 0);
      // Each frame stands nearer the checked box than the last: it never
      // turns back on the way.
      var left = off.since(lit).mean;
      for (final frame in frames) {
        final now = frame.since(lit).mean;
        expect(now, lessThanOrEqualTo(left + 0.5));
        left = now;
      }
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          BrutalReorderableList<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            itemBuilder: (context, stop) => Text(stop),
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(BrutalReorderableList<String>);
        final rest = await paintOf(tester, list);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, list)).since(rest);
        // The grip is a small part of the list: its mark, not a share of it.
        expect(keyed.over24, greaterThan(40), reason: '$keyed');
      },
    );
  }
  group('a typed-in cell answers the pointer', () {
    for (final brightness in Brightness.values) {
      testWidgets("a stepper's number (${brightness.name})", (tester) async {
        await _show(
          tester,
          BrutalStepper(value: 1, onChanged: (_) {}),
          brightness: brightness,
        );
        // The number's cell, between the two keys: a rule inside its edges.
        final under = await _pointed(
          tester,
          find.descendant(
            of: find.byType(BrutalStepper),
            matching: find.byType(RawTextField),
          ),
          around: 12,
        );
        expect(under.missing, isFalse, reason: '$under');
        expect(under.over24, greaterThan(40), reason: '$under');
      });

      testWidgets("a code's boxes (${brightness.name})", (tester) async {
        await _show(
          tester,
          const BrutalCodeField(length: 4, labelText: 'Code'),
          brightness: brightness,
        );
        // The boxes stand in one rule: it goes heavy, outside its edges.
        final under = await _pointed(
          tester,
          find.descendant(
            of: find.byType(BrutalCodeField),
            matching: find.byType(RawOtpField),
          ),
          around: 6,
        );
        expect(under.missing, isFalse, reason: '$under');
        expect(under.over24, greaterThan(40), reason: '$under');
      });
    }

    testWidgets("a code that is off stays as it is", (tester) async {
      await _show(
        tester,
        const BrutalCodeField(length: 4, labelText: 'Code', enabled: false),
      );
      final under = await _pointed(
        tester,
        find.descendant(
          of: find.byType(BrutalCodeField),
          matching: find.byType(RawOtpField),
        ),
        around: 6,
      );
      expect(under.most, 0, reason: '$under');
    });
  });
  for (final brightness in Brightness.values) {
    testWidgets("a breadcrumb's link takes the heavy rule under the pointer "
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        BrutalBreadcrumb(
          crumbs: [
            BrutalCrumb(const Text('Files'), onPressed: () {}),
            const BrutalCrumb(Text('Drafts')),
          ],
        ),
        brightness: brightness,
      );
      // Bare words at rest: the rule comes up under them.
      final under = await _pointed(tester, find.byType(BrutalLink), around: 4);
      expect(under.missing, isFalse, reason: '$under');
      expect(under.over24, greaterThan(20), reason: '$under');
    });
  }
}
