// Round 2 of the state audit (A3): a finger held on Carbon's parts, focus at
// night, and an error on a part that is off or that had no mark of its own.
import 'package:carbon_ui/carbon_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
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

/// What a finger held on [on] for 300 ms paints in [of], against before.
Future<PaintChange> _held(WidgetTester tester, Finder of, Finder on) async {
  final rest = await paintOf(tester, of);
  final finger = await tester.startGesture(
    tester.getCenter(on),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final down = await paintOf(tester, of);
  await finger.up();
  await tester.pumpAndSettle();
  return down.since(rest);
}

final _warning = find.byWidgetPredicate(
  (widget) => widget is Icon && widget.icon == CarbonIcons.warningFilled,
);

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets('a finger held on a page number draws its press ($by)', (
      tester,
    ) async {
      await _show(
        tester,
        CarbonPagination(page: 1, pageCount: 5, onPageChanged: (_) {}),
        brightness: brightness,
      );
      final key = find.text('3');
      final change = await _held(tester, key, key);
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a finger held on a disclosure's header draws its press "
        '($by)', (tester) async {
      await _show(
        tester,
        const CarbonDisclosure(title: Text('Notes'), child: Text('Kept')),
        brightness: brightness,
      );
      final change = await _held(
        tester,
        find.byType(CarbonDisclosure),
        find.text('Notes'),
      );
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a finger held on a select's field draws its press ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        CarbonSelect<String>(
          items: const [
            CarbonSelectItem(value: 'home', label: 'Home'),
            CarbonSelectItem(value: 'work', label: 'Work'),
          ],
          value: 'home',
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final select = find.byType(CarbonSelect<String>);
      final change = await _held(tester, select, select);
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a finger held on a date picker's field draws its press "
        '($by)', (tester) async {
      await _show(
        tester,
        CarbonDatePicker(
          value: DateTime(2026, 3, 14),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final field = find.byType(CarbonDatePicker);
      final change = await _held(tester, field, field);
      expect(change.drawn, isTrue, reason: '$change');
    });

    testWidgets("a finger held on a tag's delete key draws its press ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        CarbonTagInput<String>(
          options: const ['Bug', 'Docs'],
          values: const ['Bug'],
          displayStringForOption: (v) => v,
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final delete = find.bySemanticsLabel(RegExp('Bug'));
      final key = find.descendant(
        of: find.byType(CarbonTagInput<String>),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RawButton &&
              (widget.semanticLabel ?? '').endsWith(' Bug'),
        ),
      );
      expect(delete, findsWidgets);
      final change = await _held(tester, key, key);
      expect(change.drawn, isTrue, reason: '$change');
    });
  }

  group('focus at night is the theme focus, 2 px', () {
    testWidgets("a carousel's frame", (tester) async {
      await _show(
        tester,
        CarbonCarousel(
          itemCount: 3,
          semanticLabel: 'Covers',
          itemBuilder: (context, i) => const SizedBox.expand(),
        ),
        brightness: Brightness.dark,
      );
      const white = Color(0xFFFFFFFF);
      final carousel = find.byType(CarbonCarousel);
      expect((await paintOf(tester, carousel)).shows(white), isFalse);
      await tab(tester);
      expect((await paintOf(tester, carousel)).shows(white), isTrue);
    });

    testWidgets("a split view's handle", (tester) async {
      await _show(
        tester,
        const SizedBox(
          height: 200,
          child: CarbonSplitView(first: SizedBox(), second: SizedBox()),
        ),
        brightness: Brightness.dark,
      );
      final split = find.byType(CarbonSplitView);
      expect((await paintOf(tester, split)).light, isFalse);
      await tab(tester);
      expect((await paintOf(tester, split)).light, isTrue);
    });
  });

  group("a part that is off drops its error, as Carbon's", () {
    testWidgets('text field', (tester) async {
      await _show(
        tester,
        const CarbonTextField(enabled: false, errorText: 'Wrong'),
      );
      expect(find.text('Wrong'), findsNothing);
      expect(_warning, findsNothing);
    });

    testWidgets('combobox', (tester) async {
      await _show(
        tester,
        CarbonCombobox<String>(
          options: const ['Lisbon'],
          enabled: false,
          errorText: 'Wrong',
          onSelected: (_) {},
        ),
      );
      expect(find.text('Wrong'), findsNothing);
      expect(_warning, findsNothing);
    });

    testWidgets('radio group', (tester) async {
      await _show(
        tester,
        const CarbonRadioGroup<String>(
          options: ['Paper', 'Ebook'],
          groupValue: 'Paper',
          labelOf: _same,
          onChanged: null,
          errorText: 'Wrong',
        ),
      );
      expect(find.text('Wrong'), findsNothing);
      expect(_warning, findsNothing);
    });
  });

  group('an error carries the warning mark', () {
    testWidgets('combobox', (tester) async {
      await _show(
        tester,
        CarbonCombobox<String>(
          options: const ['Lisbon'],
          errorText: 'Wrong',
          onSelected: (_) {},
        ),
      );
      expect(_warning, findsOneWidget);
    });

    testWidgets('number field', (tester) async {
      await _show(
        tester,
        CarbonNumberField(value: 3, errorText: 'Wrong', onChanged: (_) {}),
      );
      expect(_warning, findsOneWidget);
    });

    testWidgets('multi-select (tag input)', (tester) async {
      await _show(
        tester,
        CarbonTagInput<String>(
          options: const ['Bug', 'Docs'],
          values: const ['Bug'],
          displayStringForOption: (v) => v,
          errorText: 'Wrong',
          onChanged: (_) {},
        ),
      );
      expect(_warning, findsOneWidget);
    });

    testWidgets('radio group: the mark before the words, the circles red', (
      tester,
    ) async {
      await _show(
        tester,
        CarbonRadioGroup<String>(
          options: const ['Paper', 'Ebook'],
          groupValue: 'Paper',
          labelOf: _same,
          onChanged: (_) {},
          errorText: 'Wrong',
        ),
      );
      expect(_warning, findsOneWidget);
      final red = CarbonTheme.of(tester.element(find.text('Ebook')))
          .colors
          .supportError;
      final circle = find.byType(CarbonRadioIndicator).last;
      expect((await paintOf(tester, circle, around: 0)).shows(red), isTrue);
    });
  });
}

String _same(String v) => v;

extension on StatePaint {
  /// Whether a pixel near white is painted (the night `focus`, even where
  /// its edge falls between pixels).
  bool get light {
    for (var i = 0; i < rgba.length; i += 4) {
      if (rgba[i] >= 0xB0 && rgba[i + 1] >= 0xB0 && rgba[i + 2] >= 0xB0) {
        return true;
      }
    }
    return false;
  }
}
