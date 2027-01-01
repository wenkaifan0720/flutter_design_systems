// Fluent2FilterEditor: its bar, its panel and its sheet on a phone, by finger,
// mouse, keys and screen reader.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2FieldFrame, Fluent2OptionSurface, Fluent2PopoverSurface;
import 'package:flutter/rendering.dart'
    show RenderParagraph, SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawRovingFocusGroup, RawRovingFocusItem, RawTextField;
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
    this.device,
    this.locale,
  });

  final List<RawFilterField<Object?>> fields;
  final List<RawFilter> filters;
  final bool isPanel;
  final TextDirection direction;
  final double textScale;
  final bool enabled;
  final Fluent2Device? device;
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
    return Fluent2App(
      locale: widget.locale,
      supportedLocales: const [Locale('en', 'US'), Locale('ja')],
      device:
          widget.device ??
          (MediaQuery.sizeOf(context).width < 600
              ? Fluent2Device.mobile
              : Fluent2Device.web),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(widget.textScale)),
        child: Directionality(textDirection: widget.direction, child: app!),
      ),
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: widget.isPanel
            ? Fluent2FilterEditor.panel(
                fields: widget.fields,
                filter: filter,
                today: _today,
                onChanged: onChanged,
              )
            : Fluent2FilterEditor(
                fields: widget.fields,
                filter: filter,
                today: _today,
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
  (w) => w is Fluent2PopoverSurface || w is Fluent2SheetShell,
);

Finder _named(String label) =>
    find.byWidgetPredicate((w) => w is RawButton && w.semanticLabel == label);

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
  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  testWidgets('a condition is put together in a popover, and changed by its '
      'chip', (tester) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App());
    await _press(tester, 'Add filter');
    final list = tester.getRect(find.byType(RawRovingFocusGroup).last);
    expect(list.width, lessThan(260), reason: 'no wider than a menu');
    await _press(tester, 'Project');
    expect(find.byType(Fluent2SheetShell), findsNothing);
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
    expect(find.byIcon(Fluent2Icons.checkmark12Filled), findsNWidgets(2));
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
    final calendar = tester.getRect(find.byType(Fluent2Calendar));
    expect(name.right, lessThan(calendar.left));
    expect(calendar.expandToInclude(name).height, calendar.height);
    await tester.tap(
      find.descendant(
        of: find.byType(Fluent2Calendar),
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

  for (final device in [Fluent2Device.web, Fluent2Device.windows]) {
    testWidgets(
      'the first name of a date stands on the line of the month: '
      '${device.name}',
      (tester) async {
        _window(tester, _desk);
        await tester.pumpWidget(
          _App(
            device: device,
            filters: const [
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
  }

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
    final month = tester.getRect(find.byType(Fluent2Calendar));
    final sunday = tester.getRect(find.text('15'));
    final saturday = tester.getRect(find.text('21'));
    expect(
      (saturday.center.dx - sunday.center.dx) / 6,
      greaterThanOrEqualTo(44),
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
    expect(tester.getTopLeft(find.text('Title')).dx, 26);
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
    Future<List<Rect>> lay(Size size, Fluent2Device device) async {
      _window(tester, size);
      await tester.pumpWidget(
        _App(
          key: ValueKey(size),
          device: device,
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

    final wide = await lay(_desk, Fluent2Device.web);
    expect(wide[1].left, greaterThan(wide[0].right));
    expect(wide[2].left, greaterThan(wide[1].right));
    expect((wide[2].center.dy - wide[0].center.dy).abs(), lessThan(3));
    for (final (size, device) in [
      (_phone, Fluent2Device.mobile),
      (const Size(560, 800), Fluent2Device.web),
    ]) {
      final narrow = await lay(size, device);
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
      find.semantics.byLabel('Project: Field guide').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true, hasExpandedState: true),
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
        _named('Remove Project: Field guide'),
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

  testWidgets(
    'Tab stops at a tag once, and its cross is no button that opens',
    (tester) async {
      _window(tester, _desk);
      final semantics = tester.ensureSemantics();
      for (final device in Fluent2Device.values) {
        await tester.pumpWidget(
          _App(
            key: ValueKey(device),
            device: device,
            filters: const [_project],
          ),
        );
        await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, LogicalKeyboardKey.tab);
        // On the button that adds: Backspace goes to the last tag.
        await _key(tester, LogicalKeyboardKey.backspace);
        expect(_filter(tester).filters, [_project], reason: device.name);
        expect(
          find.semantics
              .byLabel('Remove Project: Field guide')
              .evaluate()
              .single,
          isSemantics(hasExpandedState: false, isButton: true),
          reason: device.name,
        );
        await _key(tester, LogicalKeyboardKey.backspace);
        expect(_filter(tester).filters, isEmpty, reason: device.name);
      }
      semantics.dispose();
    },
  );

  testWidgets('a tag looks pressed as long as its popover is open', (
    tester,
  ) async {
    _window(tester, _desk);
    Color? fill() => [
      for (final box in tester.widgetList<DecoratedBox>(
        find.ancestor(
          of: find.text('Project: Field guide'),
          matching: find.byType(DecoratedBox),
        ),
      ))
        if (box.decoration case BoxDecoration(:final color?)) color,
    ].firstOrNull;
    await tester.pumpWidget(const _App(filters: [_project]));
    final rest = fill();
    expect(rest, isNotNull);
    await _press(tester, 'Project: Field guide');
    final open = fill();
    expect(open, isNot(rest));
    await _key(tester, LogicalKeyboardKey.escape);
    expect(fill(), rest);
  });

  testWidgets(
    'the fields of a row are as high as each other',
    (tester) async {
      _window(tester, _desk);
      for (final device in [Fluent2Device.web, Fluent2Device.windows]) {
        await tester.pumpWidget(
          _App(
            key: ValueKey(device),
            device: device,
            isPanel: true,
            filters: const [_hours, _due, _project],
          ),
        );
        await tester.pumpAndSettle();
        final heights = {
          for (final element in find.byType(Fluent2FieldFrame).evaluate())
            element.size!.height,
        };
        expect(heights, {32}, reason: device.name);
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  testWidgets('the chosen date is marked on every device', (tester) async {
    _window(tester, _desk);
    for (final device in [Fluent2Device.web, Fluent2Device.windows]) {
      await tester.pumpWidget(
        _App(key: ValueKey(device), device: device, filters: const [_due]),
      );
      await _press(tester, 'Due date: before Friday');
      final row = find.ancestor(
        of: find.text('Friday'),
        matching: find.byType(Fluent2OptionSurface),
      );
      final check = find.descendant(
        of: row,
        matching: find.byIcon(Fluent2Icons.checkmark16Filled),
      );
      expect(check, device == Fluent2Device.web ? findsOne : findsNothing);
      if (device == Fluent2Device.windows) {
        // The bar and the fill.
        expect(tester.widget<Fluent2OptionSurface>(row).selected, isTrue);
      }
    }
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
      await tester.enterText(find.byType(EditableText), text);
      await tester.pumpAndSettle();
      expect(
        tester.widget<RawTextField>(find.byType(RawTextField)).isError,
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
    final bins = find.byWidgetPredicate(
      (w) => w is Fluent2Icon && w.icon == Fluent2Icons.delete,
    );
    expect(bins, findsNWidgets(4));
    // All of a date's field opens the dates, and the fields are as high.
    final date = tester.getRect(_named('Due date'));
    expect(date.left, 16);
    expect(date.right, _phone.width - 16);
    final number = find.ancestor(
      of: find.text('2'),
      matching: find.byType(Fluent2FieldFrame),
    );
    expect(date.height, tester.getSize(number).height);
    expect(tester.getRect(bins.first).right, closeTo(_phone.width - 24, 1));
    expect(tester.getRect(bins.last).right, closeTo(_phone.width - 36, 1));
  });

  testWidgets('where the operator comes last, the field takes the whole line', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(const _App(locale: Locale('ja'), filters: [_due]));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Fluent2InteractionTag));
    await tester.pumpAndSettle();
    final frames = find.byType(Fluent2FieldFrame);
    expect(frames, findsNWidgets(2));
    final bin = tester.getRect(
      find.ancestor(
        of: find.byIcon(Fluent2Icons.delete),
        matching: find.byType(Fluent2IconButton),
      ),
    );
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
    await tester.tap(find.byType(Fluent2InteractionTag));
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
