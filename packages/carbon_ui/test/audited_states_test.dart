// What the audit of 5.0.0 found unlike Carbon's own states, each as a person
// meets it: the pointer on a content switcher's segment and on a list box's
// field, a press held on a toggle and on a page's dot, and the pointer over a
// part that is disabled.
import 'package:carbon_ui/carbon_parts.dart';
import 'package:flutter/gestures.dart';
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
      CarbonApp(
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

Widget _switcher({bool expand = true}) => SizedBox(
  width: 360,
  child: CarbonSegmentedButton<String>(
    semanticLabel: 'Period',
    expand: expand,
    segments: const [
      CarbonSegment(value: 'week', label: 'Week'),
      CarbonSegment(value: 'month', label: 'Month'),
      CarbonSegment(value: 'year', label: 'Year'),
    ],
    selected: const {'week'},
    onSelectionChanged: (_) {},
  ),
);

/// The cursor a pointer shows at the middle of [part].
Future<MouseCursor> _cursorOver(WidgetTester tester, Finder part) async {
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
}

void main() {
  setUpAll(carbonLoadFonts);

  for (final brightness in Brightness.values) {
    final theme = brightness.name;

    // Read with a desktop's highlights: after a click on a web page with a
    // screen reader's tree on, Flutter's radio reports no hover until a key
    // is pressed, in Material as here, and the segments are radios.
    testWidgets('the pointer fills a content switcher segment with '
        'layer-hover ($theme)', (tester) async {
      await _show(tester, _switcher(), brightness: brightness);
      final month = find.text('Month');
      final rest = await paintOf(tester, month, around: 12);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(month));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, month, around: 12);
      expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');

      // Carbon gives `:active` the same `layer-hover` fill as `:hover`.
      await pointer.down(tester.getCenter(month));
      await tester.pump(const Duration(milliseconds: 300));
      final held = await paintOf(tester, month, around: 12);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(held.since(rest).drawn, isTrue, reason: '${held.since(rest)}');
      expect(held.since(under).missing, isTrue);
    });

    testWidgets('the pointer fills a list box field with field-hover: a combo '
        'box and a multiselect ($theme)', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CarbonCombobox<String>(
                labelText: 'Destination',
                options: const ['Lisbon', 'Lima', 'Lagos'],
                value: null,
                onSelected: (_) {},
              ),
              const SizedBox(height: 24),
              CarbonTagInput<String>(
                labelText: 'Labels',
                options: const ['Bug', 'Docs'],
                values: const ['Bug'],
                displayStringForOption: (v) => v,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        brightness: brightness,
      );
      for (final box in [
        find.byType(CarbonFieldBox).first,
        find.byType(CarbonFieldBox).last,
      ]) {
        final rest = await paintOf(tester, box, around: 0);
        final pointer = await mouse(tester);
        // Off the words and the tag, on the field's own plane.
        await pointer.moveTo(
          tester.getRect(box).centerRight - const Offset(60, 0),
        );
        await tester.pumpAndSettle();
        final under = await paintOf(tester, box, around: 0);
        await pointer.removePointer();
        await tester.pumpAndSettle();
        expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');
      }
    });

    testWidgets('a toggle held down shows its focus ring ($theme)', (
      tester,
    ) async {
      await _show(
        tester,
        CarbonSwitch(
          semanticLabel: 'Reminders',
          value: false,
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final toggle = find.byType(CarbonSwitch);
      final rest = await paintOf(tester, toggle, around: 8);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(toggle));
      await pointer.down(tester.getCenter(toggle));
      await tester.pump(const Duration(milliseconds: 300));
      final held = await paintOf(tester, toggle, around: 8);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(held.since(rest).drawn, isTrue, reason: '${held.since(rest)}');
    });

    testWidgets("a page's dot answers the pointer and a press as a ghost "
        'button does ($theme)', (tester) async {
      await _show(
        tester,
        CarbonPageDots(pageCount: 3, page: 0, onPageChanged: (_) {}),
        brightness: brightness,
      );
      final second = find.bySemanticsLabel(RegExp('2')).first;
      final rest = await paintOf(tester, second, around: 0);
      final pointer = await mouse(tester);
      await pointer.moveTo(tester.getCenter(second));
      await tester.pumpAndSettle();
      final under = await paintOf(tester, second, around: 0);
      await pointer.down(tester.getCenter(second));
      await tester.pump(const Duration(milliseconds: 300));
      final held = await paintOf(tester, second, around: 0);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');
      expect(held.since(under).drawn, isTrue, reason: '${held.since(under)}');
    });
  }

  testWidgets('a segment under the pointer reads the same from the right', (
    tester,
  ) async {
    await _show(tester, _switcher(), direction: TextDirection.rtl);
    final month = find.text('Month');
    // The first segment stands at the right; Month keeps the middle.
    expect(
      tester.getCenter(find.text('Week')).dx,
      greaterThan(tester.getCenter(month).dx),
    );
    final rest = await paintOf(tester, month, around: 12);
    final pointer = await mouse(tester);
    await pointer.moveTo(tester.getCenter(month));
    await tester.pumpAndSettle();
    final under = await paintOf(tester, month, around: 12);
    expect(under.since(rest).drawn, isTrue, reason: '${under.since(rest)}');
  });

  group('a disabled part shows the not-allowed sign', () {
    final parts = <String, Widget>{
      'button': const CarbonButton.primary(
        onPressed: null,
        child: Text('Reset'),
      ),
      'icon button': const CarbonIconButton(
        onPressed: null,
        semanticLabel: 'Back',
        icon: Text('x'),
      ),
      'checkbox': const CarbonCheckbox(
        value: false,
        onChanged: null,
        semanticLabel: 'Agree',
      ),
      'toggle': const CarbonSwitch(
        value: false,
        onChanged: null,
        semanticLabel: 'Reminders',
      ),
      'text field': const SizedBox(
        width: 240,
        child: CarbonTextField(labelText: 'Name', enabled: false),
      ),
      'combo box': SizedBox(
        width: 240,
        child: CarbonCombobox<String>(
          labelText: 'Destination',
          options: const ['Lisbon'],
          value: null,
          enabled: false,
          onSelected: (_) {},
        ),
      ),
      'content switcher': SizedBox(
        width: 300,
        child: CarbonSegmentedButton<String>(
          semanticLabel: 'Period',
          segments: const [
            CarbonSegment(value: 'week', label: 'Week'),
            CarbonSegment(value: 'month', label: 'Month'),
          ],
          selected: const {'week'},
          onSelectionChanged: null,
        ),
      ),
    };
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets(name, (tester) async {
        await _show(tester, KeyedSubtree(key: const Key('part'), child: part));
        final at = name == 'text field'
            ? find.byType(CarbonTextField)
            : name == 'combo box'
            ? find.byType(CarbonFieldBox)
            : name == 'content switcher'
            ? find.text('Month')
            : find.byKey(const Key('part'));
        expect(await _cursorOver(tester, at), SystemMouseCursors.forbidden);
      });
    }

    testWidgets('and one that takes a press keeps the hand', (tester) async {
      await _show(
        tester,
        CarbonButton.primary(onPressed: () {}, child: const Text('Save')),
      );
      expect(
        await _cursorOver(tester, find.text('Save')),
        SystemMouseCursors.click,
      );
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          CarbonReorderableList<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            itemBuilder: (context, stop) => Text(stop),
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(CarbonReorderableList<String>);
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
    testWidgets("a colour picker's thumbs take the focus outline "
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        CarbonColorPicker(value: const Color(0xFF0F62FE), onChanged: (_) {}),
        brightness: brightness,
      );
      final picker = find.byType(CarbonColorPicker);
      var before = await paintOf(tester, picker);
      for (final stop in ["the area's thumb", "the hue's thumb"]) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final now = await paintOf(tester, picker);
        final keyed = now.since(before);
        expect(keyed.over24, greaterThan(40), reason: '$stop $keyed');
        before = now;
      }
    });
  }

  testWidgets("a field's box hears the key that brings its focus, after a "
      "pointer's press on a page since left", (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    bool? keyed;
    await _show(
      tester,
      CarbonFocusShown(
        node: node,
        builder: (context, focused, shown) {
          keyed = shown;
          return Focus(
            focusNode: node,
            child: const SizedBox(width: 120, height: 40),
          );
        },
      ),
    );
    // As a browser decides: the last input says whether the focus shows.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
    // A part of a page since left heard a pointer's press as the last input.
    final other = RawFocusShown((_) {});
    await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
    await tester.pump();
    other.dispose();
    await tab(tester);
    expect(node.hasFocus, isTrue);
    expect(keyed, isTrue);
  });

  testWidgets('a text field hears the input from the moment it is built', (
    tester,
  ) async {
    await _show(
      tester,
      const SizedBox(width: 280, child: CarbonTextField(labelText: 'Name')),
    );
    // As a browser decides: the last input says whether the focus shows.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
    // A pointer's press on the bare page: the field is the one part there to
    // hear it.
    await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
    await tester.pump();
    // What takes the focus next (a menu the press opened, a dialog's first
    // control) shows none.
    bool? shown;
    final next = RawFocusShown((on) => shown = on);
    addTearDown(next.dispose);
    next.onFocusChange(true);
    expect(shown, isFalse);
  });
}
