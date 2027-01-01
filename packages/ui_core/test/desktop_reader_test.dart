// What a screen reader is told in an app on a Mac, Windows and Linux, where
// Flutter keeps live regions, the names of pages and all roles from it.
import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// What was announced since the last time.
List<String> _said(WidgetTester tester) => [
  for (final one in tester.takeAnnouncements()) one.message,
];

Future<void> _pass(WidgetTester tester, [int milliseconds = 400]) async {
  // The focus, and then what is said of it.
  await tester.pump();
  await tester.pump();
  await tester.pump(Duration(milliseconds: milliseconds));
  await tester.pump();
}

SemanticsData _of(WidgetTester tester, String name) =>
    tester.getSemantics(find.bySemanticsLabel(name)).getSemanticsData();

// A button, by which ui_core begins to listen, and [child].
Widget _page(Widget child) => harness(
  Column(
    children: [
      RawButton(
        onPressed: () {},
        builder: (context, states, _) => const Text('Save'),
      ),
      child,
    ],
  ),
);

Widget _region(String words) =>
    Semantics(container: true, liveRegion: true, child: Text(words));

void main() {
  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  const others = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  group('a live region', () {
    testWidgets('is read as it comes and as it changes', (tester) async {
      await tester.pumpWidget(_page(const SizedBox()));
      await tester.pumpWidget(_page(Column(children: [_region('Offline')])));
      await _pass(tester);
      expect(_said(tester), ['Offline']);

      await tester.pumpWidget(
        _page(Column(children: [_region('Offline'), _region('Saved')])),
      );
      await _pass(tester);
      expect(_said(tester), ['Saved']);

      // A count: only where it rests.
      for (var i = 1; i < 6; i++) {
        await tester.pumpWidget(
          _page(Column(children: [_region('Offline'), _region('$i of 9')])),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_said(tester), isEmpty);
      await _pass(tester);
      expect(_said(tester), ['5 of 9']);

      await tester.pumpWidget(_page(const SizedBox()));
      await _pass(tester);
      expect(_said(tester), isEmpty);
    }, variant: desktops);

    testWidgets('of a part that announces by itself is read once', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: RawCombobox<String>(
              search: (query) => throw StateError('offline'),
              semanticLabel: 'Fruit',
              fieldBuilder: (context, field) => SizedBox(
                width: 200,
                child: EditableText(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  style: const TextStyle(fontSize: 14),
                  cursorColor: const Color(0xFF000000),
                  backgroundCursorColor: const Color(0xFF808080),
                ),
              ),
              optionBuilder: (context, option, states) => Text(option),
              errorBuilder: (context, error) =>
                  const ExcludeSemantics(child: Text('Offline')),
            ),
          ),
        ),
      );
      await _pass(tester);
      _said(tester);
      await tester.enterText(find.byType(EditableText), 'fi');
      await _pass(tester);
      await _pass(tester);
      expect(tester.takeException(), anyOf(isNull, isStateError));
      expect(_said(tester).where((words) => words.contains('load')), [
        "Couldn't load results",
      ]);
    }, variant: desktops);

    testWidgets('leaves no timer to a test that ends before it is read', (
      tester,
    ) async {
      await tester.pumpWidget(_page(const SizedBox()));
      await tester.pumpWidget(_page(_region('Saved')));
      await tester.pump();
    }, variant: desktops);

    testWidgets('is the engine\'s own on a phone', (tester) async {
      await tester.pumpWidget(_page(const SizedBox()));
      await tester.pumpWidget(_page(_region('Saved')));
      await _pass(tester);
      expect(_said(tester), isEmpty);
    }, variant: others);

    testWidgets('of a toast is read once', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox.expand(),
          wrap: (context, navigator) => RawToaster(
            toastBuilder: (context, toast) => Text(toast.toast.message),
            child: navigator!,
          ),
        ),
      );
      final toaster = tester.state<RawToasterState>(find.byType(RawToaster));
      toaster.show(const RawToast(message: 'Revision 1 saved'));
      await _pass(tester);
      expect(_said(tester), ['Revision 1 saved']);
      await _pass(tester, 5000);
      await _pass(tester, 2000);
      expect(_said(tester), isEmpty);
    }, variant: desktops);
  });

  testWidgets('an alert is read as it opens', (tester) async {
    await tester.pumpWidget(_page(const SizedBox()));
    await _pass(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    Future<void> open({bool isAlert = true, bool hasButton = true}) async {
      unawaited(
        navigator.push(
          RawModalDialogRoute<void>(
            isAlert: isAlert,
            builder: (context, details) => RawAlertDialog(
              title: 'Delete this photo?',
              content: const Text('It stays in the bin for 30 days.'),
              actions: [
                if (hasButton)
                  RawDialogAction(label: 'Delete', onPressed: details.close),
              ],
            ),
          ),
        ),
      );
      await _pass(tester);
    }

    Tristate focused(String name) =>
        _of(tester, name).flagsCollection.isFocused;

    // The keyboard is on its button, which is read by itself.
    await open();
    expect(focused('Delete'), Tristate.isTrue);
    expect(_said(tester), [
      'Delete this photo?\nIt stays in the bin for 30 days.',
    ]);
    navigator.pop();
    await _pass(tester, 1000);
    expect(_said(tester), isEmpty, reason: 'nothing it covered is new');

    // With no button it is on the name, and the rest is read after that.
    await open(hasButton: false);
    expect(focused('Delete this photo?'), Tristate.isTrue);
    expect(_said(tester), ['It stays in the bin for 30 days.']);
    navigator.pop();
    await _pass(tester, 1000);

    // Of a dialog that is no alert, the name.
    await open(isAlert: false);
    expect(_said(tester), ['Delete this photo?']);
  }, variant: desktops);

  testWidgets('a tab and a menu item are buttons, which can be pressed', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        Column(
          children: [
            for (final role in [RawButtonRole.tab, RawButtonRole.menuItem])
              RawButton(
                role: role,
                selected: role == RawButtonRole.tab,
                semanticLabel: role.name,
                onPressed: () {},
                builder: (context, states, _) =>
                    const SizedBox.square(dimension: 40),
              ),
          ],
        ),
      ),
    );
    final isDesktop = desktops.values.contains(defaultTargetPlatform);
    for (final name in ['tab', 'menuItem']) {
      expect(_of(tester, name).flagsCollection.isButton, isDesktop);
    }
    tester.takeException();
  }, variant: TargetPlatformVariant.all());

  testWidgets('a field whose hint is its name is called so once', (
    tester,
  ) async {
    Widget field(String name) => harness(
      Semantics(
        key: ValueKey(name),
        container: true,
        label: name,
        child: const RawTextField(hintText: 'Email'),
      ),
    );
    await tester.pumpWidget(field('Email'));
    SemanticsData data() =>
        tester.getSemantics(find.byType(EditableText)).getSemanticsData();
    expect(data().label, 'Email');
    await tester.pumpWidget(field('Your address'));
    expect(data().label, 'Your address\nEmail');
    await tester.enterText(find.byType(EditableText), 'a');
    await tester.pump();
    expect(data().label, 'Your address');
  });

  testWidgets('the days are named by their month, whatever its header is', (
    tester,
  ) async {
    final days = RawCalendarController(
      firstDate: DateTime(2025),
      lastDate: DateTime(2027),
      initialMonth: DateTime(2026, 11),
      currentDate: DateTime(2026, 11, 3),
    );
    addTearDown(days.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    for (final isButton in [false, true]) {
      await tester.pumpWidget(
        harness(
          RawCalendarDatePicker(
            controller: days,
            focusNode: focus,
            dayBuilder: (context, day, states) => Text(day.label),
            headerBuilder: (context, header) => isButton
                ? RawButton(
                    onPressed: () {},
                    builder: (context, states, _) => Text(header.label),
                  )
                : Text(header.label),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      final named = find.semantics
          .byPredicate(
            (node) =>
                node.getSemanticsData().flagsCollection.isFocused ==
                Tristate.isTrue,
          )
          .evaluate()
          .single;
      expect(named.label, 'November 2026');
    }
  });

  testWidgets('a row of a table says what its cells are', (tester) async {
    final rows = RawDataTableController<List<String>>(
      rows: [
        ['A-104', '\$48', ''],
        ['A-105', '\$9', 'Paid'],
      ],
      columns: [
        for (final title in ['Order', 'Total', 'State'])
          RawDataColumn(id: title, label: title),
      ],
    );
    addTearDown(rows.dispose);
    await tester.pumpWidget(
      harness(
        RawDataTable<List<String>>(
          controller: rows,
          headerBuilder: (context, column, sort, states) => Text(column.label),
          cellBuilder: (context, row, column) {
            final cell = Text(row[rows.columns.indexOf(column)]);
            return column.id == 'Total' ? Expanded(child: cell) : cell;
          },
          rowBuilder: (context, row, cells) => Row(children: cells),
        ),
      ),
    );
    String row(String name) =>
        tester.getSemantics(find.text(name)).getSemanticsData().label;
    expect(row('A-104'), 'A-104\nTotal \$48');
    expect(row('A-105'), 'A-105\nTotal \$9\nState Paid');
  }, variant: TargetPlatformVariant.all());
}
