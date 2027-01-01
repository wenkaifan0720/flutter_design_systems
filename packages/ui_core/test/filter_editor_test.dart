// RawFilterEditor: the bar, the panel, the keys, the focus, and what an app gets.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _fields = <RawFilterField<Object?>>[
  RawFilterField.text('title', label: 'Title'),
  RawFilterField.number('hours', label: 'Hours'),
  RawFilterField.date('due', label: 'Due date'),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: [
      RawFilterOption('guide', 'Field guide'),
      RawFilterOption('shop', 'Workshop'),
    ],
  ),
  RawFilterField.yesNo('done', label: 'Done'),
  RawFilterField.money('fee', label: 'Fee', currency: 'EUR'),
];

const _due = RawFilterCondition(
  'due',
  RawFilterOperator.before,
  RawFilterDate.weekday(DateTime.friday),
);
const _hours = RawFilterCondition('hours', RawFilterOperator.greaterThan, 2);
const _title = RawFilterCondition('title', RawFilterOperator.contains, 'moss');
const _project = RawFilterCondition('project', RawFilterOperator.anyOf, {
  'guide',
});

// A text field that keeps its words while the editor round it changes.
class _Field extends StatefulWidget {
  const _Field({
    super.key,
    required this.text,
    required this.onChanged,
    this.onSubmitted,
  });

  final String text;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final controller = TextEditingController(text: widget.text);
  final focusNode = FocusNode();

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 100,
    child: EditableText(
      controller: controller,
      focusNode: focusNode,
      style: const TextStyle(),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted?.call(),
    ),
  );
}

Widget _button(
  String label,
  VoidCallback? onPressed, {
  FocusNode? focusNode,
  bool? expanded,
}) => RawButton(
  onPressed: onPressed,
  focusNode: focusNode,
  expanded: expanded,
  builder: (context, states, _) =>
      Padding(padding: const EdgeInsets.all(4), child: Text(label)),
);

Widget _select(BuildContext context, RawFilterSelectDetails details) =>
    RawSelect<int>(
      options: [for (var i = 0; i < details.labels.length; i++) i],
      value: details.selected,
      displayStringForOption: (i) => details.labels[i],
      semanticLabel: details.semanticLabel,
      onChanged: details.onSelected,
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: field.toggle,
        expanded: field.isOpen,
        semanticLabel: details.semanticLabel,
        semanticValue: field.label,
        excludeSemantics: true,
        builder: (context, states, _) => Text('<${field.label}>'),
      ),
      optionBuilder: (context, option, states) => Text(details.labels[option]),
    );

// What the value and the condition were last built with.
RawFilterValueDetails? _lastValue;
RawFilterConditionDetails? _lastCondition;

Widget _value(BuildContext context, RawFilterValueDetails details) {
  _lastValue = details;
  final RawFilterValueDetails(:value, :onChanged) = details;
  switch (details.field.kind) {
    case RawFilterKind.text:
      return _Field(
        key: const Key('value'),
        text: value as String? ?? '',
        onChanged: onChanged,
        onSubmitted: details.onSubmitted,
      );
    case RawFilterKind.number:
      final range = details.operator == RawFilterOperator.between;
      final (num? from, num? to) = range
          ? value as (num?, num?)? ?? (null, null)
          : (value as num?, null);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Field(
            key: const Key('value'),
            text: '${from ?? ''}',
            onChanged: (text) {
              final number = num.tryParse(text);
              onChanged!(range ? (number, to) : number);
            },
            onSubmitted: details.onSubmitted,
          ),
          if (range)
            _Field(
              key: const Key('to'),
              text: '${to ?? ''}',
              onChanged: (text) => onChanged!((from, num.tryParse(text))),
            ),
        ],
      );
    case RawFilterKind.money:
      final amount =
          (value is (RawMoney?, RawMoney?) ? value.$1 : value) as RawMoney?;
      return Text('${amount?.minorUnits} ${details.field.currency}');
    case RawFilterKind.date:
      return Wrap(
        children: [
          for (final date in details.dates)
            _button(details.words.dateLabel(date), () => onChanged!(date)),
        ],
      );
    case RawFilterKind.choice || RawFilterKind.choices:
      final chosen = details.selectedOptions;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('chosen: ${chosen.map((option) => option.label).join('+')}'),
          for (final option in details.field.options)
            _button(
              option.label,
              () => details.onOptionsChanged!([
                for (final other in chosen)
                  if (other != option) other,
                if (!chosen.contains(option)) option,
              ]),
            ),
        ],
      );
    case RawFilterKind.yesNo:
      return _button('yes: $value', () => onChanged!(value != true));
  }
}

Route<Object?> _sheet(BuildContext context, Widget child, String label) =>
    PageRouteBuilder<Object?>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, _, _) => Column(
        children: [
          Text('sheet: $label'),
          child,
          _button('Done', () => Navigator.of(context).pop()),
        ],
      ),
    );

class _App extends StatefulWidget {
  const _App({
    super.key,
    this.filter = const RawFilterGroup.all([]),
    this.fields = _fields,
    this.isPanel = false,
    this.inSheet = false,
    this.enabled = true,
    this.answers = true,
  });

  final RawFilterGroup filter;
  final List<RawFilterField<Object?>> fields;
  final bool isPanel, inSheet, enabled, answers;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  late RawFilterGroup filter = widget.filter;
  final List<RawFilterGroup> got = [];

  void set(RawFilterGroup value) => setState(() => filter = value);

  void _changed(RawFilterGroup value) {
    got.add(value);
    if (widget.answers) set(value);
  }

  static Widget _add(BuildContext context, RawFilterAddDetails details) =>
      _button(
        details.label,
        details.onPressed,
        focusNode: details.focusNode,
        expanded: details.isGroup ? null : details.isOpen,
      );

  static Widget _list(BuildContext context, RawFilterSelectDetails details) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, label) in details.labels.indexed)
            _button('+ $label', () => details.onSelected!(i)),
        ],
      );

  static Widget _condition(
    BuildContext context,
    RawFilterConditionDetails details,
  ) => Wrap(
    key: ValueKey((_lastCondition = details).kind),
    children: [
      ...details.parts,
      RawButton(
        onPressed: details.onDeleted,
        semanticLabel: details.deleteLabel,
        excludeSemantics: true,
        builder: (context, states, _) => const Text('remove'),
      ),
    ],
  );

  static Widget _group(BuildContext context, RawFilterGroupDetails details) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('level ${details.level}'),
          details.match,
          ...details.children,
          details.addFilter,
          ?details.addGroup,
          if (details.onDeleted != null)
            _button('remove group', details.onDeleted),
        ],
      );

  static Widget _chip(BuildContext context, RawFilterChipDetails details) =>
      RawButton(
        focusNode: details.focusNode,
        onPressed: details.onPressed,
        expanded: details.isOpen,
        semanticLabel: details.label,
        builder: (context, states, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(details.label),
            GestureDetector(
              onTap: details.onDeleted,
              child: const Text('×', key: Key('cross')),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final onChanged = widget.enabled ? _changed : null;
    final routeBuilder = widget.inSheet ? _sheet : null;
    return widget.isPanel
        ? RawFilterEditor.panel(
            fields: widget.fields,
            filter: filter,
            onChanged: onChanged,
            addButtonBuilder: _add,
            fieldsBuilder: _list,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: _value,
            groupBuilder: _group,
            routeBuilder: routeBuilder,
          )
        : RawFilterEditor(
            fields: widget.fields,
            filter: filter,
            onChanged: onChanged,
            chipBuilder: _chip,
            addButtonBuilder: _add,
            fieldsBuilder: _list,
            conditionBuilder: _condition,
            selectBuilder: _select,
            valueBuilder: _value,
            groupBuilder: _group,
            routeBuilder: routeBuilder,
          );
  }
}

Future<_AppState> _pump(
  WidgetTester tester,
  _App Function(Key key) build, {
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..physicalSize = const Size(1600, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  final key = GlobalKey<_AppState>();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        RawWidgetsLocalizations.widgetsDelegate,
      ],
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (context, _, _) => Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(padding: const EdgeInsets.all(8), child: build(key)),
        ),
      ),
    ),
  );
  return key.currentState!;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// Chooses [to] in the control that shows [from].
Future<void> _choose(WidgetTester tester, String from, String to) async {
  await _tap(tester, '<$from>');
  await _tap(tester, to);
}

bool _hasFocus(String text) {
  final node = FocusManager.instance.primaryFocus;
  final focused = node?.context;
  return focused != null &&
      node is! FocusScopeNode &&
      find
          .descendant(
            of: find.byElementPredicate((element) => element == focused),
            matching: find.text(text),
          )
          .evaluate()
          .isNotEmpty;
}

void main() {
  const friday = 'Due date: before Friday';
  const hours = 'Hours: more than 2';
  const moss = 'Title: contains “moss”';

  group('bar', () {
    testWidgets('a condition is added: its field, then its value', (
      tester,
    ) async {
      final app = await _pump(tester, (key) => _App(key: key));
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Title');
      expect(find.text('+ Title'), findsNothing);
      expect(find.text('<contains>'), findsOneWidget);
      // Nothing to ask for yet, so the app's list stays as it is.
      expect(app.got, isEmpty);
      // The value has the focus.
      tester.testTextInput.enterText('moss');
      await tester.pump();
      expect(app.got, [
        const RawFilterGroup.all([_title]),
      ]);
      expect(find.text(moss), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('<contains>'), findsNothing);
      expect(find.text(moss), findsOneWidget);
      expect(_hasFocus('Add filter'), isTrue);
      expect(app.got, hasLength(1));
    });

    testWidgets('half a condition goes when it is closed', (tester) async {
      final app = await _pump(tester, (key) => _App(key: key));
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Hours');
      await _key(tester, LogicalKeyboardKey.escape);
      expect(app.got, isEmpty);
      expect(find.textContaining('Hours'), findsNothing);
      expect(_hasFocus('Add filter'), isTrue);
      // The list of fields again, not what was left.
      await _tap(tester, 'Add filter');
      expect(find.text('+ Title'), findsOneWidget);
    });

    testWidgets('the dates asked for most come first, the weekdays last', (
      tester,
    ) async {
      await _pump(tester, (key) => _App(key: key));
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Due date');
      final dates = [
        for (final text in tester.widgetList<Text>(
          find.descendant(
            of: find.byType(Wrap).last,
            matching: find.byType(Text),
          ),
        ))
          text.data,
      ];
      expect(dates.take(8), [
        'today',
        'tomorrow',
        'yesterday',
        'this week',
        'next week',
        'last week',
        'last 7 days',
        'last 30 days',
      ]);
      expect(dates.skip(dates.length - 7), [
        'Sunday',
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
      ]);
    });

    testWidgets('yes is a whole condition at once', (tester) async {
      final app = await _pump(tester, (key) => _App(key: key));
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Done');
      expect(app.got.single.toJson(), {
        'all': [
          ['done', 'equalTo', true],
        ],
      });
    });

    testWidgets('a chip opens its condition, and another operator keeps the '
        'value', (tester) async {
      final app = await _pump(
        tester,
        (key) =>
            _App(key: key, filter: const RawFilterGroup.all([_due, _hours])),
      );
      await _tap(tester, hours);
      await _choose(tester, 'more than', 'at most');
      expect(
        app.got.last.filters.last,
        const RawFilterCondition('hours', RawFilterOperator.atMost, 2),
      );
      // A range keeps it as its first number, and is whole with the second.
      await _choose(tester, 'at most', 'between');
      expect(app.got.last.filters, [_due]);
      await tester.enterText(find.byKey(const Key('to')), '5');
      await tester.pump();
      expect(
        app.got.last.filters.last,
        const RawFilterCondition('hours', RawFilterOperator.between, (2, 5)),
      );
      await _choose(tester, 'between', 'empty');
      expect(
        app.got.last.filters.last,
        const RawFilterCondition('hours', RawFilterOperator.empty),
      );
      await _choose(tester, 'empty', 'is');
      expect(
        app.got.last.filters.last,
        const RawFilterCondition('hours', RawFilterOperator.equalTo, 2),
      );
      expect(find.text(friday), findsOneWidget);
    });

    testWidgets('a range of amounts begins with the one there was', (
      tester,
    ) async {
      const ten = RawFilterCondition(
        'fee',
        RawFilterOperator.atLeast,
        RawMoney(1000, 'EUR'),
      );
      final app = await _pump(
        tester,
        (key) => _App(key: key, filter: const RawFilterGroup.all([ten])),
      );
      await _tap(tester, 'Fee: at least €10.00');
      await _choose(tester, 'at least', 'between');
      expect(find.text('1000 EUR'), findsOneWidget);
      expect(app.filter.isEmpty, isTrue);
      await _choose(tester, 'between', 'at least');
      expect(app.filter, const RawFilterGroup.all([ten]));
    });

    testWidgets('another field begins anew, and nothing left goes', (
      tester,
    ) async {
      final app = await _pump(
        tester,
        (key) =>
            _App(key: key, filter: const RawFilterGroup.all([_hours, _due])),
      );
      await _tap(tester, hours);
      await _choose(tester, 'Hours', 'Project');
      expect(app.got.last.filters, [_due]);
      await _tap(tester, 'Field guide');
      expect(app.got.last.filters, [_project, _due]);
      await _tap(tester, 'Field guide');
      expect(app.got.last.filters, [_due]);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.textContaining('Project'), findsNothing);
      expect(_hasFocus(friday), isTrue);
    });

    testWidgets('the cross removes without moving the focus', (tester) async {
      final app = await _pump(
        tester,
        (key) =>
            _App(key: key, filter: const RawFilterGroup.all([_hours, _due])),
      );
      await tester.tap(find.byKey(const Key('cross')).first);
      await tester.pumpAndSettle();
      expect(app.got.single, const RawFilterGroup.all([_due]));
      expect(_hasFocus(friday), isFalse);
      expect(find.text('remove'), findsNothing);
    });

    testWidgets('a filter of which any counts is one chip, and opens as a '
        'panel', (tester) async {
      const any = RawFilterGroup.any([_hours, _due]);
      final app = await _pump(tester, (key) => _App(key: key, filter: any));
      expect(app.got, isEmpty);
      await _tap(tester, 'Any of these: $hours · $friday');
      expect(find.text('<Any of these>'), findsOneWidget);
      expect(find.text('<before>'), findsOneWidget);
      await _choose(tester, 'Any of these', 'All of these');
      expect(
        app.got.last,
        const RawFilterGroup.all([
          RawFilterGroup.all([_hours, _due]),
        ]),
      );
      await _tap(tester, 'remove');
      await _tap(tester, 'remove');
      expect(app.got.last, const RawFilterGroup.all([]));
      expect(_hasFocus('<All of these>'), isTrue);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byKey(const Key('cross')), findsNothing);
    });

    testWidgets('disabled, nothing opens and nothing goes', (tester) async {
      await _pump(
        tester,
        (key) => _App(
          key: key,
          filter: const RawFilterGroup.all([_due]),
          enabled: false,
        ),
      );
      await _tap(tester, friday);
      await _tap(tester, 'Add filter');
      await tester.tap(find.byKey(const Key('cross')));
      await tester.pumpAndSettle();
      expect(find.text('remove'), findsNothing);
      expect(find.text('+ Title'), findsNothing);
      expect(find.text(friday), findsOneWidget);
    });
  });

  group('keys', () {
    const three = RawFilterGroup.all([_due, _hours, _title]);

    testWidgets('the chips are one stop, and the arrows move between them', (
      tester,
    ) async {
      await _pump(tester, (key) => _App(key: key, filter: three));
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_hasFocus(friday), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_hasFocus(hours), isTrue);
      await _key(tester, LogicalKeyboardKey.end);
      expect(_hasFocus(moss), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_hasFocus(moss), isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_hasFocus('Add filter'), isTrue);
    });

    testWidgets('right to left the arrows change places', (tester) async {
      await _pump(
        tester,
        (key) => _App(key: key, filter: three),
        locale: const Locale('ar'),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      final first = FocusManager.instance.primaryFocus;
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      final second = FocusManager.instance.primaryFocus;
      expect(second, isNot(first));
      expect(second!.offset.dx, lessThan(first!.offset.dx));
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(FocusManager.instance.primaryFocus, first);
    });

    testWidgets('Enter opens, Tab goes through the parts, Escape comes back', (
      tester,
    ) async {
      await _pump(tester, (key) => _App(key: key, filter: three));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_hasFocus('<Hours>'), isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_hasFocus('<more than>'), isTrue);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(
        find.descendant(
          of: find.byKey(const Key('value')),
          matching: find.byElementPredicate(
            (element) => element == FocusManager.instance.primaryFocus!.context,
          ),
        ),
        findsOneWidget,
      );
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_hasFocus('remove'), isTrue);
      // Not the chip's key: what is open stands over the bar.
      await _key(tester, LogicalKeyboardKey.backspace);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_hasFocus('remove'), isTrue);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_hasFocus(hours), isTrue);
    });

    testWidgets('Delete removes, and the focus goes to the next chip, the one '
        'before, the button', (tester) async {
      final app = await _pump(tester, (key) => _App(key: key, filter: three));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.delete);
      expect(app.filter, const RawFilterGroup.all([_due, _title]));
      expect(_hasFocus(moss), isTrue);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_hasFocus(friday), isTrue);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(app.filter.isEmpty, isTrue);
      expect(_hasFocus('Add filter'), isTrue);
    });

    testWidgets('Backspace on the button goes to the last chip first', (
      tester,
    ) async {
      final app = await _pump(tester, (key) => _App(key: key, filter: three));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(_hasFocus(moss), isTrue);
      expect(app.got, isEmpty);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(app.filter, const RawFilterGroup.all([_due, _hours]));
      // In the list of fields it is that list's own key.
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(find.text('+ Title'), findsOneWidget);
      expect(app.got, hasLength(1));
    });

    testWidgets('removed from what it opened, the next chip has the focus', (
      tester,
    ) async {
      await _pump(tester, (key) => _App(key: key, filter: three));
      await _tap(tester, friday);
      await _tap(tester, 'remove');
      expect(find.text('remove'), findsNothing);
      expect(_hasFocus(hours), isTrue);
    });

    testWidgets('where the value stands first, its operator keeps the focus '
        'when the value goes', (tester) async {
      await _pump(
        tester,
        (key) => _App(key: key, filter: const RawFilterGroup.all([_hours])),
        locale: const Locale('ja'),
      );
      await _tap(tester, 'Hours：2より多い');
      expect(
        tester.getTopLeft(find.byKey(const Key('value'))).dx,
        lessThan(tester.getTopLeft(find.text('<より多い>')).dx),
      );
      await _choose(tester, 'より多い', '空');
      expect(_hasFocus('<空>'), isTrue);
    });
  });

  group('the app', () {
    testWidgets('changes the filter, and the open condition stays', (
      tester,
    ) async {
      final app = await _pump(
        tester,
        (key) =>
            _App(key: key, filter: const RawFilterGroup.all([_due, _hours])),
      );
      await _tap(tester, hours);
      app.set(const RawFilterGroup.all([_title, _hours]));
      await tester.pumpAndSettle();
      expect(find.text('<more than>'), findsOneWidget);
      app.set(
        const RawFilterGroup.all([
          RawFilterCondition('hours', RawFilterOperator.lessThan, 9),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('<less than>'), findsOneWidget);
      app.set(const RawFilterGroup.all([]));
      await tester.pumpAndSettle();
      expect(find.text('<less than>'), findsNothing);
      expect(app.got, isEmpty);
    });

    testWidgets('that answers later does not undo what was typed', (
      tester,
    ) async {
      final app = await _pump(tester, (key) => _App(key: key, answers: false));
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Title');
      tester.testTextInput.enterText('mo');
      await tester.pump();
      tester.testTextInput.enterText('mos');
      await tester.pump();
      app.set(app.got.first);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Title: contains “mos”'), findsOneWidget);
      app.set(app.got.last);
      await tester.pumpAndSettle();
      expect(find.text('Title: contains “mos”'), findsOneWidget);
      expect(app.got, hasLength(2));
    });

    testWidgets('no longer has a field: its condition stands and can go', (
      tester,
    ) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          filter: const RawFilterGroup.all([
            RawFilterCondition('gone', RawFilterOperator.equalTo, 1),
            _due,
          ]),
        ),
      );
      await _tap(tester, 'Unavailable: 1');
      await _tap(tester, 'remove');
      expect(app.filter, const RawFilterGroup.all([_due]));
    });
  });

  testWidgets('a condition says what it is for, and where it stands', (
    tester,
  ) async {
    await _pump(
      tester,
      (key) => _App(key: key, filter: const RawFilterGroup.all([_due])),
    );
    await _tap(tester, friday);
    expect(_lastCondition!.kind, RawFilterKind.date);
    expect(_lastValue!.isInPanel, isFalse);

    await _pump(
      tester,
      (key) => _App(
        key: key,
        isPanel: true,
        filter: const RawFilterGroup.all([_due]),
      ),
    );
    expect(_lastCondition!.kind, RawFilterKind.date);
    expect(_lastValue!.isInPanel, isTrue);

    // A field that the app no longer has is of no kind.
    await _pump(
      tester,
      (key) => _App(
        key: key,
        isPanel: true,
        filter: const RawFilterGroup.all([
          RawFilterCondition('gone', RawFilterOperator.empty),
        ]),
      ),
    );
    expect(_lastCondition!.kind, isNull);
  });

  group('the name of a choice', () {
    _App people(
      Key key,
      FutureOr<RawFilterOption?> Function(String id) optionOf,
    ) => _App(
      key: key,
      fields: [
        RawFilterField.choice(
          'who',
          label: 'Who',
          search: (text) => const [],
          optionOf: optionOf,
        ),
      ],
      filter: const RawFilterGroup.all([
        RawFilterCondition('who', RawFilterOperator.anyOf, {'id-7'}),
      ]),
    );

    testWidgets('that comes late is a quiet sign until then', (tester) async {
      final name = Completer<RawFilterOption?>();
      var asked = 0;
      await _pump(
        tester,
        (key) => people(key, (id) {
          asked++;
          return name.future;
        }),
      );
      expect(find.text('Who: …'), findsOneWidget);
      await _tap(tester, 'Who: …');
      expect(find.text('chosen: …'), findsOneWidget);
      name.complete(const RawFilterOption('id-7', 'Mara'));
      await tester.pumpAndSettle();
      expect(find.text('Who: Mara'), findsOneWidget);
      expect(find.text('chosen: Mara'), findsOneWidget);
      expect(asked, 1);
    });

    testWidgets('that is gone, or fails', (tester) async {
      await _pump(tester, (key) => people(key, (id) async => null));
      await tester.pumpAndSettle();
      expect(find.text('Who: Unavailable'), findsOneWidget);
      await _pump(
        tester,
        (key) => people(key, (id) async => throw StateError('offline')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(find.text('Who: …'), findsOneWidget);
    });
  });

  group('panel', () {
    testWidgets('conditions stand open below each other, and half of one is '
        'kept back', (tester) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          isPanel: true,
          filter: const RawFilterGroup.all([_due]),
        ),
      );
      expect(find.text('<Due date>'), findsOneWidget);
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Title');
      expect(find.text('+ Title'), findsNothing);
      expect(find.text('<Title>'), findsOneWidget);
      expect(app.got, isEmpty);
      tester.testTextInput.enterText('moss');
      await tester.pumpAndSettle();
      expect(app.filter, const RawFilterGroup.all([_due, _title]));
      await _choose(tester, 'All of these', 'Any of these');
      expect(app.filter, const RawFilterGroup.any([_due, _title]));
    });

    testWidgets('groups: a new one is the other kind, and an empty one is kept '
        'back', (tester) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          isPanel: true,
          filter: const RawFilterGroup.all([_due]),
        ),
      );
      await _tap(tester, 'Add group');
      expect(find.text('level 1'), findsOneWidget);
      expect(find.text('Add group'), findsOneWidget);
      expect(find.text('<Any of these>'), findsOneWidget);
      expect(app.got, isEmpty);
      // Its own button has the focus.
      await _key(tester, LogicalKeyboardKey.enter);
      await _tap(tester, '+ Done');
      expect(
        app.filter,
        const RawFilterGroup.all([
          _due,
          RawFilterGroup.any([
            RawFilterCondition('done', RawFilterOperator.equalTo, true),
          ]),
        ]),
      );
      await _tap(tester, 'remove group');
      expect(app.filter, const RawFilterGroup.all([_due]));
      expect(_hasFocus('Add filter'), isTrue);
    });

    testWidgets('a deeper group from the app shows and can be changed', (
      tester,
    ) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          isPanel: true,
          filter: const RawFilterGroup.all([
            RawFilterGroup.any([
              _due,
              RawFilterGroup.all([_hours, _project]),
            ]),
          ]),
        ),
      );
      expect(find.text('level 2'), findsOneWidget);
      Focus.of(tester.element(find.text('remove').at(1))).requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(
        app.filter,
        const RawFilterGroup.all([
          RawFilterGroup.any([
            _due,
            RawFilterGroup.all([_project]),
          ]),
        ]),
      );
      expect(_hasFocus('<Project>'), isTrue);
    });

    testWidgets('the app clears it: half a condition goes too', (tester) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          isPanel: true,
          filter: const RawFilterGroup.all([_due]),
        ),
      );
      await _tap(tester, 'Add filter');
      await _tap(tester, '+ Title');
      app.set(const RawFilterGroup.all([_hours]));
      await tester.pumpAndSettle();
      expect(find.text('<Title>'), findsOneWidget);
      app.set(const RawFilterGroup.all([]));
      await tester.pumpAndSettle();
      expect(find.text('<Title>'), findsNothing);
    });
  });

  group('in a sheet', () {
    testWidgets('a new condition: the same sheet, and the chip after it', (
      tester,
    ) async {
      final app = await _pump(tester, (key) => _App(key: key, inSheet: true));
      await _tap(tester, 'Add filter');
      expect(find.text('sheet: Add filter'), findsOneWidget);
      await _tap(tester, '+ Project');
      await _tap(tester, 'Field guide');
      expect(find.text('chosen: Field guide'), findsOneWidget);
      expect(app.filter, const RawFilterGroup.all([_project]));
      await tester.tap(find.text('Done'));
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      // It stays as it was while it goes.
      expect(find.text('chosen: Field guide'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Project: Field guide'), findsOneWidget);
      expect(_hasFocus('Add filter'), isTrue);
    });

    testWidgets('a chip: changed, then removed', (tester) async {
      final app = await _pump(
        tester,
        (key) => _App(
          key: key,
          inSheet: true,
          filter: const RawFilterGroup.all([_due, _hours]),
        ),
      );
      await _tap(tester, friday);
      await _tap(tester, 'tomorrow');
      expect(find.text('Due date: before tomorrow'), findsOneWidget);
      expect(find.text('sheet: $friday'), findsOneWidget);
      await _tap(tester, 'remove');
      expect(app.filter, const RawFilterGroup.all([_hours]));
      expect(find.text('Done'), findsNothing);
      expect(_hasFocus(hours), isTrue);
    });

    testWidgets('the page goes while it is open', (tester) async {
      await _pump(
        tester,
        (key) => _App(
          key: key,
          inSheet: true,
          filter: const RawFilterGroup.all([_due]),
        ),
      );
      await _tap(tester, friday);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a screen reader hears the bar, each condition and what goes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
      SystemChannels.accessibility,
      (message) async {
        final data = (message! as Map)['data'] as Map?;
        if (data?['message'] case final String words) said.add(words);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(
        SystemChannels.accessibility,
        null,
      ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(
      tester,
      (key) => _App(key: key, filter: const RawFilterGroup.all([_due])),
    );
    expect(find.bySemanticsLabel('Filters'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(friday)),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await _tap(tester, friday);
    expect(find.bySemanticsLabel('Field'), findsOneWidget);
    expect(find.bySemanticsLabel('Condition'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove $friday'));
    await tester.pumpAndSettle();
    expect(said, ['Removed: $friday']);
    await _tap(tester, 'Add filter');
    await _tap(tester, '+ Done');
    await _key(tester, LogicalKeyboardKey.escape);
    expect(said.last, 'Done: Yes');
    semantics.dispose();
  });
}
