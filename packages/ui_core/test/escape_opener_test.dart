// Escape closes what a button opened, also when a finger or a mouse pressed the
// button and left the focus where it was, and the button gets the focus.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _button(String label, VoidCallback onPressed, {FocusNode? node}) =>
    RawButton(
      focusNode: node,
      onPressed: onPressed,
      minimumSize: const Size(80, 40),
      builder: (context, states, _) => Text(label),
    );

// A design system's own menu route.
class _MenuRoute extends PopupRoute<void> {
  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => 'Close';
  @override
  Duration get transitionDuration => const Duration(milliseconds: 100);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Center(
    child: SizedBox(
      width: 200,
      height: 100,
      child: _button('First', () {}, node: _row),
    ),
  );

  final _row = FocusNode();

  @override
  TickerFuture didPush() {
    final pushed = super.didPush();
    _row.requestFocus();
    return pushed;
  }

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }
}

Widget _popover({bool focusOnOpen = true, bool arrowKeyNavigation = false}) =>
    RawPopover(
      focusOnOpen: focusOnOpen,
      arrowKeyNavigation: arrowKeyNavigation,
      anchorBuilder: (context, anchor) => _button('Open', anchor.toggle),
      overlayBuilder: (context, info) =>
          SizedBox(width: 120, height: 100, child: _button('First', () {})),
    );

Widget _opens(void Function(BuildContext context) open) =>
    Builder(builder: (context) => _button('Open', () => open(context)));

final Map<String, Widget Function()> _parts = {
  'a popover': _popover,
  'a popover that leaves the focus': () => _popover(focusOnOpen: false),
  'a menu': () => _popover(arrowKeyNavigation: true),
  'a route of its own': () =>
      _opens((context) => Navigator.of(context).push(_MenuRoute())),
  'a dialog': () => _opens((context) => _modal(context, const Text('First'))),
};

void _modal(BuildContext context, Widget child) => unawaited(
  Navigator.of(context).push(
    RawModalRoute<void>(builder: (context, details) => Center(child: child)),
  ),
);

final Finder _open = find.text('First');

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

// Whether the control that shows [label] has the focus.
bool _focused(WidgetTester tester, String label) =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<State<RawButton>>() ==
    tester.state(
      find.ancestor(of: find.text(label), matching: find.byType(RawButton)),
    );

void main() {
  late FocusNode field;
  setUp(() => field = FocusNode(debugLabel: 'field'));
  tearDown(() => field.dispose());

  Widget page(Widget part) => harness(
    Column(
      children: [
        SizedBox(
          width: 300,
          child: RawTextField(
            focusNode: field,
            style: const TextStyle(fontSize: 16),
            cursorColor: const Color(0xff000000),
          ),
        ),
        const SizedBox(height: 200),
        part,
        _button('Other', () {}),
      ],
    ),
  );

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      for (final typing in [false, true]) {
        testWidgets('Escape closes $name opened by ${kind.name}'
            '${typing ? ' with the focus in a field' : ''}', (tester) async {
          await tester.pumpWidget(page(part()));
          if (typing) {
            field.requestFocus();
            await tester.pumpAndSettle();
          }
          await tester.tap(find.text('Open'), kind: kind);
          await tester.pumpAndSettle();
          expect(_open, findsOne);
          await _escape(tester);
          expect(_open, findsNothing);
          // A route gives the focus back to the field that had it.
          final toField = typing && field.hasPrimaryFocus;
          expect(_focused(tester, 'Open') || toField, isTrue);
          if (!typing) expect(_focused(tester, 'Open'), isTrue);
        });
      }
    }

    testWidgets('a finger beside $name closes it, and brings no keyboard', (
      tester,
    ) async {
      await tester.pumpWidget(page(part()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(790, 590));
      await tester.pumpAndSettle();
      expect(_open, findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(FocusManager.instance.highlightMode, FocusHighlightMode.touch);
    });
  }

  testWidgets('Escape that leaves a field gives no button the focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                FocusManager.instance.primaryFocus?.unfocus(),
          },
          child: Focus(
            debugLabel: 'inner',
            child: Builder(
              builder: (context) => GestureDetector(
                onTap: () => Focus.of(context).requestFocus(),
                child: const Text('Search'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Other'));
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'inner');
    await _escape(tester);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
  });

  testWidgets('the last pressed button is the one of its own page', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        _opens(
          (context) => _modal(
            context,
            _opens((context) => _modal(context, const Text('First'))),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open').last);
    await tester.pumpAndSettle();
    expect(_open, findsOne);
    await _escape(tester);
    expect(_open, findsNothing);
    expect(find.text('Open'), findsNWidgets(2));
    final inner = FocusManager.instance.primaryFocus!;
    expect(
      inner.rect.contains(tester.getCenter(find.text('Open').last)),
      isTrue,
    );
    await _escape(tester);
    expect(find.text('Open'), findsOne);
    expect(_focused(tester, 'Open'), isTrue);
  });

  testWidgets('Escape closes a popover the app opened after the page has had '
      'it', (tester) async {
    final menu = MenuController();
    var taken = 0;
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      page(
        Column(
          children: [
            RawPopover(
              controller: menu,
              focusOnOpen: false,
              anchorBuilder: (context, anchor) => const Text('Here'),
              overlayBuilder: (context, info) => const Text('First'),
            ),
            Focus(
              focusNode: node,
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent || taken > 0) {
                  return KeyEventResult.ignored;
                }
                taken++;
                return KeyEventResult.handled;
              },
              child: const SizedBox(width: 10, height: 10),
            ),
          ],
        ),
      ),
    );
    node.requestFocus();
    await tester.pumpAndSettle();
    menu.open();
    await tester.pumpAndSettle();
    await _escape(tester);
    expect(taken, 1);
    expect(_open, findsOne);
    await _escape(tester);
    expect(_open, findsNothing);
    expect(node.hasPrimaryFocus, isTrue, reason: 'nothing pressed opened it');
  });
}
