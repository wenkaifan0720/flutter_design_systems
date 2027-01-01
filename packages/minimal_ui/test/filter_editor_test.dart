// MinimalFilterEditor: its bar, its panel and its sheet on a phone, by finger,
// mouse, keys and screen reader.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawRovingFocusGroup, RawRovingFocusItem;

import 'world_checks.dart';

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
  });

  final List<RawFilterField<Object?>> fields;
  final List<RawFilter> filters;
  final bool isPanel;
  final TextDirection direction;
  final double textScale;
  final bool enabled;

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
    return MinimalApp(
      light: MinimalThemeData.standard(Brightness.light),
      brightness: Brightness.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(widget.textScale)),
        child: Directionality(textDirection: widget.direction, child: app!),
      ),
      home: MinimalScaffold(
        body: widget.isPanel
            ? MinimalFilterEditor.panel(
                fields: widget.fields,
                filter: filter,
                currentDate: _today,
                onChanged: onChanged,
              )
            : MinimalFilterEditor(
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

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Finder _named(String label) => find.byWidgetPredicate(
  (w) =>
      w is MinimalIconButton && w.semanticLabel == label ||
      w is RawButton && w.semanticLabel == label,
);

void main() {
  testWidgets('a condition is put together in a popover, and changed by its '
      'chip', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App());
    await _press(tester, 'Add filter');
    final list = tester.getRect(find.byType(RawRovingFocusGroup).last);
    expect(list.width, lessThan(260), reason: 'no wider than a menu');
    await _press(tester, 'Project');
    expect(find.byType(MinimalBottomSheet), findsNothing);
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
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Open studio'), findsNothing);

    await _press(tester, 'Project: Field guide or Workshop');
    await _press(tester, 'is');
    await _press(tester, 'is not');
    expect(find.text('Project: not Field guide or Workshop'), findsOne);
    await tester.tapAt(const Offset(1200, 700));
    await tester.pumpAndSettle();
    await tester.tap(_named('Remove Project: not Field guide or Workshop'));
    await tester.pumpAndSettle();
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
    String typed() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;
    for (final (text, number) in [
      ('1', 1),
      ('1.', 1),
      ('1.2', 1.2),
      ('1.25', 1.25),
    ]) {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump();
      expect(value(), number, reason: text);
      expect(typed(), text);
    }
    // Empty, it asks for nothing until there is a number again.
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(typed(), '');
    await tester.enterText(find.byType(EditableText), '4');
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
    final name = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Estimated'),
        matching: find.byType(RichText),
      ),
    );
    expect(name.size.width, name.getMaxIntrinsicWidth(double.infinity));
  });

  testWidgets('a typed number still counts after the condition closes', (
    tester,
  ) async {
    for (final size in [_desk, _phone]) {
      _window(tester, size);
      await tester.pumpWidget(_App(key: ValueKey(size)));
      await _press(tester, 'Add filter');
      await _press(tester, 'Hours');
      await tester.enterText(find.byType(EditableText), '2.5');
      await tester.pump();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsNothing);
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
    await tester.enterText(find.byType(EditableText), '3');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNothing, reason: 'Enter closes it');
    expect(
      (_filter(tester).filters.single as RawFilterCondition).value,
      isA<int>().having((v) => v, 'value', 3),
    );
    await _press(tester, 'Add filter');
    await _press(tester, 'Fee');
    await tester.enterText(find.byType(EditableText), '12.5');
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
    final calendar = tester.getRect(find.byType(MinimalCalendar));
    expect(name.right, lessThan(calendar.left));
    expect(calendar.expandToInclude(name).height, calendar.height);
    await tester.tap(
      find.descendant(
        of: find.byType(MinimalCalendar),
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
      TargetPlatform.macOS,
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
    await _press(tester, 'Due date: before Friday');
    final sheet = tester.getRect(find.byType(MinimalBottomSheet));
    expect(sheet.bottom, greaterThan(_phone.height - 40));
    final month = tester.getRect(find.byType(MinimalCalendar));
    final sunday = tester.getRect(find.text('15'));
    final saturday = tester.getRect(find.text('21'));
    expect(
      saturday.center.dx - sunday.center.dx,
      closeTo(month.width * 6 / 7, 1),
      reason: 'the month is as wide as the sheet',
    );
    await tester.ensureVisible(find.text('Remove'));
    await tester.pumpAndSettle();
    await _press(tester, 'Remove');
    expect(find.byType(MinimalBottomSheet), findsNothing);
    expect(_filter(tester).filters, [_project]);

    await _press(tester, 'Add filter');
    for (final element in find.byType(RawRovingFocusItem).evaluate()) {
      expect(element.size!.height, greaterThanOrEqualTo(32));
    }
    final title = tester.getTopLeft(find.text('Filters')).dx;
    expect(tester.getTopLeft(find.text('Title')).dx, title);
  });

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
        tester.getRect(find.byType(EditableText).first),
      ];
    }

    final wide = await lay(_desk);
    expect(wide[1].left, greaterThan(wide[0].right));
    expect(wide[2].left, greaterThan(wide[1].right));
    expect((wide[2].center.dy - wide[0].center.dy).abs(), lessThan(3));
    final narrow = await lay(_phone);
    expect(narrow[2].top, greaterThan(narrow[0].bottom));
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
      await _key(tester, LogicalKeyboardKey.backspace);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_filter(tester).filters, hasLength(lessThan(2)));
    },
  );

  testWidgets('a screen reader hears a condition as a sentence, and each '
      'control by its name', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _App(filters: [_project]));
    await tester.pumpAndSettle();
    expect(
      find.semantics.byLabel('Project: Field guide').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true, hasExpandedState: true),
    );
    expect(
      find.semantics.byLabel('Remove Project: Field guide').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    await _press(tester, 'Project: Field guide');
    expect(find.semantics.byLabel('Field, Project'), findsOne);
    expect(find.semantics.byLabel('Condition, is'), findsOne);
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

  testWidgets('right to left it is mirrored', (tester) async {
    _window(tester, _desk);
    await expectMirrorsInRtl(
      tester,
      (direction) => _App(
        key: ValueKey(direction),
        direction: direction,
        filters: const [_project, _hours],
      ),
      parts: [
        find.text('Project: Field guide'),
        _named('Remove Project: Field guide'),
        find.text('Hours: more than 2'),
        find.text('Add filter'),
      ],
    );
    await expectMirrorsInRtl(
      tester,
      (direction) => _App(
        key: ValueKey((direction, 'panel')),
        direction: direction,
        isPanel: true,
        filters: const [_project, _hours],
      ),
      parts: [
        find.text('more than'),
        _named('Remove Hours: more than 2'),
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
      await tester.ensureVisible(find.text(label));
      await _press(tester, label);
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
    await tester.tap(_named('Remove Project: Field guide'));
    await tester.pumpAndSettle();
    expect(_filter(tester).filters, [_project]);
  });

  testWidgets('the cross of a chip answers a mouse by itself', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(filters: [_project]));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final cross = tester.getRect(_named('Remove Project: Field guide'));
    final chip = tester.getRect(find.byType(MinimalPressable).first);
    expect(cross.right, chip.right);
    expect(cross.height, chip.height);
    await mouse.moveTo(cross.center);
    await tester.pumpAndSettle();
    await mouse.down(cross.center);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_filter(tester).filters, isEmpty);
    expect(find.byType(MinimalCalendar), findsNothing);
  });
}
