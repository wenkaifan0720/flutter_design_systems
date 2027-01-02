// RawFilterValue and RawFilterRows: what people type and press becomes a value.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _title = RawFilterField<Object?>.text('title', label: 'Title');
const _hours = RawFilterField<Object?>.number('hours', label: 'Hours');
const _due = RawFilterField<Object?>.date('due', label: 'Due date');
const _done = RawFilterField<Object?>.yesNo('done', label: 'Done');
const _fee = RawFilterField<Object?>.money(
  'fee',
  label: 'Fee',
  currency: 'EUR',
);

RawFilterField<Object?> _projects(int count) => RawFilterField.choice(
  'project',
  label: 'Project',
  options: [
    for (var i = 0; i < count; i++) RawFilterOption('$i', 'Project $i'),
  ],
);

class _Host extends StatefulWidget {
  const _Host({
    super.key,
    required this.field,
    required this.operator,
    this.value,
    this.isInPanel = false,
    this.enabled = true,
    this.chips = false,
    this.height = 400,
    this.onSubmitted,
  });

  final RawFilterField<Object?> field;
  final RawFilterOperator operator;
  final Object? value;
  final bool isInPanel, enabled, chips;
  final double height;
  final VoidCallback? onSubmitted;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Object? value = widget.value;
  List<RawFilterOption> options = [];
  late RawFilterValueDetails details;
  RawFilterEntryDetails? entry;

  void set(Object? next) => setState(() => value = next);

  Widget _row(RawFilterRow row) => SizedBox(
    height: 20,
    child: Text(row.isChosen ? '[${row.label}]' : row.label),
  );

  @override
  Widget build(BuildContext context) {
    details = RawFilterValueDetails(
      field: widget.field,
      operator: widget.operator,
      value: value,
      onChanged: widget.enabled ? set : null,
      selectedOptions: options,
      onOptionsChanged: widget.enabled
          ? (next) => setState(() => options = next)
          : null,
      dates: const [
        RawFilterDate.today(),
        RawFilterDate.weekday(DateTime.friday),
        RawFilterDate.thisWeek(),
      ],
      words: RawFilterWords.of(context),
      isInPanel: widget.isInPanel,
      onSubmitted: widget.onSubmitted,
    );
    return SizedBox(
      width: 300,
      height: widget.height,
      child: SingleChildScrollView(
        child: RawFilterValue(
          details: details,
          entryBuilder: (context, entry) {
            this.entry = entry;
            return Row(
              children: [
                if (entry.signFirst) ?_sign(entry),
                Expanded(
                  child: EditableText(
                    controller: entry.controller,
                    focusNode: entry.focusNode,
                    readOnly: !entry.enabled,
                    keyboardType: entry.keyboardType,
                    inputFormatters: entry.inputFormatters,
                    onChanged: entry.onChanged,
                    onEditingComplete: entry.onEditingComplete,
                    style: const TextStyle(),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF808080),
                  ),
                ),
                if (!entry.signFirst) ?_sign(entry),
              ],
            );
          },
          rangeBuilder: (context, start, end) => Column(children: [start, end]),
          dateBuilder: (context) => widget.chips
              ? Column(
                  children: [
                    for (final group in details.dateGroups)
                      RawFilterRows.chips(
                        semanticLabel: 'Due date',
                        rows: group,
                        chipBuilder: (context, row, node) => RawButton(
                          focusNode: node,
                          onPressed: row.onPressed,
                          builder: (context, _, _) => _row(row),
                        ),
                      ),
                  ],
                )
              : RawFilterRows(
                  semanticLabel: 'Due date',
                  rows: details.dateRows,
                  separator: const Text('—'),
                  rowBuilder: (context, row, states) => _row(row),
                ),
          optionsBuilder: (context, rows) => RawFilterRows(
            semanticLabel: widget.field.label,
            rows: rows,
            rowBuilder: (context, row, states) => _row(row),
          ),
          searchBuilder: (context) => const Text('search'),
          yesNoBuilder: (context, answers) => RawFilterRows(
            semanticLabel: answers.semanticLabel,
            rows: answers.rows,
            rowBuilder: (context, row, states) => _row(row),
          ),
        ),
      ),
    );
  }

  Widget? _sign(RawFilterEntryDetails entry) =>
      entry.sign == null ? null : ExcludeSemantics(child: Text(entry.sign!));
}

Future<_HostState> _pump(
  WidgetTester tester,
  _Host Function(Key key) build,
) async {
  final key = GlobalKey<_HostState>();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        RawWidgetsLocalizations.widgetsDelegate,
      ],
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => Center(child: build(key)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return key.currentState!;
}

void main() {
  testWidgets('words count at every key, and none is no value', (tester) async {
    var submitted = 0;
    final host = await _pump(
      tester,
      (key) => _Host(
        key: key,
        field: _title,
        operator: RawFilterOperator.contains,
        value: 'mo',
        onSubmitted: () => submitted++,
      ),
    );
    expect(find.text('mo'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'moss');
    expect(host.value, 'moss');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 1);
    await tester.enterText(find.byType(EditableText), '');
    expect(host.value, isNull);
    host.set('fern');
    await tester.pump();
    expect(find.text('fern'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('Title'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a number counts at every key, and its text stays as typed', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      (key) => _Host(
        key: key,
        field: _hours,
        operator: RawFilterOperator.greaterThan,
      ),
    );
    final field = find.byType(EditableText);
    await tester.enterText(field, '2');
    expect(host.value, 2);
    await tester.enterText(field, '2.');
    await tester.pump();
    expect(find.text('2.'), findsOneWidget);
    expect(host.value, 2);
    await tester.enterText(field, '2.5');
    expect(host.value, 2.5);
    await tester.enterText(field, '');
    expect(host.value, isNull);
  });

  testWidgets('between has two fields, each with its name', (tester) async {
    final semantics = tester.ensureSemantics();
    final host = await _pump(
      tester,
      (key) =>
          _Host(key: key, field: _hours, operator: RawFilterOperator.between),
    );
    await tester.enterText(find.byType(EditableText).last, '8');
    await tester.pump();
    expect(host.value, (null, 8));
    await tester.enterText(find.byType(EditableText).first, '2');
    expect(host.value, (2, 8));
    expect(find.bySemanticsLabel(RegExp('^Hours, ')), findsNWidgets(2));
    semantics.dispose();
  });

  testWidgets('an amount has its currency', (tester) async {
    final host = await _pump(
      tester,
      (key) =>
          _Host(key: key, field: _fee, operator: RawFilterOperator.atLeast),
    );
    expect(find.text('€'), findsOneWidget);
    expect(host.entry!.signFirst, isTrue);
    await tester.enterText(find.byType(EditableText), '85');
    expect(host.value, const RawMoney(8500, 'EUR'));
  });

  testWidgets("an amount's currency is heard by its name", (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      (key) =>
          _Host(key: key, field: _fee, operator: RawFilterOperator.atLeast),
    );
    final labels = [
      for (final node
          in find.semantics
              .byPredicate((node) => node.label.startsWith('Fee'))
              .evaluate())
        node.label,
    ];
    expect(labels, ['Fee, Euro']);
    semantics.dispose();
  });

  testWidgets('out of use, a field is read only', (tester) async {
    for (final field in [_title, _hours, _fee]) {
      final host = await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: field,
          operator: RawFilterOperator.equalTo,
          enabled: false,
        ),
      );
      expect(host.entry!.enabled, isFalse, reason: field.label);
    }
  });

  testWidgets('a few choices are all in sight, and many are searched for', (
    tester,
  ) async {
    final host = await _pump(
      tester,
      (key) => _Host(
        key: key,
        field: _projects(3),
        operator: RawFilterOperator.anyOf,
      ),
    );
    await tester.tap(find.text('Project 1'));
    await tester.pump();
    await tester.tap(find.text('Project 0'));
    await tester.pump();
    expect(
      [for (final option in host.options) option.label],
      ['Project 1', 'Project 0'],
    );
    await tester.tap(find.text('[Project 1]'));
    expect([for (final option in host.options) option.label], ['Project 0']);
    for (final (field, isInPanel) in [
      (_projects(13), false),
      (_projects(3), true),
    ]) {
      await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: field,
          operator: RawFilterOperator.anyOf,
          isInPanel: isInPanel,
        ),
      );
      expect(find.text('search'), findsOneWidget);
    }
  });

  testWidgets('yes and no', (tester) async {
    final host = await _pump(
      tester,
      (key) =>
          _Host(key: key, field: _done, operator: RawFilterOperator.equalTo),
    );
    await tester.tap(find.text('No'));
    await tester.pump();
    expect(host.value, false);
    expect(find.text('[No]'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
  });

  testWidgets(
    'the dates: a line before the weeks, and one day for a calendar',
    (tester) async {
      final host = await _pump(
        tester,
        (key) =>
            _Host(key: key, field: _due, operator: RawFilterOperator.before),
      );
      final today = DateTime(2026, 11, 18);
      expect(host.details.dayOn(today), isNull);
      expect(find.text('—'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('—')).dy,
        greaterThan(tester.getTopLeft(find.text('Friday')).dy),
      );
      await tester.tap(find.text('Friday'));
      await tester.pump();
      expect(host.value, const RawFilterDate.weekday(DateTime.friday));
      expect(host.details.dayOn(today), DateTime(2026, 11, 20));
      host.set(const RawFilterDate.thisWeek());
      await tester.pump();
      expect(host.details.dayOn(today), isNull);
    },
  );

  group('rows', () {
    testWidgets('Tab reaches them once, arrows and letters move, and a screen '
        'reader hears each', (tester) async {
      final semantics = tester.ensureSemantics();
      final host = await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: _due,
          operator: RawFilterOperator.before,
          value: const RawFilterDate.weekday(DateTime.friday),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(host.value, const RawFilterDate.weekday(DateTime.friday));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(host.value, const RawFilterDate.today());
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF, character: 'f');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(host.value, const RawFilterDate.weekday(DateTime.friday));
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Friday')),
        isSemantics(label: 'Friday', isButton: true, isSelected: true),
      );
      expect(find.bySemanticsLabel('Due date'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a checkbox says whether it is checked', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: _projects(2),
          operator: RawFilterOperator.anyOf,
        ),
      );
      await tester.tap(find.text('Project 1'));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Project 1')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      semantics.dispose();
    });

    testWidgets('the chosen one is in sight from the start', (tester) async {
      await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: _due,
          operator: RawFilterOperator.before,
          value: const RawFilterDate.thisWeek(),
          height: 60,
        ),
      );
      final list = tester.getRect(find.byType(SingleChildScrollView).first);
      final row = tester.getRect(find.textContaining('['));
      expect(list.contains(row.topLeft), isTrue);
      expect(list.bottom, greaterThanOrEqualTo(row.bottom));
    });

    testWidgets('chips stand in a line for each group, and the arrow keys go '
        'along it', (tester) async {
      final host = await _pump(
        tester,
        (key) => _Host(
          key: key,
          field: _due,
          operator: RawFilterOperator.before,
          chips: true,
        ),
      );
      expect(
        tester.getTopLeft(find.text('Today')).dy,
        tester.getTopLeft(find.text('Friday')).dy,
      );
      expect(
        tester.getTopLeft(find.textContaining('week')).dy,
        greaterThan(tester.getTopLeft(find.text('Friday')).dy),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(host.value, const RawFilterDate.weekday(DateTime.friday));
    });
  });
}
