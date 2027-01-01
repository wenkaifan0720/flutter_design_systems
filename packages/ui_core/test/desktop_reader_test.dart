// What a screen reader is told in an app on a Mac, Windows and Linux, where
// Flutter keeps live regions, the names of pages and all roles from it.
import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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

// A toaster, a navigator and a live region that comes with [_SwitchState.turn].
Widget _everything() => harness(
  const _Switch(),
  wrap: (context, navigator) => RawToaster(
    toastBuilder: (context, toast) => Text(toast.toast.message),
    child: navigator!,
  ),
);

class _Switch extends StatefulWidget {
  const _Switch();

  @override
  State<_Switch> createState() => _SwitchState();
}

class _SwitchState extends State<_Switch> {
  bool _on = false;

  void turn() => setState(() => _on = true);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      RawButton(
        onPressed: () {},
        builder: (context, states, _) => const Text('Save'),
      ),
      if (_on) _region('Saved'),
    ],
  );
}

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

  // A test may end at any time: nothing may be left that waits to be read.
  for (final (what, show) in <(String, void Function(WidgetTester))>[
    (
      'a toast',
      (tester) => tester
          .state<RawToasterState>(find.byType(RawToaster))
          .show(const RawToast(message: 'Saved')),
    ),
    (
      'an alert',
      (tester) => tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            RawModalDialogRoute<void>(
              isAlert: true,
              builder: (context, details) => const RawAlertDialog(
                title: 'Delete?',
                content: Text('For good.'),
              ),
            ),
          ),
    ),
    (
      'a live region',
      (tester) => tester.state<_SwitchState>(find.byType(_Switch)).turn(),
    ),
  ]) {
    for (final frames in [1, 2, 6]) {
      testWidgets('$what leaves no timer after $frames frames', (tester) async {
        await tester.pumpWidget(_everything());
        await tester.pump();
        show(tester);
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }, variant: desktops);
    }

    testWidgets(
      '$what leaves no timer where the test turns semantics off',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(_everything());
        await tester.pump();
        show(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        semantics.dispose();
        await tester.pump(const Duration(milliseconds: 16));
      },
      semanticsEnabled: false,
      variant: desktops,
    );
  }

  testWidgets('a search says what it does and finds, and nothing twice', (
    tester,
  ) async {
    final answers = <String, Completer<List<String>>>{};
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: RawCombobox<String>(
            search: (query) => query.isEmpty
                ? const <String>[]
                : (answers[query] = Completer()).future,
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
            loadingBuilder: (context) => const Text('…'),
            emptyBuilder: (context) => const Text('No such fruit'),
            errorBuilder: (context, error) =>
                const ExcludeSemantics(child: Text('Offline')),
          ),
        ),
      ),
    );
    Future<List<String>> type(String text) async {
      await tester.enterText(find.byType(EditableText), text);
      await _pass(tester);
      return _said(tester);
    }

    Future<List<String>> then(void Function() answer) async {
      answer();
      await _pass(tester);
      await _pass(tester);
      return _said(tester);
    }

    await type('');
    expect(await type('f'), ['Loading']);
    // The option that Enter takes, too.
    expect(await then(() => answers['f']!.complete(['Fig', 'Kiwi'])), [
      'Search results found',
      'Fig',
    ]);
    expect(await type('fx'), ['Loading']);
    expect(await then(() => answers['fx']!.complete([])), ['No such fruit']);
    expect(await type('fi'), ['Loading']);
    expect(await then(() => answers['fi']!.completeError('offline')), [
      "Couldn't load results",
    ]);
    expect(await type('fig'), ['Loading']);
    expect(await then(() => answers['fig']!.complete(['Fig'])), [
      'Search results found',
      'Fig',
    ]);
  }, variant: desktops);

  testWidgets('a page is read by its first heading as it opens', (
    tester,
  ) async {
    Widget heading(String words) => Semantics(header: true, child: Text(words));
    Route<void> to(Widget page) => RawPageRoute<void>(
      transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
      builder: (context) => page,
    );
    await tester.pumpWidget(
      _page(Column(children: [heading('Parcels'), heading('Today')])),
    );
    await _pass(tester);
    expect(_said(tester), isEmpty);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    unawaited(
      navigator.push(
        to(Column(children: [heading('Delivery'), heading('When')])),
      ),
    );
    await tester.pumpAndSettle();
    await _pass(tester);
    expect(_said(tester), ['Delivery']);

    // The page that was there.
    navigator.pop();
    await tester.pumpAndSettle();
    await _pass(tester);
    expect(_said(tester), isEmpty);

    // A heading that comes to a page later is none of its name.
    final late = ValueNotifier(false);
    addTearDown(late.dispose);
    unawaited(
      navigator.push(
        to(
          ValueListenableBuilder(
            valueListenable: late,
            builder: (context, late, _) => Column(
              children: [
                const Text('Nothing here'),
                if (late) heading('Found'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    late.value = true;
    await _pass(tester);
    expect(_said(tester), isEmpty);
  }, variant: desktops);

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

  testWidgets(
    'the option that Enter takes is heard as one types, and not where a '
    'press opens the list',
    (tester) async {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: RawCombobox<String>(
              options: const ['Lima', 'Lisbon', 'Oslo'],
              semanticLabel: 'City',
              fieldBuilder: (context, field) => SizedBox(
                width: 200,
                child: RawTextField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  onEditingComplete: field.submit,
                ),
              ),
              optionBuilder: (context, option, states) => Text(option),
            ),
          ),
        ),
      );
      List<String> cities() =>
          _said(tester).where(['Lima', 'Lisbon', 'Oslo'].contains).toList();
      await tester.tap(find.byType(EditableText));
      await _pass(tester);
      expect(find.text('Lima'), findsOneWidget);
      expect(cities(), isEmpty);
      // Typing leaves it on the first option, which Enter takes now.
      await tester.enterText(find.byType(EditableText), 'l');
      await _pass(tester);
      expect(cities(), ['Lima']);
      await tester.enterText(find.byType(EditableText), 'lis');
      await _pass(tester);
      expect(cities(), ['Lisbon']);
      // The same one again is heard once.
      await tester.enterText(find.byType(EditableText), 'lisb');
      await _pass(tester);
      expect(cities(), isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pass(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _pass(tester);
      expect(cities(), ['Lisbon']);
    },
    variant: desktops,
  );

  testWidgets(
    'a command palette says how many it finds and which one Enter runs',
    (tester) async {
      await tester.pumpWidget(
        harness(
          RawCommandPalette(
            commands: [
              for (final label in ['Review note', 'Reset note', 'Print'])
                RawCommand(label: label),
            ],
            fieldBuilder: (context, field) => RawTextField(
              controller: field.controller,
              focusNode: field.focusNode,
            ),
            itemBuilder: (context, command, states) => Text(command.label),
          ),
        ),
      );
      await _pass(tester);
      _said(tester);
      await tester.enterText(find.byType(EditableText), 're');
      await _pass(tester);
      expect(_said(tester), ['2 results. Reset note']);
      await tester.enterText(find.byType(EditableText), 'rev');
      await _pass(tester);
      expect(_said(tester), ['1 result. Review note']);
      await tester.enterText(find.byType(EditableText), 'pri');
      await _pass(tester);
      expect(_said(tester), ['Print']);
    },
    variant: desktops,
  );

  // What each of them reads by itself was heard from NVDA and VoiceOver.
  testWidgets('a page\'s name is read once', (tester) async {
    await tester.pumpWidget(_page(const SizedBox()));
    await _pass(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    final words = TextEditingController();
    final focus = FocusNode();
    addTearDown(words.dispose);
    addTearDown(focus.dispose);
    for (final (inIt, child, byItself)
        in <(String, Widget, List<TargetPlatform>)>[
          (
            'a button',
            RawButton(
              autofocus: true,
              onPressed: () {},
              builder: (context, states, _) => const Text('Done'),
            ),
            [TargetPlatform.windows, TargetPlatform.macOS],
          ),
          // The keyboard stands on the name itself.
          (
            'words',
            const Text('Ink, 12 bottles'),
            desktops.values.toList(),
          ),
          (
            'a field',
            SizedBox(
              width: 200,
              child: EditableText(
                autofocus: true,
                controller: words,
                focusNode: focus,
                style: const TextStyle(fontSize: 14),
                cursorColor: const Color(0xFF000000),
                backgroundCursorColor: const Color(0xFF808080),
              ),
            ),
            [TargetPlatform.windows],
          ),
        ]) {
      unawaited(
        navigator.push(
          RawModalDialogRoute<void>(
            builder: (context, details) => Semantics(
              container: true,
              explicitChildNodes: true,
              namesRoute: true,
              label: 'Delivery note',
              child: child,
            ),
          ),
        ),
      );
      await _pass(tester);
      expect(_said(tester), [
        if (!byItself.contains(defaultTargetPlatform)) 'Delivery note',
      ], reason: inIt);
      navigator.pop();
      await _pass(tester, 1000);
    }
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

  // A palette's field describes itself by what is in it: nobody in there may
  // ask it to.
  testWidgets('a hint is said once in a field within a label within a field', (
    tester,
  ) async {
    Widget field(Widget child, [String? name]) => RawInputDecorator(
      labelText: name,
      builder: (context, parts) => parts.control,
      child: child,
    );
    Widget label(Widget child, [String? name]) =>
        Semantics(container: true, label: name, child: child);
    Widget entry(RawComboboxField? palette) => RawTextField(
      controller: palette?.controller,
      focusNode: palette?.focusNode,
      hintText: 'Find',
    );
    final shapes = <String, Widget Function(RawComboboxField? palette)>{
      'a field': (p) => field(entry(p)),
      'a label in a field': (p) => field(label(entry(p))),
      'a named label in a field': (p) => field(label(entry(p), 'Find')),
      'a label in a named field': (p) => field(label(entry(p)), 'Find'),
      'three deep': (p) => field(label(field(label(field(label(entry(p))))))),
      'three deep, a field named': (p) =>
          field(label(field(label(field(label(entry(p)))), 'Find'))),
      'in a named field with a button': (p) => field(
        SizedBox(
          width: 300,
          child: Row(
            children: [
              Expanded(child: entry(p)),
              RawButton(
                onPressed: () {},
                builder: (context, states, _) => const Text('Clear'),
              ),
            ],
          ),
        ),
        'Find',
      ),
      'in a dialog of that name': (p) => Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Find',
        child: field(label(entry(p))),
      ),
    };
    for (final inPalette in [false, true]) {
      for (final MapEntry(key: what, value: page) in shapes.entries) {
        await tester.pumpWidget(
          harness(
            KeyedSubtree(
              key: UniqueKey(),
              child: inPalette
                  ? RawCommandPalette(
                      commands: const [],
                      fieldBuilder: (context, palette) => page(palette),
                      itemBuilder: (context, command, states) =>
                          Text(command.label),
                    )
                  : page(null),
            ),
          ),
        );
        final reason = '$what, in a palette: $inPalette';
        expect(tester.takeException(), isNull, reason: reason);
        var node = tester.getSemantics(find.byType(EditableText));
        while (node.isMergedIntoParent) {
          node = node.parent!;
        }
        expect(node.getSemanticsData().label, 'Find', reason: reason);
      }
    }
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
