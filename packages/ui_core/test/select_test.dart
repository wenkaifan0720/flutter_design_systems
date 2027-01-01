// A select: a field that opens a list of fixed options, the look deciding
// where (a popover, a route: a sheet, a dialog, a wheel). Value and
// onChanged; disabled options passed over; Up and Down round the ends, Home
// and End, typed letters; Enter or a press chooses and closes, Escape
// closes; the focus comes back to the field; server errors through
// RawFormField.
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _fieldKey = ValueKey('field');
const _fruit = ['Apple', 'Banana', 'Blueberry', 'Cherry', 'Date'];

final Map<String, Set<WidgetState>> _states = {};

// The bare reference painter: a pressable field saying the choice, and a
// row per option.
Widget _select({
  List<String> options = _fruit,
  String? value,
  ValueChanged<String>? onChanged,
  RawSelectPresentation<String>? presentation,
  bool Function(String option)? isOptionEnabled,
  FocusNode? focusNode,
  RawOpenChangeRequestCallback? onOpenChangeRequested,
  RawSelectOpenPlace pointerOpenPlace = RawSelectOpenPlace.none,
}) => RawSelect<String>(
  pointerOpenPlace: pointerOpenPlace,
  options: options,
  value: value,
  onChanged: onChanged,
  isOptionEnabled: isOptionEnabled,
  focusNode: focusNode,
  onOpenChangeRequested: onOpenChangeRequested,
  semanticLabel: 'Fruit',
  presentation: presentation ?? const RawSelectPresentation.popover(),
  fieldBuilder: (context, field) => RawButton(
    focusNode: field.focusNode,
    onPressed: field.toggle,
    expanded: field.isOpen,
    semanticLabel: 'Fruit',
    semanticValue: field.label,
    excludeSemantics: true,
    builder: (context, states, _) =>
        plainFace(field.label ?? 'Choose', key: _fieldKey),
  ),
  optionBuilder: (context, option, states) {
    _states[option] = states;
    return SizedBox(width: 160, height: 40, child: Text(option));
  },
);

// The words of the widget holding the focus.
String? _focused() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? found;
  void look(Element e) {
    if (found != null) return;
    final w = e.widget;
    if (w is Text) found = w.data;
    e.visitChildElements(look);
  }

  look(context as Element);
  return found;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// A stateful host holding the value.
class _Host extends StatefulWidget {
  const _Host({this.initial, this.presentation, this.told});

  final String? initial;
  final RawSelectPresentation<String>? presentation;
  final List<String>? told;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: _select(
      value: _value,
      presentation: widget.presentation,
      isOptionEnabled: (option) => option != 'Cherry',
      onChanged: (v) {
        widget.told?.add(v);
        setState(() => _value = v);
      },
    ),
  );
}

void main() {
  setUp(_states.clear);

  testWidgets('a press opens the list with no option lit; Down goes to the '
      'chosen one; a press on another chooses it and closes', (tester) async {
    final told = <String>[];
    await tester.pumpWidget(harness(_Host(initial: 'Banana', told: told)));
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect(_states['Banana'], contains(WidgetState.selected));
    expect(_states['Apple'], isNot(contains(WidgetState.selected)));
    for (final states in _states.values) {
      expect(states, isNot(contains(WidgetState.hovered)));
      expect(states, isNot(contains(WidgetState.focused)));
    }
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      isNot(isIn(_fruit)),
      reason: 'the surface holds the keys',
    );
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(), 'Banana', reason: 'the first Down lands on the choice');
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    expect(told, ['Date']);
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Date'), findsOneWidget, reason: 'the field says it');
  });

  testWidgets('opened by the pointer with nothing chosen, Up goes to the last '
      'enabled option', (tester) async {
    await tester.pumpWidget(harness(const _Host()));
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(), 'Date');
  });

  testWidgets('from the keys: Down opens it, Down and Up go round the ends '
      'past a disabled option, Home and End, Enter chooses', (tester) async {
    final told = <String>[];
    await tester.pumpWidget(harness(_Host(initial: 'Apple', told: told)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(), 'Apple');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(), 'Date', reason: 'round past the start');
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(), 'Blueberry', reason: 'Cherry is disabled');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(), 'Date');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(), 'Apple', reason: 'round past the end');
    await _key(tester, LogicalKeyboardKey.end);
    expect(_focused(), 'Date');
    await _key(tester, LogicalKeyboardKey.home);
    expect(_focused(), 'Apple');
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(told, ['Banana']);
    expect(find.text('Apple'), findsNothing);
    expect(_focused(), 'Banana', reason: 'the field has the focus back');
  });

  testWidgets('typed letters go to the next option they start, the same '
      'letter stepping on; a run spells the start', (tester) async {
    await tester.pumpWidget(harness(const _Host(initial: 'Apple')));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.keyB);
    expect(_focused(), 'Banana');
    await _key(tester, LogicalKeyboardKey.keyB);
    expect(_focused(), 'Blueberry');
    await tester.pump(const Duration(seconds: 1));
    await _key(tester, LogicalKeyboardKey.keyB);
    expect(_focused(), 'Banana');
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(_focused(), 'Blueberry');
    await tester.pump(const Duration(seconds: 1));
    await _key(tester, LogicalKeyboardKey.keyC);
    expect(_focused(), 'Blueberry', reason: 'Cherry is disabled');
  });

  testWidgets(
    'pointerOpenPlace chosenNotHighlighted: opened by a pointer, none lit, '
    'the first Down steps on from the chosen option, the first Up back from '
    'it',
    (tester) async {
      Widget app() => harness(
        Align(
          alignment: Alignment.topCenter,
          child: _select(
            value: 'Banana',
            onChanged: (_) {},
            pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
          ),
        ),
      );
      await tester.pumpWidget(app());
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        isNot(isIn(_fruit)),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Blueberry');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_focused(), 'Apple');
    },
  );

  for (final route in [false, true]) {
    testWidgets('pointerOpenPlace chosen: opened by a pointer, the chosen '
        'option is the place, lit as the pointer\'s; the arrows step on from '
        'it${route ? ' (in a route)' : ''}', (tester) async {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: _select(
              value: 'Banana',
              onChanged: (_) {},
              pointerOpenPlace: RawSelectOpenPlace.chosen,
              presentation: route
                  ? RawSelectPresentation.route(
                      (context, menu) => RawBottomSheetRoute<void>(
                        builder: (context, details) => menu.buildList(context),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(_states['Banana'], contains(WidgetState.hovered));
      expect(_states['Banana'], isNot(contains(WidgetState.focused)));
      expect(_states['Apple'], isNot(contains(WidgetState.hovered)));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Blueberry');
      expect(_states['Blueberry'], contains(WidgetState.focused));
      expect(_states['Banana'], isNot(contains(WidgetState.hovered)));
      // The pointer takes the place back.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(1, 1));
      await mouse.moveTo(tester.getCenter(find.text('Apple')));
      await tester.pumpAndSettle();
      expect(_states['Apple'], contains(WidgetState.hovered));
      expect(_states['Apple'], isNot(contains(WidgetState.focused)));
      expect(_states['Blueberry'], isNot(contains(WidgetState.focused)));
    });
  }

  for (final route in [false, true]) {
    testWidgets('pointerOpenPlace chosen: opened by a screen reader\'s tap '
        '(no key, no pointer), the chosen option has the focus and is lit as '
        'the place${route ? ' (in a route)' : ''}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: _select(
              value: 'Banana',
              onChanged: (_) {},
              pointerOpenPlace: RawSelectOpenPlace.chosen,
              presentation: route
                  ? RawSelectPresentation.route(
                      (context, menu) => RawBottomSheetRoute<void>(
                        builder: (context, details) => menu.buildList(context),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Fruit').first);
      await tester.pumpAndSettle();
      expect(_focused(), 'Banana');
      expect(_states['Banana'], contains(WidgetState.hovered));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Blueberry');
      expect(_states['Banana'], isNot(contains(WidgetState.hovered)));
      semantics.dispose();
    });
  }

  testWidgets('pointerOpenPlace chosen: opened by a screen reader with '
      'nothing chosen, none is lit', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: _select(
            onChanged: (_) {},
            pointerOpenPlace: RawSelectOpenPlace.chosen,
          ),
        ),
      ),
    );
    tester.semantics.tap(find.semantics.byLabel('Fruit').first);
    await tester.pumpAndSettle();
    expect(_focused(), 'Apple');
    expect(_states['Apple'], isNot(contains(WidgetState.hovered)));
    semantics.dispose();
  });

  for (final route in [false, true]) {
    testWidgets('pointerOpenPlace chosen: the pointer leaving the list gives '
        'the place back to the chosen option${route ? ' (in a route)' : ''}', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topCenter,
            child: _select(
              value: 'Banana',
              onChanged: (_) {},
              pointerOpenPlace: RawSelectOpenPlace.chosen,
              presentation: route
                  ? RawSelectPresentation.route(
                      (context, menu) => RawBottomSheetRoute<void>(
                        builder: (context, details) => menu.buildList(context),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.byKey(_fieldKey)));
      await tester.pump();
      await mouse.down(tester.getCenter(find.byKey(_fieldKey)));
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.text('Date')));
      await tester.pumpAndSettle();
      expect(_states['Date'], contains(WidgetState.hovered));
      expect(_states['Banana'], isNot(contains(WidgetState.hovered)));
      // Off the list, to a corner of the screen.
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_states['Banana'], contains(WidgetState.hovered));
      expect(_states['Date'], isNot(contains(WidgetState.hovered)));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Blueberry');
    });
  }

  testWidgets("an option's focus node is named by its words", (tester) async {
    await tester.pumpWidget(harness(const _Host(initial: 'Banana')));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.enter);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Banana');
  });

  testWidgets('buildList spaces the rows by spacing, inside padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topCenter,
          child: _select(
            onChanged: (_) {},
            presentation: RawSelectPresentation.popover(
              surfaceBuilder: (context, info, menu) => menu.buildList(
                context,
                padding: const EdgeInsets.all(5),
                spacing: 6,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    final apple = tester.getTopLeft(find.text('Apple'));
    final banana = tester.getTopLeft(find.text('Banana'));
    expect(banana.dy - apple.dy, 40 + 6);
  });

  testWidgets('a run that spells nothing starts over from its last letter', (
    tester,
  ) async {
    await tester.pumpWidget(harness(const _Host(initial: 'Apple')));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.keyB);
    await _key(tester, LogicalKeyboardKey.keyB);
    expect(_focused(), 'Blueberry');
    await _key(tester, LogicalKeyboardKey.keyD);
    expect(_focused(), 'Date', reason: '"bbd" spells nothing: "d" alone');
  });

  testWidgets('Escape closes it unchanged, the focus back on the field', (
    tester,
  ) async {
    final told = <String>[];
    await tester.pumpWidget(harness(_Host(initial: 'Apple', told: told)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Banana'), findsNothing);
    expect(told, isEmpty);
    expect(_focused(), 'Apple');
  });

  testWidgets('no onChanged, or no options: the field gets no open', (
    tester,
  ) async {
    await tester.pumpWidget(harness(Center(child: _select(value: 'Apple'))));
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsNothing);
    await tester.pumpWidget(
      harness(
        Center(
          child: _select(options: const [], onChanged: (_) {}),
        ),
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(find.text('Choose'), findsOneWidget);
  });

  testWidgets('a screen reader hears the field expanded and its value, and '
      'the chosen option selected', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(const _Host(initial: 'Banana')));
    expect(
      tester.getSemantics(find.byKey(_fieldKey)),
      isSemantics(
        label: 'Fruit',
        value: 'Banana',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    final option = tester.getSemantics(find.text('Banana').last);
    expect(
      option.getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
  });

  testWidgets('onOpenChangeRequested may refuse the open', (tester) async {
    final heard = <RawOpenChangeRequest>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _select(
            value: 'Apple',
            onChanged: (_) {},
            onOpenChangeRequested: (r) {
              heard.add(r);
              return false;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsNothing);
    expect(heard, [
      const RawOpenChangeRequest(
        open: true,
        reason: RawOpenChangeReason.anchor,
      ),
    ]);
  });

  testWidgets('consumeOutsideTaps: the tap that closes it goes no further; '
      'padding scrolls with the rows', (tester) async {
    var behind = 0;
    await tester.pumpWidget(
      harness(
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => behind++,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: _select(
                value: 'Apple',
                onChanged: (_) {},
                presentation: RawSelectPresentation.popover(
                  consumeOutsideTaps: true,
                  surfaceBuilder: (context, info, menu) =>
                      menu.buildList(context, padding: const EdgeInsets.all(6)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byKey(_fieldKey));
    await tester.pumpAndSettle();
    final list = find.byType(SingleChildScrollView);
    expect(
      tester.getTopLeft(find.text('Apple').last) - tester.getTopLeft(list),
      const Offset(6, 6),
    );
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsNothing);
    expect(behind, 0);
  });

  testWidgets('a finger takes an option of a list that opens on the chosen '
      'one, and nothing under it hears the press', (tester) async {
    for (final consumes in [false, true]) {
      var page = 0;
      final told = <String>[];
      await tester.pumpWidget(
        harness(
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => page++,
            child: Align(
              alignment: Alignment.topCenter,
              child: _select(
                value: 'Apple',
                onChanged: told.add,
                pointerOpenPlace: RawSelectOpenPlace.chosen,
                presentation: RawSelectPresentation.popover(
                  consumeOutsideTaps: consumes,
                  surfaceBuilder: (context, info, menu) =>
                      menu.buildList(context),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      page = 0;
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(told, ['Banana'], reason: 'consumeOutsideTaps: $consumes');
      expect(page, 0, reason: 'consumeOutsideTaps: $consumes');
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('presented in a route', () {
    RawSelectPresentation<String> sheet() => RawSelectPresentation.route(
      (context, menu) => RawBottomSheetRoute<void>(
        semanticLabel: menu.semanticLabel,
        builder: (context, details) => menu.buildList(context),
      ),
    );

    testWidgets('the look\'s sheet holds the list: opened by a pointer it '
        'lights none, the first Down goes to the chosen one, a press chooses '
        'and closes it', (tester) async {
      final told = <String>[];
      await tester.pumpWidget(
        harness(_Host(initial: 'Banana', presentation: sheet(), told: told)),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget);
      // Opened by a pointer: the list holds the keys, no option lit.
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        isNot(isIn(_fruit)),
      );
      expect(_states['Banana'], isNot(contains(WidgetState.focused)));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Banana', reason: 'the first Down: the chosen one');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_focused(), 'Date', reason: 'past the disabled Cherry');
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(told, ['Date']);
      expect(find.text('Apple'), findsNothing);
      expect(_focused(), 'Date', reason: 'the field has the focus back');
    });

    testWidgets('a wheel or any control of the look\'s chooses through '
        'menu.choose', (tester) async {
      final told = <String>[];
      await tester.pumpWidget(
        harness(
          _Host(
            initial: 'Apple',
            told: told,
            presentation: RawSelectPresentation.route(
              (context, menu) => RawBottomSheetRoute<void>(
                builder: (context, details) => RawButton(
                  onPressed: () => menu.choose(menu.options.last),
                  builder: (context, states, _) => const Text('Last'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Last'));
      await tester.pumpAndSettle();
      expect(told, ['Date']);
      expect(find.text('Last'), findsNothing);
    });

    testWidgets('Enter and Down on the field open it, on the chosen option', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(_Host(initial: 'Apple', presentation: sheet())),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.arrowDown,
      ]) {
        await _key(tester, key);
        expect(find.text('Banana'), findsOneWidget);
        expect(_focused(), 'Apple');
        await _key(tester, LogicalKeyboardKey.escape);
        expect(find.text('Banana'), findsNothing);
      }
    });

    testWidgets('a letter opens it at an option, and Alt with Up takes that', (
      tester,
    ) async {
      final told = <String>[];
      await tester.pumpWidget(
        harness(_Host(initial: 'Apple', presentation: sheet(), told: told)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD, character: 'd');
      await tester.pumpAndSettle();
      expect(_focused(), 'Date');
      expect(told, isEmpty);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      expect(told, ['Date']);
      expect(find.text('Banana'), findsNothing);
    });

    testWidgets('useRootNavigator puts the route on the root navigator, over '
        'a nested one', (tester) async {
      final nested = GlobalKey<NavigatorState>();
      final told = <String>[];
      await tester.pumpWidget(
        harness(
          Navigator(
            key: nested,
            onGenerateRoute: (settings) => PageRouteBuilder<void>(
              pageBuilder: (context, _, _) => _Host(
                initial: 'Apple',
                told: told,
                presentation: RawSelectPresentation.route(
                  (context, menu) => RawBottomSheetRoute<void>(
                    builder: (context, details) => menu.buildList(context),
                  ),
                  useRootNavigator: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget);
      expect(nested.currentState!.canPop(), isFalse, reason: 'not nested');
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(told, ['Date']);
      expect(find.text('Banana'), findsNothing);
    });

    testWidgets('Escape closes the route unchanged', (tester) async {
      final told = <String>[];
      await tester.pumpWidget(
        harness(_Host(initial: 'Apple', presentation: sheet(), told: told)),
      );
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Banana'), findsNothing);
      expect(told, isEmpty);
    });
  });

  group('in a form', () {
    testWidgets("a server's error shows through RawFormField's "
        'forceErrorText, and a failed submit focuses the field', (
      tester,
    ) async {
      final node = FocusNode(debugLabel: 'select');
      addTearDown(node.dispose);
      final form = GlobalKey<RawFormState>();
      Widget app({String? server}) => harness(
        RawForm(
          key: form,
          child: Column(
            children: [
              RawFormField<String>(
                focusNode: node,
                forceErrorText: server,
                validator: (v) => v == null ? 'Pick one' : null,
                builder: (field) => Column(
                  children: [
                    _select(
                      value: field.value,
                      focusNode: node,
                      onChanged: field.didChange,
                    ),
                    Text(field.errorText ?? 'no error'),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app(server: 'Sold out'));
      expect(find.text('Sold out'), findsOneWidget);
      await tester.pumpWidget(app());
      expect(find.text('no error'), findsOneWidget);
      form.currentState!.submit();
      await tester.pumpAndSettle();
      expect(find.text('Pick one'), findsOneWidget);
      expect(node.hasPrimaryFocus, isTrue);
    });
  });
}
