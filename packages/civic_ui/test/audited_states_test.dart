// What the audit of 5.0.0 found missing, each as a person meets it: the
// pointer resting on a page's number and on a place of the bar, a press held
// on a file upload's row and on a select, and a switch whose knob stood grey
// on its way from one ink to the other.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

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
  await tester.pumpWidget(
    stage(
      CivicApp(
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

/// The pixels of [paint] at a middle grey: what an ink fading into its
/// opposite paints on the way.
int _greys(StatePaint paint) {
  var count = 0;
  for (var i = 0; i < paint.rgba.length; i += 4) {
    final r = paint.rgba[i], g = paint.rgba[i + 1], b = paint.rgba[i + 2];
    final most = r > g ? (r > b ? r : b) : (g > b ? g : b);
    final least = r < g ? (r < b ? r : b) : (g < b ? g : b);
    if (most - least <= 12 && most >= 60 && most <= 200) count++;
  }
  return count;
}

Widget _bar() => SizedBox(
  width: 360,
  child: CivicNavigationBar(
    destinations: const [
      CivicNavigationDestination(icon: Text('h'), label: 'Home'),
      CivicNavigationDestination(icon: Text('s'), label: 'Search'),
    ],
    selectedIndex: 0,
    onDestinationSelected: (_) {},
  ),
);

Widget _upload() => SizedBox(
  width: 400,
  child: CivicFileUpload(
    labelText: 'Attachment',
    onChoose: () {},
    chooseLabel: 'Choose',
    emptyLabel: 'No file',
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets("the pointer thickens a page number's line and deepens its "
        'colour, as a link ($by)', (tester) async {
      await _show(
        tester,
        CivicPagination(pageCount: 3, selectedIndex: 0, onPageChanged: (_) {}),
        brightness: brightness,
      );
      final two = find.text('2');
      final rest = await paintOf(tester, two, around: 6);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(two));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, two, around: 6);
      expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');
    });

    testWidgets("the pointer greys a place of the bar half as far as a press, "
        "as a list's row ($by)", (tester) async {
      await _show(tester, _bar(), brightness: brightness);
      final search = find.text('Search');
      final rest = await paintOf(tester, search, around: 16);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(search));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, search, around: 16);
      await pointer.down(tester.getCenter(search));
      await tester.pumpAndSettle();
      final held = await paintOf(tester, search, around: 16);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(
        under.since(rest).missing,
        isFalse,
        reason: '${under.since(rest)}',
      );
      final change = under.since(rest);
      expect(change.over8 / change.pixels, greaterThan(0.5), reason: '$change');
      // The press goes further the same way.
      expect(held.since(rest).mean, greaterThan(under.since(rest).mean));
    });

    testWidgets("a file upload's button answers the pointer and a press "
        'anywhere on its row ($by)', (tester) async {
      await _show(tester, _upload(), brightness: brightness);
      final button = find.byType(CivicButton);
      // On the row's words, past the button.
      final words = tester.getCenter(find.text('No file'));
      final rest = await paintOf(tester, button);
      final pointer = await mouse(tester);
      await pointer.moveTo(words);
      await tester.pumpAndSettle();
      final under = await paintOf(tester, button);
      await pointer.down(words);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      final held = await paintOf(tester, button);
      await pointer.up();
      await tester.pumpAndSettle();
      final after = await paintOf(tester, button);
      // The button's own answers: its face a shade deeper, then sunk onto
      // its edge.
      final change = under.since(rest);
      expect(change.over8 / change.pixels, greaterThan(0.3), reason: '$change');
      expect(held.since(under).drawn, isTrue, reason: '${held.since(under)}');
      // Let go, the button stands as under the pointer again.
      expect(after.since(under).missing, isTrue);
    });

    testWidgets('a select held down takes its ring, as a text field does '
        '($by)', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: CivicSelect<String>(
            labelText: 'Paper size',
            value: 'A4',
            items: const [
              CivicSelectItem(value: 'A4', label: 'A4'),
              CivicSelectItem(value: 'A5', label: 'A5'),
            ],
            onChanged: (_) {},
          ),
        ),
        brightness: brightness,
      );
      final field = find.text('A4');
      final rest = await paintOf(tester, field, around: 24);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(field));
      await pointer.down(tester.getCenter(field));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      final held = await paintOf(tester, field, around: 24);
      expect(held.since(rest).drawn, isTrue, reason: '${held.since(rest)}');
      // Away before letting go: the list stays shut.
      await pointer.moveTo(const Offset(690, 590));
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets("a switch's knob turns over half way and never stands grey "
        '($by)', (tester) async {
      var on = false;
      await _show(
        tester,
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, setState) => CivicSwitch(
              labelText: 'Reminders',
              value: on,
              onChanged: (next) => setState(() => on = next),
            ),
          ),
        ),
        brightness: brightness,
      );
      // Its track alone, the knob on it.
      final part = find.descendant(
        of: find.byType(CivicSwitch),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.foregroundPainter != null,
        ),
      );
      final off = await paintOf(tester, part, around: 0);
      await tester.tap(part);
      await tester.pump();
      final frames = <StatePaint>[];
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        frames.add(await paintOf(tester, part, around: 0));
      }
      await tester.pumpAndSettle();
      final lit = await paintOf(tester, part, around: 0);
      expect(lit.since(off).drawn, isTrue);
      final still = _greys(off) > _greys(lit) ? _greys(off) : _greys(lit);
      for (final frame in frames) {
        // A stroke's soft edge aside, no grey that neither end paints.
        expect(_greys(frame), lessThan(still + 40));
      }
    });
  }

  testWidgets('a place of the bar under the pointer reads the same from the '
      'right', (tester) async {
    await _show(tester, _bar(), direction: TextDirection.rtl);
    final search = find.text('Search');
    expect(
      tester.getCenter(find.text('Home')).dx,
      greaterThan(tester.getCenter(search).dx),
    );
    final rest = await paintOf(tester, search, around: 16);
    final pointer = await mouse(tester);
    await pointer.moveTo(tester.getCenter(search));
    await tester.pumpAndSettle();
    final under = await paintOf(tester, search, around: 16);
    final change = under.since(rest);
    expect(change.over8 / change.pixels, greaterThan(0.5), reason: '$change');
  });

  testWidgets("a file upload's row from the right: its button answers a "
      'press on its words', (tester) async {
    await _show(tester, _upload(), direction: TextDirection.rtl);
    final button = find.byType(CivicButton);
    final words = find.text('No file');
    expect(
      tester.getCenter(button).dx,
      greaterThan(tester.getCenter(words).dx),
    );
    final rest = await paintOf(tester, button);
    final pointer = await mouse(tester);
    await pointer.moveTo(tester.getCenter(words));
    await pointer.down(tester.getCenter(words));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    final held = await paintOf(tester, button);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(held.since(rest).drawn, isTrue, reason: '${held.since(rest)}');
  });

  testWidgets(
    "an error summary the keys reach first shows its ring, after a pointer's "
    'press on a page since left',
    (tester) async {
      await _show(
        tester,
        const SizedBox(
          width: 400,
          child: CivicErrorSummary(
            title: Text('There is a problem'),
            autofocus: false,
            // No link of its own to hear the input for it.
            errors: [],
          ),
        ),
      );
      // A part of a page since left heard a pointer's press as the last
      // input.
      final other = RawFocusShown((_) {});
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      await tester.pump();
      other.dispose();
      final summary = find.byType(CivicErrorSummary);
      final rest = await paintOf(tester, summary);
      await tab(tester);
      final keyed = (await paintOf(tester, summary)).since(rest);
      expect(keyed.missing, isFalse, reason: '$keyed');
    },
  );
}
