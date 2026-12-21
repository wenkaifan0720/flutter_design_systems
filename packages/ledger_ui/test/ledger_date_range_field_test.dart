// LedgerDateRangeField holds a span as LedgerDateField holds a day: its
// label above, the span on the line where a field's words start, as tall as a
// field's line; a press raises the month in a sheet, and Done takes the span
// once both its ends are struck.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      brightness: brightness,
      debugShowCheckedModeBanner: false,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

LedgerDateRangeField _field({
  ValueChanged<LedgerDateRange>? onChanged,
  LedgerDateRange? value,
  FocusNode? focusNode,
}) => LedgerDateRangeField(
  labelText: 'Dates',
  value: value ?? LedgerDateRange(DateTime(2026, 9, 7), DateTime(2026, 12, 18)),
  firstDate: DateTime(2026),
  lastDate: DateTime(2027, 12, 31),
  focusNode: focusNode,
  onChanged: onChanged,
);

const _shown = 'Sep 7 – Dec 18, 2026';

// The nodes a screen reader stops on that carry [label].
List<SemanticsData> _heard(WidgetTester tester, String label) {
  final found = <SemanticsData>[];
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent && data.label.contains(label)) {
      found.add(data);
    }
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

void main() {
  testWidgets('stands as a text field does and sets a span', (tester) async {
    final chosen = <LedgerDateRange>[];
    final title = TextEditingController(text: 'Proof');
    addTearDown(title.dispose);
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          LedgerTextField(labelText: 'Title', controller: title),
          _field(onChanged: chosen.add),
        ],
      ),
    );
    final typed = tester.getRect(find.text('Proof'));
    final span = tester.getRect(find.text(_shown));
    expect(span.left, moreOrLessEquals(typed.left, epsilon: 1));
    // One line, as tall as a text field's.
    expect(span.height, lessThan(typed.height * 1.5));
    expect(
      tester.getSize(find.byType(LedgerDateRangeField)).height,
      moreOrLessEquals(
        tester.getSize(find.byType(LedgerTextField)).height,
        epsilon: 0.5,
      ),
    );

    await tester.tap(find.text(_shown));
    await tester.pumpAndSettle();
    expect(find.text('Dates'), findsWidgets);
    await tester.tap(find.text('10').last);
    await tester.pumpAndSettle();
    // Half a span: Done waits for its end.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('20').last);
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    expect(chosen, [
      LedgerDateRange(DateTime(2026, 9, 10), DateTime(2026, 9, 20)),
    ]);
  });

  testWidgets('is heard once: its name, then the span in full', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _field(onChanged: (_) {}));
    final heard = _heard(tester, 'Dates');
    expect(heard, hasLength(1));
    expect(heard.single.label, 'Dates');
    expect(
      heard.single.value,
      'Monday, September 7, 2026 – Friday, December 18, 2026',
    );
    expect(heard.single.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

  testWidgets('opens from the keyboard; Escape closes it, the focus back', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final chosen = <LedgerDateRange>[];
    await _pump(tester, _field(onChanged: chosen.add, focusNode: focus));
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    expect(chosen, isEmpty);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('right to left, the glyph stands at the left', (tester) async {
    await _pump(
      tester,
      _field(onChanged: (_) {}),
      direction: TextDirection.rtl,
    );
    final span = tester.getRect(find.text(_shown));
    final glyph = tester.getRect(
      find.descendant(
        of: find.byType(LedgerDateRangeField),
        matching: find.byType(Icon),
      ),
    );
    expect(glyph.right, lessThanOrEqualTo(span.left));
  });

  testWidgets('dark, the span in the dark text colour', (tester) async {
    await _pump(tester, _field(onChanged: (_) {}), brightness: Brightness.dark);
    final words = tester.widget<Text>(find.text(_shown));
    final ink = DefaultTextStyle.of(tester.element(find.text(_shown))).style
        .merge(words.style)
        .color!;
    expect(ink.computeLuminance(), greaterThan(0.5));
  });

  testWidgets('at 200% text the line grows with its words', (tester) async {
    await _pump(tester, _field(onChanged: (_) {}), scale: 2);
    final span = tester.getRect(find.text(_shown));
    final field = tester.getRect(find.byType(LedgerPressable));
    expect(field.top, lessThanOrEqualTo(span.top));
    expect(field.bottom, greaterThanOrEqualTo(span.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a null onChanged holds it and dims it', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _field());
    await tester.tap(find.text(_shown));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    expect(
      _heard(tester, 'Dates').single.flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    semantics.dispose();
  });
}
