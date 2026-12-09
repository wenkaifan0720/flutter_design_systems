// What the audit of 5.0.0 found missing, each as a person meets it: the
// pointer resting on a flat part and on a choice, a press held on an empty
// checkbox and on a place of the bar, a checkbox row that drew no tick, and
// the keys on a page's dot.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/gestures.dart';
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
      ClayApp(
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

/// What [part] draws under a resting pointer, then under a press held on
/// it, that it did not draw before.
Future<(PaintChange, PaintChange, PaintChange)> _touched(
  WidgetTester tester,
  Finder part, {
  double around = 10,
}) async {
  final rest = await paintOf(tester, part, around: around);
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part, around: around);
  await pointer.down(tester.getCenter(part));
  await tester.pump(const Duration(milliseconds: 150));
  await tester.pumpAndSettle();
  final held = await paintOf(tester, part, around: around);
  // Away before letting go: nothing is chosen.
  await pointer.moveTo(const Offset(690, 590));
  await pointer.up();
  await tester.pumpAndSettle();
  return (under.since(rest), held.since(rest), held.since(under));
}

/// The clay under the words [label]: it keeps its place while the words
/// ride it up and down.
Finder _faceOf(String label) => find
    .ancestor(of: find.text(label), matching: find.byType(AnimatedClaySurface))
    .first;

Widget _bar() => SizedBox(
  width: 360,
  child: ClayNavigationBar(
    destinations: const [
      ClayDestination(icon: Text('h'), label: Text('Home')),
      ClayDestination(icon: Text('s'), label: Text('Search')),
    ],
    selectedIndex: 0,
    onDestinationSelected: (_) {},
  ),
);

/// The flat parts and the choices the pointer found nothing on, each with
/// where it rests.
final _parts = <String, (Widget Function(), Finder Function(), {bool flat})>{
  'a place of the bar': (_bar, () => _faceOf('Search'), flat: true),
  'a tab': (
    () => SizedBox(
      width: 320,
      child: ClayTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: 0,
        onTap: (_) {},
      ),
    ),
    () => _faceOf('Activity'),
    flat: true,
  ),
  'a row': (
    () => SizedBox(
      width: 360,
      child: ClayListTile(title: const Text('Route change'), onTap: () {}),
    ),
    () => find.byType(ClayListTile),
    flat: true,
  ),
  'an empty checkbox': (
    () => ClayCheckbox(
      semanticLabel: 'Email receipt',
      value: false,
      onChanged: (_) {},
    ),
    () => find.byType(ClayCheckMark),
    flat: false,
  ),
  'a ticked checkbox': (
    () => ClayCheckbox(
      semanticLabel: 'Email receipt',
      value: true,
      onChanged: (_) {},
    ),
    () => find.byType(ClayCheckMark),
    flat: false,
  ),
  'a switch': (
    () =>
        ClaySwitch(semanticLabel: 'Reminders', value: false, onChanged: (_) {}),
    () => find.byType(ClaySwitch),
    flat: false,
  ),
  'a day': (
    () => SizedBox(
      width: 340,
      child: ClayCalendar(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        selectedDate: DateTime(2026, 11, 12),
        onDateChanged: (_) {},
      ),
    ),
    () => _faceOf('18'),
    flat: true,
  ),
  "a page's dot": (
    () => ClayPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
    () => find.bySemanticsLabel(RegExp('^2 ')).last,
    flat: false,
  ),
};

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final MapEntry(key: name, value: (build, find, :flat))
        in _parts.entries) {
      testWidgets('the pointer and a press show on $name ($by)', (
        tester,
      ) async {
        await _show(tester, build(), brightness: brightness);
        final (under, held, sunk) = await _touched(tester, find());
        expect(under.missing, isFalse, reason: 'pointer: $under');
        // A flat part's mound shows all over it, not as a breath of colour.
        if (flat) expect(under.drawn, isTrue, reason: 'pointer: $under');
        expect(held.missing, isFalse, reason: 'press: $held');
        expect(sunk.missing, isFalse, reason: 'press past the pointer: $sunk');
      });
    }

    testWidgets("a press sinks a toggle group's other item ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        ClayToggleGroup<String>(
          semanticLabel: 'Layout',
          toggles: const [
            ClayToggle(value: 'List', label: Text('List')),
            ClayToggle(value: 'Grid', label: Text('Grid')),
          ],
          multiSelectionEnabled: false,
          emptySelectionAllowed: false,
          selected: const {'List'},
          onSelectionChanged: (_) {},
        ),
        brightness: brightness,
      );
      final (_, held, _) = await _touched(tester, _faceOf('Grid'));
      expect(held.drawn, isTrue, reason: '$held');
    });

    testWidgets('a checkbox row draws its tick, not a chevron ($by)', (
      tester,
    ) async {
      Future<StatePaint> row(bool checked) async {
        await _show(
          tester,
          SizedBox(
            width: 360,
            child: ClayListTile(
              title: const Text('Email'),
              checked: checked,
              onTap: () {},
            ),
          ),
          brightness: brightness,
        );
        expect(find.byType(ClayCheckMark), findsOneWidget);
        return paintOf(tester, find.byType(ClayCheckMark), around: 2);
      }

      final empty = await row(false);
      final ticked = await row(true);
      expect(ticked.since(empty).drawn, isTrue);
    });

    testWidgets("the keys' rim stands on the shown page's dot ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        ClayPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
        brightness: brightness,
      );
      final first = find.bySemanticsLabel(RegExp('^1 ')).last;
      final rest = await paintOf(tester, first, around: 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = await paintOf(tester, first, around: 0);
      expect(
        keyed.since(rest).missing,
        isFalse,
        reason: '${keyed.since(rest)}',
      );
      expect(keyed.since(rest).most, greaterThan(40));
    });
  }

  testWidgets('a place of the bar under the pointer reads the same from the '
      'right', (tester) async {
    await _show(tester, _bar(), direction: TextDirection.rtl);
    expect(
      tester.getCenter(find.text('Home')).dx,
      greaterThan(tester.getCenter(find.text('Search')).dx),
    );
    final (under, held, _) = await _touched(tester, _faceOf('Search'));
    expect(under.missing, isFalse, reason: '$under');
    expect(held.missing, isFalse, reason: '$held');
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          ClayReorderableList<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            itemBuilder: (context, stop) => Text(stop),
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(ClayReorderableList<String>);
        final rest = await paintOf(tester, list);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, list)).since(rest);
        // The grip is a small part of the list: its mark, not a share of it.
        expect(keyed.over24, greaterThan(40), reason: '$keyed');
      },
    );
  }

  group('a well that is typed in gives under the pointer', () {
    final wells = <String, (Widget Function(), Finder Function(), Offset?)>{
      'a text field': (
        () => const SizedBox(
          width: 280,
          child: ClayTextField(hintText: 'Draft title'),
        ),
        () => find.byType(ClayTextField),
        null,
      ),
      'a search field': (
        () => const SizedBox(
          width: 280,
          child: ClaySearchField(hintText: 'Find a title'),
        ),
        () => find.byType(ClaySearchField),
        null,
      ),
      'a number field': (
        () => ClayNumberField(value: 1, onChanged: (_) {}),
        () => find.byType(ClayNumberField),
        null,
      ),
      'a date': (
        () => SizedBox(
          width: 280,
          child: ClayDatePicker(
            value: DateTime(2026, 11, 12),
            onChanged: (_) {},
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
          ),
        ),
        () => find.byType(ClayDatePicker),
        null,
      ),
      "a code's box": (
        () => const ClayOtpField(length: 4),
        () => find
            .descendant(
              of: find.byType(ClayOtpField),
              matching: find.byType(AnimatedClaySurface),
            )
            .first,
        null,
      ),
    };
    for (final brightness in Brightness.values) {
      for (final MapEntry(key: name, value: (build, at, from))
          in wells.entries) {
        testWidgets('$name (${brightness.name})', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final rest = await paintOf(tester, at());
          final pointer = await mouse(tester);
          await pointer.moveTo(
            from == null
                ? tester.getCenter(at())
                : tester.getTopLeft(at()) + from,
          );
          await tester.pumpAndSettle();
          final under = (await paintOf(tester, at())).since(rest);
          expect(under.missing, isFalse, reason: '$under');
          // The pointer gone, the well is as it was.
          await pointer.moveTo(const Offset(690, 590));
          await tester.pumpAndSettle();
          final after = (await paintOf(tester, at())).since(rest);
          expect(after.most, 0, reason: '$after');
        });
      }
    }

    testWidgets('a field that is off stays as it is', (tester) async {
      await _show(
        tester,
        const SizedBox(
          width: 280,
          child: ClayTextField(hintText: 'Draft title', enabled: false),
        ),
      );
      final field = find.byType(ClayTextField);
      final rest = await paintOf(tester, field);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(field));
      await tester.pumpAndSettle();
      expect((await paintOf(tester, field)).since(rest).most, 0);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets("a rating's rim is the keyboard's: a focus that comes with no "
        'key shows none (${brightness.name})', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _show(
        tester,
        ClayRating(
          value: 3,
          onChanged: (_) {},
          focusNode: node,
          semanticLabel: 'Stay',
        ),
        brightness: brightness,
      );
      // As a browser decides: the last input says whether the focus shows.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      final rating = find.byType(ClayRating);
      final rest = await paintOf(tester, rating);
      // A click on the bare page, then a focus given with no key: on the web
      // the browser's focus comes to rest on the rating's node.
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      final clicked = (await paintOf(tester, rating)).since(rest);
      expect(clicked.most, lessThanOrEqualTo(3), reason: '$clicked');
      // The next key shows it.
      await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, rating)).since(rest);
      expect(keyed.missing, isFalse, reason: '$keyed');
    });
  }
}
