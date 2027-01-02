// ExpressiveFilterEditor: its bar, its panel and its sheet on a phone, by finger,
// mouse, keys and screen reader.
import 'dart:async';

import 'package:flutter/rendering.dart'
    show SemanticsNode, SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/parts/state_container.dart'
    show ExpressiveFieldFrame, ExpressiveStateContainer;
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawFilterRows,
        RawRovingFocusGroup,
        RawRovingFocusItem,
        RawTextField;
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

const _fields = <RawFilterField<Object?>>[
  RawFilterField.text('title', label: 'Title'),
  RawFilterField.date('due', label: 'Due date'),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: [
      RawFilterOption('guide', 'Field guide'),
      RawFilterOption('shop', 'Workshop'),
      RawFilterOption('studio', 'Open studio'),
    ],
  ),
  RawFilterField.number('hours', label: 'Hours'),
  RawFilterField.money('fee', label: 'Fee', currency: 'EUR'),
  RawFilterField.yesNo('done', label: 'Done'),
];

const _project = RawFilterCondition('project', RawFilterOperator.anyOf, {
  'guide',
});
const _due = RawFilterCondition(
  'due',
  RawFilterOperator.before,
  RawFilterDate.weekday(DateTime.friday),
);
const _hours = RawFilterCondition('hours', RawFilterOperator.greaterThan, 2);

// A Friday.
final _today = DateTime(2026, 11, 20);

class _App extends StatefulWidget {
  const _App({
    super.key,
    this.fields = _fields,
    this.filters = const [],
    this.isPanel = false,
    this.direction = TextDirection.ltr,
    this.textScale = 1,
    this.enabled = true,
    this.locale,
  });

  final List<RawFilterField<Object?>> fields;
  final List<RawFilter> filters;
  final bool isPanel;
  final TextDirection direction;
  final double textScale;
  final bool enabled;
  final Locale? locale;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  late RawFilterGroup filter = RawFilterGroup.all(widget.filters);

  @override
  Widget build(BuildContext context) {
    final onChanged = widget.enabled
        ? (RawFilterGroup next) => setState(() => filter = next)
        : null;
    return ExpressiveApp(
      locale: widget.locale,
      supportedLocales: const [Locale('en', 'US'), Locale('ja')],
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(widget.textScale)),
        child: Directionality(textDirection: widget.direction, child: app!),
      ),
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: widget.isPanel
            ? ExpressiveFilterEditor.panel(
                fields: widget.fields,
                filter: filter,
                currentDate: _today,
                onChanged: onChanged,
              )
            : ExpressiveFilterEditor(
                fields: widget.fields,
                filter: filter,
                currentDate: _today,
                onChanged: onChanged,
              ),
      ),
    );
  }
}

const _phone = Size(390, 844);
const _desk = Size(1280, 800);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

RawFilterGroup _filter(WidgetTester tester) =>
    tester.state<_AppState>(find.byType(_App)).filter;

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

// Scrolls the bar of a phone to [label].
Future<void> _reach(WidgetTester tester, String label) async {
  await Scrollable.ensureVisible(
    tester.element(find.text(label)),
    alignment: .5,
  );
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// A popover or a phone's sheet.
final _surface = find.byWidgetPredicate(
  (w) =>
      w is ExpressivePopoverSurface ||
      w.key == ExpressiveBottomSheet.containerKey,
);

// The buttons that remove a condition or a group.
final _bins = find.ancestor(
  of: find.byIcon(ExpressiveSymbols.delete),
  matching: find.byType(ExpressiveIconButton),
);

Finder _named(String label) => find.byWidgetPredicate(
  (w) =>
      w is Semantics && w.properties.label == label ||
      w is RawButton && w.semanticLabel == label,
);

// What people type in. A select has a text field too, which only shows.
final _entry = find.byWidgetPredicate((w) => w is EditableText && !w.readOnly);

// Whether the row with [label] in a list is filled or has its box ticked.
bool _isChosen(WidgetTester tester, String label) {
  final row = find
      .ancestor(of: find.text(label), matching: find.byType(RawButton))
      .first;
  final box = find.descendant(
    of: row,
    matching: find.byType(ExpressiveCheckbox),
  );
  if (box.evaluate().isNotEmpty) {
    return tester.widget<ExpressiveCheckbox>(box).value!;
  }
  return tester
      .widget<ExpressiveStateContainer>(
        find.descendant(
          of: row,
          matching: find.byType(ExpressiveStateContainer),
        ),
      )
      .states
      .contains(WidgetState.selected);
}

Future<void> _mirrors(
  WidgetTester tester,
  Widget Function(TextDirection direction) build,
  List<Finder> parts,
) async {
  Future<List<Rect>> lay(TextDirection direction) async {
    await tester.pumpWidget(build(direction));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return [for (final part in parts) tester.getRect(part)];
  }

  final ltr = await lay(TextDirection.ltr);
  final rtl = await lay(TextDirection.rtl);
  for (final (i, rect) in ltr.indexed) {
    expect(_desk.width - rtl[i].right, closeTo(rect.left, .5), reason: '$i');
    expect(rtl[i].size.width, closeTo(rect.width, .5), reason: '$i');
  }
}

void main() {
  setUpAll(() => loadFontManifest(package: 'material_expressive_ui'));

  testWidgets('a condition is put together in a popover, and changed by its '
      'chip', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App());
    await _press(tester, 'Add filter');
    final list = tester.getRect(find.byType(RawRovingFocusGroup).last);
    expect(list.width, lessThan(260), reason: 'no wider than a menu');
    await _press(tester, 'Project');
    expect(find.byType(ExpressiveBottomSheet), findsNothing);
    expect(_filter(tester).filters, isEmpty, reason: 'not whole yet');
    await _press(tester, 'Field guide');
    expect(_filter(tester).filters, [_project]);
    await _press(tester, 'Workshop');
    expect(
      _filter(tester),
      const RawFilterGroup.all([
        RawFilterCondition('project', RawFilterOperator.anyOf, {
          'guide',
          'shop',
        }),
      ]),
    );
    expect(find.byType(ExpressiveCheckbox), findsNWidgets(3));
    expect(_isChosen(tester, 'Workshop'), isTrue);
    expect(_isChosen(tester, 'Open studio'), isFalse);
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Open studio'), findsNothing);

    await _press(tester, 'Project: Field guide or Workshop');
    await _press(tester, 'is');
    await _press(tester, 'is not');
    expect(find.text('Project: not Field guide or Workshop'), findsOne);
    await tester.tapAt(const Offset(1200, 700));
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.delete);
    expect(_filter(tester).filters, isEmpty);
  });

  testWidgets('a number counts at every key, and its text stays as typed', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_hours]));
    await _press(tester, 'Hours: more than 2');
    Object? value() =>
        (_filter(tester).filters.single as RawFilterCondition).value;
    String typed() => tester.widget<EditableText>(_entry).controller.text;
    for (final (text, number) in [
      ('1', 1),
      ('1.', 1),
      ('1.2', 1.2),
      ('1.25', 1.25),
    ]) {
      await tester.enterText(_entry, text);
      await tester.pump();
      expect(value(), number, reason: text);
      expect(typed(), text);
    }
    // Empty, it asks for nothing until there is a number again.
    await tester.enterText(_entry, '');
    await tester.pump();
    expect(typed(), '');
    await tester.enterText(_entry, '4');
    await tester.pump();
    expect(value(), 4);
  });

  testWidgets('a long field name has the room that the operator leaves', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(
      const _App(
        fields: [RawFilterField.number('hours', label: 'Estimated')],
        filters: [RawFilterCondition('hours', RawFilterOperator.equalTo, 2)],
      ),
    );
    await _press(tester, 'Estimated: 2');
    final name = tester
        .state<EditableTextState>(find.text('Estimated'))
        .renderEditable;
    expect(
      name.size.width,
      greaterThanOrEqualTo(name.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('a typed number still counts after the condition closes', (
    tester,
  ) async {
    for (final size in [_desk, _phone]) {
      _window(tester, size);
      await tester.pumpWidget(_App(key: ValueKey(size)));
      await _press(tester, 'Add filter');
      await _press(tester, 'Hours');
      await tester.enterText(_entry, '2.5');
      await tester.pump();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(_entry, findsNothing);
      expect(_filter(tester).filters, [
        const RawFilterCondition('hours', RawFilterOperator.equalTo, 2.5),
      ], reason: '$size');
    }
  });

  testWidgets('a whole number stays whole, and an amount has its currency', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_hours]));
    await _press(tester, 'Hours: more than 2');
    await tester.enterText(_entry, '3');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(_entry, findsNothing, reason: 'Enter closes it');
    expect(
      (_filter(tester).filters.single as RawFilterCondition).value,
      isA<int>().having((v) => v, 'value', 3),
    );
    await _press(tester, 'Add filter');
    await _press(tester, 'Fee');
    await tester.enterText(_entry, '12.5');
    await tester.pumpAndSettle();
    expect(
      (_filter(tester).filters.last as RawFilterCondition).value,
      const RawMoney(1250, 'EUR'),
    );
    expect(find.text('€'), findsOne);
  });

  testWidgets('a date has its names beside the calendar, and the chosen one is '
      'in view', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_due]));
    await _press(tester, 'Due date: before Friday');
    expect(find.text('Yesterday'), findsOne);
    final name = tester.getRect(find.text('Friday'));
    final calendar = tester.getRect(find.byType(ExpressiveCalendar));
    expect(name.right, lessThan(calendar.left));
    expect(calendar.expandToInclude(name).height, calendar.height);
    await tester.tap(
      find.descendant(
        of: find.byType(ExpressiveCalendar),
        matching: find.text('24'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      (_filter(tester).filters.single as RawFilterCondition).value,
      RawFilterDate.day(DateTime(2026, 11, 24)),
    );
    await _key(tester, LogicalKeyboardKey.escape);

    // Far down in the list.
    await tester.pumpWidget(
      const _App(
        key: ValueKey('far'),
        filters: [
          RawFilterCondition(
            'due',
            RawFilterOperator.equalTo,
            RawFilterDate.thisYear(),
          ),
        ],
      ),
    );
    await _press(tester, 'Due date: this year');
    expect(find.text('This year').hitTestable(), findsOne);
  });

  testWidgets(
    'the first name of a date stands on the line of the month',
    (tester) async {
      _window(tester, _desk);
      await tester.pumpWidget(
        const _App(
          filters: [
            RawFilterCondition(
              'due',
              RawFilterOperator.equalTo,
              RawFilterDate.today(),
            ),
          ],
        ),
      );
      await _press(tester, 'Due date: today');
      expect(
        tester.getCenter(find.text('Today')).dy,
        moreOrLessEquals(
          tester.getCenter(find.text('November 2026')).dy,
          epsilon: 2,
        ),
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  for (final (name, size, platform) in [
    ('a desktop', _desk, TargetPlatform.macOS),
    ('a phone', _phone, TargetPlatform.iOS),
  ]) {
    testWidgets('the dates asked for most are in sight on $name', (
      tester,
    ) async {
      _window(tester, size);
      await tester.pumpWidget(
        const _App(
          filters: [
            RawFilterCondition(
              'due',
              RawFilterOperator.equalTo,
              RawFilterDate.today(),
            ),
          ],
        ),
      );
      await _press(tester, 'Due date: today');
      for (final date in ['Today', 'Tomorrow', 'This week', 'Next week']) {
        expect(find.text(date).hitTestable(), findsOne, reason: date);
      }
      // For a finger the next ones are a swipe away.
      if (platform == TargetPlatform.macOS) {
        expect(find.text('Last 7 days').hitTestable(), findsOne);
      }
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('on a phone a condition opens in a sheet, and its button there '
      'removes it', (tester) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App(filters: [_project, _due]));
    await _reach(tester, 'Due date: before Friday');
    await _press(tester, 'Due date: before Friday');
    final sheet = tester.getRect(_surface);
    expect(sheet.bottom, greaterThan(_phone.height - 40));
    final month = tester.getRect(find.byType(ExpressiveCalendar));
    final sunday = tester.getRect(find.text('15'));
    final saturday = tester.getRect(find.text('21'));
    expect(
      (saturday.center.dx - sunday.center.dx) / 6,
      greaterThanOrEqualTo(40),
      reason: 'a finger has room for a day',
    );
    expect(month.center.dx, closeTo(_phone.width / 2, 1));
    await tester.ensureVisible(find.text('Delete'));
    await tester.pumpAndSettle();
    await _press(tester, 'Delete');
    expect(_surface, findsNothing);
    expect(_filter(tester).filters, [_project]);

    await _press(tester, 'Add filter');
    for (final element in find.byType(RawRovingFocusItem).evaluate()) {
      expect(element.size!.height, greaterThanOrEqualTo(32));
    }
    expect(tester.getTopLeft(find.text('Title')).dx, 16);
  });

  testWidgets('a sheet has the name of what it changes', (tester) async {
    _window(tester, _phone);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(filters: [_project]));
    await _press(tester, 'Project: Field guide');
    final names = <String>[];
    void visit(SemanticsNode node) {
      if (node.flagsCollection.namesRoute) names.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(_surface).owner!.rootSemanticsNode!);
    expect(names, ['Project: Field guide']);
    semantics.dispose();
  });

  testWidgets('on a phone a panel takes another condition from a sheet', (
    tester,
  ) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App(isPanel: true, filters: [_hours]));
    await _press(tester, 'Add filter');
    final sheet = _surface;
    expect(sheet, findsOne);
    expect(tester.getRect(sheet).bottom, _phone.height);
    await _press(tester, 'Done');
    expect(sheet, findsNothing);
    expect(find.text('Yes'), findsOne, reason: 'it is open in the panel');
  });

  testWidgets(
    'on a phone the field and the operator change in a sheet of their own',
    (tester) async {
      _window(tester, _phone);
      await tester.pumpWidget(const _App(filters: [_hours]));
      await _press(tester, 'Hours: more than 2');
      await _press(tester, 'more than');
      await _press(tester, 'at least');
      expect(_filter(tester).filters, [
        const RawFilterCondition('hours', RawFilterOperator.atLeast, 2),
      ]);
      expect(_surface, findsOne, reason: 'the sheet stays');
      final semantics = tester.ensureSemantics();
      await tester.pump();
      for (final (label, value) in [
        ('Field', 'Hours'),
        ('Condition', 'at least'),
      ]) {
        expect(
          find.semantics.byLabel(label).evaluate().single,
          isSemantics(value: value, hasTapAction: true, hasExpandedState: true),
        );
      }
      semantics.dispose();
    },
  );

  testWidgets('a panel has a condition in one row, and below each other where '
      'there is no room', (tester) async {
    Future<List<Rect>> lay(Size size) async {
      _window(tester, size);
      await tester.pumpWidget(
        _App(
          key: ValueKey(size),
          isPanel: true,
          filters: const [
            _hours,
            RawFilterGroup.any([_project, _due]),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      return [
        tester.getRect(find.text('Hours')),
        tester.getRect(find.text('more than')),
        tester.getRect(_entry.first),
      ];
    }

    final wide = await lay(_desk);
    expect(wide[1].left, greaterThan(wide[0].right));
    expect(wide[2].left, greaterThan(wide[1].right));
    expect((wide[2].center.dy - wide[0].center.dy).abs(), lessThan(3));
    for (final size in [_phone, const Size(620, 800)]) {
      final narrow = await lay(size);
      expect(narrow[2].top, greaterThan(narrow[0].bottom), reason: '$size');
    }
    expect(find.text('Any of these'), findsOne);
    expect(find.text('Add group'), findsOne, reason: 'one level of groups');
  });

  testWidgets(
    'by keys alone: to the list and into it, by a letter, back to the '
    'chip, and the last one away',
    (tester) async {
      _window(tester, _desk);
      await tester.pumpWidget(const _App(filters: [_project]));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text('Hours'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD, character: 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyO, character: 'o');
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Done: Yes'), findsOne);
      // From the button that adds to the last condition, and then it goes.
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_filter(tester).filters, hasLength(2));
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_filter(tester).filters, [_project]);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_filter(tester).filters, isEmpty);
    },
  );

  testWidgets('a screen reader hears a condition as a sentence, and each '
      'control by its name', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(filters: [_project]));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Project: Field guide')),
      isSemantics(
        label: 'Project: Field guide',
        isButton: true,
        hasTapAction: true,
        hasExpandedState: true,
      ),
    );
    expect(
      find.semantics.byLabel('Remove Project: Field guide').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    await _press(tester, 'Project: Field guide');
    for (final (label, value) in [('Field', 'Project'), ('Condition', 'is')]) {
      expect(
        find.semantics.byLabel(label).evaluate().single,
        isSemantics(value: value, hasTapAction: true, hasExpandedState: true),
      );
    }
    expect(
      find.semantics.byLabel('Field guide').evaluate().single,
      isSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    await _press(tester, 'Project');
    await _press(tester, 'Hours');
    expect(
      find.semantics
          .byLabel('Hours')
          .evaluate()
          .where((node) => node.flagsCollection.isTextField),
      hasLength(1),
    );
    semantics.dispose();
  });

  testWidgets('in a panel a screen reader hears the name of a field with '
      'several choices', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(isPanel: true, filters: [_project]));
    await tester.pumpAndSettle();
    expect(
      find.semantics
          .byLabel('Project')
          .evaluate()
          .where((node) => node.flagsCollection.isTextField),
      hasLength(1),
    );
    semantics.dispose();
  });

  testWidgets('right to left it is mirrored', (tester) async {
    _window(tester, _desk);
    await _mirrors(
      tester,
      (direction) => _App(
        key: ValueKey(direction),
        direction: direction,
        filters: const [_project, _hours],
      ),
      [
        find.text('Project: Field guide'),
        _named('Remove Project: Field guide').first,
        find.text('Hours: more than 2'),
        find.text('Add filter'),
      ],
    );
    await _mirrors(
      tester,
      (direction) => _App(
        key: ValueKey((direction, 'panel')),
        direction: direction,
        isPanel: true,
        filters: const [_project, _hours],
      ),
      [
        find.byType(ExpressiveSelect<int>).at(2),
        _named('Remove Hours: more than 2').first,
        find.text('Add group'),
      ],
    );
  });

  testWidgets('at twice the text size everything fits, in a bar and a panel on '
      'a small phone', (tester) async {
    _window(tester, const Size(320, 700));
    const all = <RawFilter>[
      RawFilterCondition('title', RawFilterOperator.contains, 'moss'),
      _project,
      _due,
      RawFilterCondition('hours', RawFilterOperator.between, (1, 2)),
      RawFilterCondition('done', RawFilterOperator.equalTo, true),
    ];
    await tester.pumpWidget(const _App(textScale: 2, filters: all));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in [
      'Project: Field guide',
      'Due date: before Friday',
      'Hours: 1 to 2',
    ]) {
      await _reach(tester, label);
      await _press(tester, label);
      expect(_surface, findsOne, reason: label);
      expect(tester.takeException(), isNull, reason: label);
      await _key(tester, LogicalKeyboardKey.escape);
    }
    await tester.pumpWidget(
      const _App(
        key: ValueKey('panel'),
        textScale: 2,
        isPanel: true,
        filters: all,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('out of use, nothing opens and nothing goes', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_project], enabled: false));
    await _press(tester, 'Project: Field guide');
    await _press(tester, 'Add filter');
    expect(find.text('Open studio'), findsNothing);
    expect(find.text('Hours'), findsNothing);
    expect(_named('Remove Project: Field guide'), findsNothing);
    expect(_filter(tester).filters, [_project]);
  });

  testWidgets('Tab stops at a chip once, and its cross is no button that '
      'opens', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(filters: [_project]));
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.tab);
    // On the button that adds: Backspace goes to the last chip.
    await _key(tester, LogicalKeyboardKey.backspace);
    expect(_filter(tester).filters, [_project]);
    expect(
      find.semantics.byLabel('Remove Project: Field guide').evaluate().single,
      isSemantics(hasExpandedState: false, isButton: true),
    );
    await _key(tester, LogicalKeyboardKey.backspace);
    expect(_filter(tester).filters, isEmpty);
    semantics.dispose();
  });

  testWidgets('a chip looks pressed as long as what it opened is open', (
    tester,
  ) async {
    _window(tester, _desk);
    Color fill(String label) => tester
        .widget<ExpressiveSurface>(
          find
              .descendant(
                of: find.widgetWithText(ExpressiveChip, label),
                matching: find.byType(ExpressiveSurface),
              )
              .first,
        )
        .color;
    await tester.pumpWidget(const _App(filters: [_project]));
    final colors = ExpressiveThemeData.baseline().colors;
    for (final (label, atRest) in [
      ('Project: Field guide', colors.secondaryContainer),
      ('Add filter', fill('Add filter')),
    ]) {
      expect(fill(label), atRest);
      await _press(tester, label);
      expect(fill(label), isNot(atRest), reason: label);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(fill(label), atRest);
    }
  });

  testWidgets(
    'the fields of a row are as high as each other',
    (tester) async {
      _window(tester, _desk);
      await tester.pumpWidget(
        const _App(isPanel: true, filters: [_hours, _due, _project]),
      );
      await tester.pumpAndSettle();
      final height = tester
          .getSize(find.byType(ExpressiveSelect<int>).first)
          .height;
      expect(
        {
          for (final element in find.byType(ExpressiveFieldFrame).evaluate())
            element.size!.height,
        },
        {height},
      );
      expect(
        {
          for (final element in find.byType(ExpressiveFieldFrame).evaluate())
            tester
                .widget<ExpressiveSurface>(
                  find
                      .descendant(
                        of: find.byElementPredicate((e) => e == element),
                        matching: find.byType(ExpressiveSurface),
                      )
                      .first,
                )
                .shape,
        },
        hasLength(1),
        reason: 'and have the same corners',
      );
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getCenter(_bins.at(i)).dy,
          tester.getCenter(find.byType(ExpressiveSelect<int>).at(1 + 2 * i)).dy,
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'yes and no stand on the line of the fields beside them',
    (tester) async {
      _window(tester, _desk);
      await tester.pumpWidget(
        const _App(
          isPanel: true,
          filters: [
            RawFilterCondition('done', RawFilterOperator.equalTo, true),
          ],
        ),
      );
      expect(
        tester.getCenter(find.text('Yes')).dy,
        moreOrLessEquals(tester.getCenter(find.text('Done')).dy, epsilon: 1),
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  testWidgets('a finger has room for the name of a date', (tester) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App(filters: [_due]));
    await _press(tester, 'Due date: before Friday');
    final chips = find.descendant(
      of: find.byType(RawFilterRows),
      matching: find.byType(ExpressiveChip),
    );
    expect(chips, findsWidgets);
    for (final element in chips.evaluate()) {
      expect(element.size!.height, 48);
    }
  });

  testWidgets('the chosen date is marked', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_due]));
    await _press(tester, 'Due date: before Friday');
    const names = ['Yesterday', 'Thursday', 'Friday', 'Saturday', 'This week'];
    expect(
      [
        for (final name in names)
          if (_isChosen(tester, name)) name,
      ],
      ['Friday'],
    );
    expect(
      {for (final name in names) tester.getTopLeft(find.text(name)).dx},
      hasLength(1),
      reason: 'the names stand below each other',
    );
  });

  testWidgets('many choices are searched, and a search that fails can be tried '
      'again', (tester) async {
    _window(tester, _desk);
    final asked = <String>[];
    var fails = true;
    final answer = Completer<List<RawFilterOption>>();
    await tester.pumpWidget(
      _App(
        fields: [
          RawFilterField.choice(
            'person',
            label: 'Person',
            search: (query) async {
              asked.add(query);
              if (query.isEmpty) return const [];
              if (fails) throw StateError('no network');
              return answer.future;
            },
          ),
        ],
      ),
    );
    await _press(tester, 'Add filter');
    await _press(tester, 'Person');
    await tester.enterText(_entry, 'mi');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(_entry, 'mir');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(asked, contains('mir'));
    expect(asked, isNot(contains('mi')), reason: 'it waits for a pause');
    expect(find.text("Couldn't load results"), findsOne);
    fails = false;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ExpressiveCircularProgressIndicator), findsOne);
    answer.complete(const [RawFilterOption('mira', 'Mira Holt')]);
    await tester.pumpAndSettle();
    await _press(tester, 'Mira Holt');
    expect(_filter(tester).filters, [
      const RawFilterCondition('person', RawFilterOperator.anyOf, {'mira'}),
    ]);
  });

  testWidgets('a screen reader hears a number, and can change it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final size in [_desk, _phone]) {
      _window(tester, size);
      await tester.pumpWidget(
        _App(key: ValueKey(size), filters: const [_hours]),
      );
      await _press(tester, 'Hours: more than 2');
      expect(tester.takeException(), isNull);
      expect(
        find.semantics
            .byLabel('Hours')
            .evaluate()
            .where((node) => node.flagsCollection.isTextField)
            .single,
        isSemantics(value: '2', increasedValue: '3', hasIncreaseAction: true),
      );
    }
    semantics.dispose();
  });

  testWidgets('an entry that is no number yet is seen and heard as wrong', (
    tester,
  ) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(filters: [_hours]));
    await _press(tester, 'Hours: more than 2');
    for (final (text, result) in [
      ('-', SemanticsValidationResult.invalid),
      ('-3', isNot(SemanticsValidationResult.invalid)),
    ]) {
      await tester.enterText(_entry, text);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RawTextField>(
              find.ancestor(of: _entry, matching: find.byType(RawTextField)),
            )
            .isError,
        text == '-',
      );
      expect(
        find.semantics
            .byLabel('Hours')
            .evaluate()
            .where((node) => node.flagsCollection.isTextField)
            .single
            .validationResult,
        result,
        reason: text,
      );
    }
    semantics.dispose();
  });

  testWidgets('on a phone every value ends where its field does', (
    tester,
  ) async {
    _window(tester, _phone);
    await tester.pumpWidget(
      const _App(
        isPanel: true,
        filters: [
          _hours,
          _due,
          RawFilterGroup.any([_project]),
        ],
      ),
    );
    expect(_bins, findsNWidgets(4));
    // All of a date's field opens the dates, and the fields are as high.
    final date = tester.getRect(_named('Due date').first);
    expect(date.left, 16);
    expect(date.right, _phone.width - 16);
    final number = find.ancestor(
      of: find.text('2'),
      matching: find.byType(ExpressiveFieldFrame),
    );
    expect(date.height, tester.getSize(number).height);
    expect(tester.getRect(_bins.first).right, closeTo(_phone.width - 16, 1));
    expect(tester.getRect(_bins.last).right, closeTo(_phone.width - 32, 1));
  });

  testWidgets('where the operator comes last, the field takes the whole line', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(locale: Locale('ja'), filters: [_due]));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RawRovingFocusItem).first);
    await tester.pumpAndSettle();
    final frames = find.byType(ExpressiveSelect<int>);
    expect(frames, findsNWidgets(2));
    final bin = tester.getRect(_bins);
    final popover = tester.getRect(_surface);
    final field = tester.getRect(frames.first);
    final operator = tester.getRect(frames.last);
    expect(bin.left - field.right, closeTo(8, 1));
    expect(popover.right - operator.right, closeTo(16, 1));
    expect(operator.top, greaterThan(field.bottom + 200));
  });

  testWidgets('an amount is heard once, with the name of its currency', (
    tester,
  ) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const _App(
        filters: [
          RawFilterCondition(
            'fee',
            RawFilterOperator.atLeast,
            RawMoney(1000, 'EUR'),
          ),
        ],
      ),
    );
    await tester.tap(find.byType(RawRovingFocusItem).first);
    await tester.pumpAndSettle();
    expect(find.text('€'), findsOne);
    expect(
      find.semantics.byLabel('Fee, Euro').evaluate().single,
      isSemantics(isTextField: true, value: '10.00'),
    );
    expect(find.semantics.byLabel('€'), findsNothing);
    semantics.dispose();
  });

  for (final size in [_desk, _phone]) {
    testWidgets('in a panel the dates close once one is chosen: $size', (
      tester,
    ) async {
      _window(tester, size);
      await tester.pumpWidget(const _App(isPanel: true, filters: [_due]));
      await tester.pumpAndSettle();
      await _press(tester, 'Friday');
      expect(_surface, findsOne);
      await tester.ensureVisible(find.text('Next week'));
      await tester.pumpAndSettle();
      await _press(tester, 'Next week');
      expect(_surface, findsNothing);
      expect(_filter(tester).filters, isNot([_due]));
      // And by a day of the calendar.
      await _press(tester, 'next week');
      await _press(tester, '24');
      expect(_surface, findsNothing);
      expect(
        (_filter(tester).filters.single as RawFilterCondition).value,
        RawFilterDate.day(DateTime(2026, 11, 24)),
      );
    });
  }
}
