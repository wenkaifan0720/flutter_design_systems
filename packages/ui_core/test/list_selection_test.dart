import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _cities = ['Bergen', 'Lima', 'Lisbon', 'Oslo', 'Porto', 'Quito'];

class _List extends StatefulWidget {
  const _List({
    super.key,
    this.values = _cities,
    this.selected = const {},
    this.multiple = false,
    this.onActivate,
    this.field = false,
  });

  final List<String> values;
  final Set<String> selected;
  final bool multiple, field;
  final ValueChanged<String>? onActivate;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  late Set<String> selected = widget.selected;
  int calls = 0;

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
    home: Column(
      children: [
        const Focus(debugLabel: 'before', child: SizedBox(height: 20)),
        Expanded(
          child: RawListSelection<String>(
            values: widget.values,
            selected: selected,
            multiple: widget.multiple,
            labelOf: (city) => city,
            onActivate: widget.onActivate,
            onChanged: (now) => setState(() {
              calls++;
              selected = now;
            }),
            child: ListView.builder(
              itemCount: widget.values.length,
              itemBuilder: (context, i) => RawListSelectionItem<String>(
                value: widget.values[i],
                builder: (context, row) => RawButton(
                  focusNode: row.focusNode,
                  onPressed: row.press,
                  builder: (context, states, _) => SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        Text(widget.values[i]),
                        if (widget.field)
                          const Expanded(child: RawTextField(hintText: 'Note')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Focus(debugLabel: 'after', child: SizedBox(height: 20)),
      ],
    ),
  );
}

void main() {
  _ListState list(WidgetTester t) => t.state(find.byType(_List));
  Future<void> key(
    WidgetTester t,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? held,
  }) async {
    if (held != null) await t.sendKeyDownEvent(held);
    await t.sendKeyEvent(key);
    if (held != null) await t.sendKeyUpEvent(held);
    await t.pumpAndSettle();
  }

  Future<void> click(
    WidgetTester t,
    String city, {
    LogicalKeyboardKey? held,
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    if (held != null) await t.sendKeyDownEvent(held);
    await t.tap(find.text(city), kind: kind);
    if (held != null) await t.sendKeyUpEvent(held);
    await t.pump();
  }

  // Whether the row of [city] has the focus.
  bool on(WidgetTester t, String city) {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        find
            .descendant(
              of: find.byElementPredicate((e) => e == context),
              matching: find.text(city),
            )
            .evaluate()
            .isNotEmpty;
  }

  const down = LogicalKeyboardKey.arrowDown,
      up = LogicalKeyboardKey.arrowUp,
      shift = LogicalKeyboardKey.shiftLeft,
      option = LogicalKeyboardKey.altLeft,
      tab = LogicalKeyboardKey.tab;
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  final all = TargetPlatformVariant.desktop();
  LogicalKeyboardKey command() => defaultTargetPlatform == TargetPlatform.macOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;

  testWidgets('the arrows choose and stop at both ends', (t) async {
    await t.pumpWidget(const _List(selected: {'Porto'}));
    await key(t, tab);
    await key(t, tab);
    expect(on(t, 'Porto'), isTrue, reason: 'Tab comes to the chosen row');
    await key(t, down);
    expect(list(t).selected, {'Quito'});
    expect(on(t, 'Quito'), isTrue);
    final calls = list(t).calls;
    await key(t, down);
    expect(list(t).selected, {'Quito'});
    expect(list(t).calls, calls, reason: 'nothing changed');
    for (var i = 0; i < 7; i++) {
      await key(t, up);
    }
    expect(list(t).selected, {'Bergen'});
    await key(t, tab);
    expect(on(t, 'Lima'), isFalse, reason: 'Tab goes past the list');
  }, variant: all);

  testWidgets('with nothing chosen Down takes the first and Up the last', (
    t,
  ) async {
    for (final (arrow, city) in [(down, 'Bergen'), (up, 'Quito')]) {
      await t.pumpWidget(_List(key: ValueKey(city)));
      await key(t, tab);
      await key(t, tab);
      expect(list(t).selected, isEmpty, reason: 'Tab chooses nothing');
      await key(t, arrow);
      expect(list(t).selected, {city});
    }
  }, variant: all);

  testWidgets('Shift with an arrow or a click chooses all to there, and back', (
    t,
  ) async {
    await t.pumpWidget(const _List(multiple: true));
    await click(t, 'Lisbon');
    await key(t, down, held: shift);
    await key(t, down, held: shift);
    expect(list(t).selected, {'Lisbon', 'Oslo', 'Porto'});
    await key(t, up, held: shift);
    expect(list(t).selected, {'Lisbon', 'Oslo'});
    await click(t, 'Bergen', held: shift);
    expect(list(t).selected, {'Lisbon', 'Lima', 'Bergen'});
    await key(t, down);
    expect(list(t).selected, {'Lima'}, reason: 'on from where it went last');
  }, variant: all);

  testWidgets('Cmd or Ctrl and a click adds a row and takes it away', (
    t,
  ) async {
    await t.pumpWidget(const _List(multiple: true));
    await click(t, 'Bergen');
    await click(t, 'Oslo', held: command());
    await click(t, 'Quito', held: command());
    expect(list(t).selected, {'Bergen', 'Oslo', 'Quito'});
    await click(t, 'Oslo', held: command());
    expect(list(t).selected, {'Bergen', 'Quito'});
    await key(t, LogicalKeyboardKey.keyA, held: command());
    expect(list(t).selected, _cities.toSet());
    await click(t, 'Lima');
    expect(list(t).selected, {'Lima'}, reason: 'a plain click leaves one');
  }, variant: all);

  testWidgets('one at a time, Shift, Cmd and Ctrl do nothing more', (t) async {
    await t.pumpWidget(const _List());
    await click(t, 'Bergen');
    await click(t, 'Oslo', held: command());
    expect(list(t).selected, {'Oslo'});
    await click(t, 'Lima', held: shift);
    expect(list(t).selected, {'Lima'});
    await key(t, down, held: shift);
    expect(list(t).selected, {'Lisbon'});
    await key(t, LogicalKeyboardKey.keyA, held: command());
    expect(list(t).selected, {'Lisbon'});
  }, variant: all);

  testWidgets('goes to rows that are not built yet', (t) async {
    final many = [for (var i = 0; i < 500; i++) 'Item $i'];
    await t.pumpWidget(_List(values: many, selected: const {'Item 2'}));
    await key(t, tab);
    await key(t, tab);
    expect(on(t, 'Item 2'), isTrue);
    expect(find.text('Item 499'), findsNothing);
    await t.sendKeyDownEvent(option);
    await t.sendKeyEvent(down);
    await t.sendKeyUpEvent(option);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'RawListSelection',
      reason: 'it left the row at once',
    );
    await t.pumpAndSettle();
    expect(list(t).selected, {'Item 499'});
    expect(on(t, 'Item 499'), isTrue);
    await key(t, up);
    expect(list(t).selected, {'Item 498'});
    expect(on(t, 'Item 498'), isTrue);
    await key(t, up, held: option);
    expect(on(t, 'Item 0'), isTrue);
    for (var i = 0; i < 40; i++) {
      await t.sendKeyEvent(down);
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(list(t).selected, {'Item 40'});
    expect(on(t, 'Item 40'), isTrue);
    expect(t.getRect(find.text('Item 40')).bottom, lessThanOrEqualTo(580));
  }, variant: mac);

  testWidgets('the keys go on from a row that was scrolled away', (t) async {
    final many = [for (var i = 0; i < 500; i++) 'Item $i'];
    await t.pumpWidget(_List(values: many));
    await click(t, 'Item 3');
    t
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(6000);
    await t.pumpAndSettle();
    expect(find.text('Item 200'), findsOneWidget);
    await key(t, down);
    expect(list(t).selected, {'Item 4'});
    expect(on(t, 'Item 4'), isTrue);
    expect(t.getRect(find.text('Item 4')).top, greaterThanOrEqualTo(20));
  }, variant: all);

  testWidgets('Home and End scroll on a Mac, and the choice stays', (t) async {
    final many = [for (var i = 0; i < 500; i++) 'Item $i'];
    await t.pumpWidget(_List(values: many));
    await click(t, 'Item 3');
    await key(t, LogicalKeyboardKey.end);
    expect(find.text('Item 499'), findsOneWidget);
    expect(list(t).selected, {'Item 3'});
    await key(t, LogicalKeyboardKey.home);
    expect(find.text('Item 0'), findsOneWidget);
    expect(list(t).selected, {'Item 3'});
  }, variant: mac);

  testWidgets('a letter goes to the row that starts with it', (t) async {
    await t.pumpWidget(const _List(selected: {'Bergen'}));
    await key(t, tab);
    await key(t, tab);
    await t.sendKeyEvent(LogicalKeyboardKey.keyL);
    await t.pump(const Duration(seconds: 1));
    expect(list(t).selected, {'Lima'});
    await t.sendKeyEvent(LogicalKeyboardKey.keyL);
    await t.pump(const Duration(seconds: 1));
    expect(list(t).selected, {'Lisbon'});
    await t.sendKeyEvent(LogicalKeyboardKey.keyQ);
    await t.pump(const Duration(seconds: 1));
    expect(list(t).selected, {'Quito'});
    expect(on(t, 'Quito'), isTrue);
  }, variant: all);

  testWidgets('Enter and a double click open a row', (t) async {
    final opened = <String>[];
    await t.pumpWidget(_List(onActivate: opened.add));
    await click(t, 'Lima');
    expect(list(t).selected, {'Lima'}, reason: 'chosen at the first click');
    expect(opened, isEmpty);
    await click(t, 'Lima');
    expect(opened, ['Lima']);
    await key(t, LogicalKeyboardKey.enter);
    expect(opened, ['Lima', 'Lima']);
    await click(t, 'Oslo');
    await t.pump(kDoubleTapTimeout);
    await click(t, 'Oslo');
    expect(opened, ['Lima', 'Lima'], reason: 'two slow clicks');
    await t.pump(kDoubleTapTimeout);
    await click(t, 'Porto', kind: PointerDeviceKind.touch);
    await click(t, 'Porto', kind: PointerDeviceKind.touch);
    expect(list(t).selected, {'Porto'});
    expect(opened, ['Lima', 'Lima'], reason: 'a finger opens nothing');
  }, variant: all);

  testWidgets('a field in a row keeps its letters and arrows', (t) async {
    await t.pumpWidget(const _List(selected: {'Lima'}, field: true));
    await t.tap(find.byType(RawTextField).at(3));
    await t.pump();
    await key(t, down);
    await key(t, LogicalKeyboardKey.keyQ);
    expect(list(t).selected, {'Lima'});
  }, variant: all);
}
