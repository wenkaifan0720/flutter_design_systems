import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    RawWidgetsLocalizations.widgetsDelegate,
  ],
  builder: (context, _) => Center(child: child),
);

Widget _filter(
  RawFilterField<Object?> field,
  ValueChanged<Object?> onChanged,
) => _app(
  Builder(
    builder: (context) => RawFilterValue(
      details: RawFilterValueDetails(
        field: field,
        operator: RawFilterOperator.equalTo,
        value: 7,
        onChanged: onChanged,
        selectedOptions: const [],
        onOptionsChanged: null,
        dates: const [],
        words: RawFilterWords.of(context),
        isInPanel: true,
        onSubmitted: null,
      ),
      entryBuilder: (context, entry) => EditableText(
        controller: entry.controller,
        focusNode: entry.focusNode,
        keyboardType: entry.keyboardType,
        inputFormatters: entry.inputFormatters,
        onChanged: entry.onChanged,
        onEditingComplete: entry.onEditingComplete,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
      ),
      rangeBuilder: (_, start, end) => Row(children: [start, end]),
      dateBuilder: (_) => const SizedBox(),
      optionsBuilder: (_, _) => const SizedBox(),
      searchBuilder: (_) => const SizedBox(),
      yesNoBuilder: (_, _) => const SizedBox(),
    ),
  ),
);

Widget _editor(TextEditingController text, FocusNode focus) => harness(
  Center(
    child: RawMentions(
      editor: RawMentionsEditor(
        changes: text,
        focusNode: focus,
        value: () => text.value,
        rectOf: (_) => const Rect.fromLTWH(300, 290, 14, 14),
        replace: (range, mention) => text.text = text.text.replaceRange(
          range.start,
          range.end,
          mention?.text ?? '',
        ),
      ),
      triggers: const [
        RawMentionTrigger(
          '@',
          options: [RawMentionOption('@Ada', title: 'Ada', value: 1)],
        ),
      ],
      optionBuilder: (context, option, states) => Text(option.title),
      child: plainField(controller: text, focusNode: focus),
    ),
  ),
);

Widget _chart(
  RawChartRangeController range,
  String label, {
  FocusNode? focus,
}) => SizedBox(
  width: 200,
  height: 100,
  child: RawChart(
    semanticLabel: label,
    range: range,
    focusNode: focus,
    series: const [
      RawChartSeries(
        label: 'Visits',
        points: [RawChartPoint(0, 1), RawChartPoint(1, 2), RawChartPoint(2, 3)],
      ),
    ],
    builder: (_, details) => Text('$label ${details.active?.index ?? '-'}'),
  ),
);

void main() {
  testWidgets('A pasted number too large to store leaves the filter alone', (
    tester,
  ) async {
    final changes = <Object?>[];
    await tester.pumpWidget(
      _filter(
        const RawFilterField.number('hours', label: 'Hours'),
        changes.add,
      ),
    );
    final field = find.byType(EditableText);
    await tester.enterText(field, '9' * 309);
    await tester.pump();
    expect(find.text('7'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(changes, isEmpty);
    await tester.enterText(field, '12');
    expect(changes, [12]);
  });

  testWidgets('A text filter with a saved number starts empty', (tester) async {
    final changes = <Object?>[];
    await tester.pumpWidget(
      _filter(const RawFilterField.text('name', label: 'Name'), changes.add),
    );
    final field = find.byType(EditableText);
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    await tester.enterText(field, 'Sam');
    expect(changes, ['Sam']);
  });

  testWidgets(
    'The list closes when another focus node takes over the same document',
    (tester) async {
      final text = TextEditingController();
      final first = FocusNode(), second = FocusNode();
      addTearDown(text.dispose);
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_editor(text, first));
      await tester.enterText(find.byType(EditableText), '@');
      await tester.pump();
      await tester.pump();
      expect(find.text('Ada'), findsOneWidget);

      await tester.pumpWidget(_editor(text, second));
      await tester.pump();
      await tester.pump();
      expect(find.text('Ada'), findsNothing);
    },
  );

  testWidgets('Escape dismisses mentions only in the current document', (
    tester,
  ) async {
    final first = TextEditingController();
    final second = TextEditingController.fromValue(
      const TextEditingValue(
        text: '@',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    final focus = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(_editor(first, focus));
    await tester.enterText(find.byType(EditableText), '@');
    await tester.pump();
    await tester.pump();
    expect(find.text('Ada'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Ada'), findsNothing);

    await tester.pumpWidget(_editor(second, focus));
    await tester.pump();
    await tester.pump();
    expect(find.text('Ada'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(second.text, '@Ada');
    expect(first.text, '@');
  });

  testWidgets('The app can move a tapped point and the user can tap it again', (
    tester,
  ) async {
    final range = RawChartRangeController();
    addTearDown(range.dispose);
    await tester.pumpWidget(harness(Center(child: _chart(range, 'A'))));
    await tester.tap(find.byType(RawChart));
    await tester.pump();
    expect(find.text('A 1'), findsOneWidget);
    range.activeX.value = 2;
    await tester.pump();
    expect(find.text('A 2'), findsOneWidget);
    await tester.tap(find.byType(RawChart));
    await tester.pump();
    expect(range.activeX.value, 1);
    expect(find.text('A 1'), findsOneWidget);
  });

  testWidgets('The app can clear a point selected with the keyboard', (
    tester,
  ) async {
    final range = RawChartRangeController(), focus = FocusNode();
    addTearDown(range.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      harness(Center(child: _chart(range, 'A', focus: focus))),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(find.text('A 0'), findsOneWidget);
    range.activeX.value = null;
    await tester.pump();
    expect(find.text('A -'), findsOneWidget);
  });

  testWidgets('A tapped chart follows the mouse in a second chart', (
    tester,
  ) async {
    final range = RawChartRangeController();
    addTearDown(range.dispose);
    await tester.pumpWidget(
      harness(Column(children: [_chart(range, 'A'), _chart(range, 'B')])),
    );
    final charts = find.byType(RawChart);
    await tester.tap(charts.first);
    await tester.pump();
    expect(find.text('A 1'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getTopLeft(charts.last) + const Offset(180, 50));
    await tester.pump();
    expect(find.text('B 2'), findsOneWidget);
    expect(find.text('A 2'), findsOneWidget);
  });

  testWidgets('Removing a chart leaves the next selection in place', (
    tester,
  ) async {
    final range = RawChartRangeController();
    addTearDown(range.dispose);
    await tester.pumpWidget(harness(Center(child: _chart(range, 'A'))));
    await tester.tap(find.byType(RawChart));
    await tester.pump();
    expect(range.activeX.value, 1);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => range.activeX.value = 2,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(range.activeX.value, 2);
  });

  testWidgets('The contents button follows the new start of the page', (
    tester,
  ) async {
    const inset = ValueKey('inset');
    final page = SizedBox(
      width: 300,
      child: RawContents(
        topBuilder: (context, contents) => RawContentsMenu(
          contents: contents,
          pagePadding: 16,
          buttonBuilder: (_, anchor, margin) => GestureDetector(
            onTap: anchor.toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: const SizedBox(key: inset, height: 40),
            ),
          ),
          overlayBuilder: (_, _) => const SizedBox(height: 100),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 6, right: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final label in ['A', 'B'])
                RawContentsHeading(label: label, child: Text(label)),
            ],
          ),
        ),
      ),
    );
    for (final direction in [
      TextDirection.ltr,
      TextDirection.rtl,
      TextDirection.ltr,
    ]) {
      await tester.pumpWidget(
        harness(Center(child: page), textDirection: direction),
      );
      await tester.pump();
      await tester.pump();
      final button = tester.getRect(find.byKey(inset));
      final heading = tester.getRect(find.text('A'));
      if (direction == TextDirection.ltr) {
        expect(button.left, heading.left);
      } else {
        expect(button.right, heading.right);
      }
    }
  });

  testWidgets('A disabled button field gives its value once on a Mac', (
    tester,
  ) async {
    final city = TextEditingController(text: 'Berlin');
    addTearDown(city.dispose);
    await tester.pumpWidget(
      harness(
        Semantics(
          label: 'City',
          child: RawTextField(
            controller: city,
            enabled: false,
            readOnly: true,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(
        label: 'City',
        value: 'Berlin',
        isButton: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
