// RawTextSelectionMenuBar: Cupertino's toolbar paging (its
// text_selection_toolbar_test's paging tests, on the bar alone), and what the
// bar adds: focus that moves along the pages, a fling either way in either
// direction, and motion that follows RawMotionScope.

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class TestBox extends SizedBox {
  const TestBox({super.key}) : super(width: itemWidth, height: itemHeight);

  static const double itemHeight = 44.0;
  static const double itemWidth = 100.0;
}

const double _controlWidth = 50;

Widget _control(BuildContext context, VoidCallback onPressed, String name) =>
    RawButton(
      onPressed: onPressed,
      semanticLabel: name,
      builder: (context, states, child) => child!,
      child: SizedBox(width: _controlWidth, height: 20, child: Text(name)),
    );

RawTextSelectionMenuBar _bar(
  List<Widget> children, {
  RawMotion? motion,
  FocusNode? previous,
  FocusNode? next,
}) => RawTextSelectionMenuBar(
  motion: motion,
  previousBuilder: (context, onPressed) => RawButton(
    onPressed: onPressed,
    focusNode: previous,
    semanticLabel: 'previous',
    builder: (context, states, child) => child!,
    child: const SizedBox(
      width: _controlWidth,
      height: 20,
      child: Text('previous'),
    ),
  ),
  nextBuilder: (context, onPressed) => RawButton(
    onPressed: onPressed,
    focusNode: next,
    semanticLabel: 'next',
    builder: (context, states, child) => child!,
    child: const SizedBox(
      width: _controlWidth,
      height: 20,
      child: Text('next'),
    ),
  ),
  children: children,
);

Widget _app(
  Widget child, {
  double width = 750,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, _) => Directionality(
    textDirection: textDirection,
    child: DefaultTextStyle(
      style: const TextStyle(fontSize: 10, color: Color(0xFF000000)),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: child,
        ),
      ),
    ),
  ),
);

Finder _previous() => find.text('previous');
Finder _next() => find.text('next');

// A focusable item, [index] its name.
Widget _item(int index, {FocusNode? focusNode}) => RawButton(
  onPressed: () {},
  focusNode: focusNode,
  semanticLabel: 'item $index',
  builder: (context, states, child) => child!,
  child: SizedBox(
    width: TestBox.itemWidth,
    height: TestBox.itemHeight,
    child: Text('$index'),
  ),
);

// The items of the page shown, by name.
List<String> _shown(int count) => [
  for (var i = 0; i < count; i++)
    if (find.text('$i').evaluate().isNotEmpty) '$i',
];

// A semantics label that starts with [name] (a button's label, then its text).
RegExp _label(String name) => RegExp('^${RegExp.escape(name)}(\n|\$)');

void main() {
  testWidgets('paginates children if they overflow', (tester) async {
    late StateSetter setState;
    final children = List<Widget>.generate(7, (i) => const TestBox());
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setter) {
            setState = setter;
            return _bar(List.of(children));
          },
        ),
      ),
    );

    // All children fit, so they are all rendered.
    expect(find.byType(TestBox), findsNWidgets(children.length));
    expect(_next(), findsNothing);
    expect(_previous(), findsNothing);

    // Adding one more child makes the children overflow.
    setState(() => children.add(const TestBox()));
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(7));
    expect(_next(), findsOneWidget);
    expect(_previous(), findsNothing);

    // The next page, the last: no next control.
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(1));
    expect(_next(), findsNothing);
    expect(_previous(), findsOneWidget);

    // Back to the first page.
    await tester.tap(_previous());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(7));
    expect(_next(), findsOneWidget);
    expect(_previous(), findsNothing);

    // Fifteen children make three pages.
    setState(() => children.addAll(List<Widget>.filled(7, const TestBox())));
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(7));

    // With the previous control beside them, six fit on the second page.
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(6));
    expect(_next(), findsOneWidget);
    expect(_previous(), findsOneWidget);

    // The last page needs no next control, so its last child has that
    // room too (Cupertino's keeps it free: a child it would not fit there
    // moves to a page of its own).
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(2));
    expect(_next(), findsNothing);
    expect(_previous(), findsOneWidget);

    await tester.tap(_previous());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(6));
    await tester.tap(_previous());
    await tester.pumpAndSettle();
    expect(find.byType(TestBox), findsNWidgets(7));
    expect(_previous(), findsNothing);
  });

  testWidgets('does not paginate if children fit with zero margin', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _bar(List<Widget>.generate(7, (i) => const TestBox())),
        width: 7 * TestBox.itemWidth,
      ),
    );
    expect(find.byType(TestBox), findsNWidgets(7));
    expect(_next(), findsNothing);
    expect(_previous(), findsNothing);
    expect(
      tester.getSize(find.byType(RawTextSelectionMenuBar)),
      const Size(7 * TestBox.itemWidth, TestBox.itemHeight),
    );
  });

  for (final textDirection in TextDirection.values) {
    testWidgets('the controls stand at the ends of a page ($textDirection)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _bar([for (var i = 0; i < 15; i++) _item(i)]),
          textDirection: textDirection,
        ),
      );
      await tester.tap(_next());
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(RawTextSelectionMenuBar));
      final previous = tester.getRect(find.byType(RawButton).at(0));
      final next = tester.getRect(find.byType(RawButton).last);
      final first = tester.getRect(find.text('7'));
      final ltr = textDirection == TextDirection.ltr;
      // The previous control starts the line, the next ends it, the
      // children between them in order.
      expect(ltr ? previous.left : previous.right, ltr ? bar.left : bar.right);
      expect(ltr ? next.right : next.left, ltr ? bar.right : bar.left);
      expect(
        ltr ? first.left : first.right,
        ltr ? previous.right : previous.left,
      );
      expect(
        tester.getCenter(find.text('8')).dx,
        ltr ? greaterThan(first.center.dx) : lessThan(first.center.dx),
      );
    });
  }

  testWidgets('every child and control takes the height of the tallest', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _bar([
          for (var i = 0; i < 9; i++)
            i == 8 ? const SizedBox(width: 100, height: 60) : _item(i),
        ]),
      ),
    );
    final height = tester.getSize(find.byType(RawTextSelectionMenuBar)).height;
    expect(height, 60);
    expect(tester.getSize(find.byType(RawButton).at(1)).height, 60);
    expect(tester.getSize(find.byType(RawButton).last).height, 60);
    await tester.tap(_next());
    await tester.pumpAndSettle();
    // The same height on the page without the tallest.
    expect(tester.getSize(find.byType(RawTextSelectionMenuBar)).height, 60);
    expect(tester.getSize(find.byType(RawButton).first).height, 60);
  });

  testWidgets("a child too wide for a page alone gets the page's room", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _bar([
          const SizedBox(width: double.infinity, height: 44, child: Text('0')),
          for (var i = 1; i < 4; i++) _item(i),
        ]),
      ),
    );
    // Room for the next control beside it.
    expect(tester.getSize(find.text('0')).width, 750 - _controlWidth);
    expect(_shown(4), ['0']);
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(_shown(4), ['1', '2', '3']);
  });

  for (final textDirection in TextDirection.values) {
    testWidgets(
      'a fling toward the start turns to the next page, toward the end '
      'back ($textDirection)',
      (tester) async {
        await tester.pumpWidget(
          _app(
            _bar([for (var i = 0; i < 15; i++) _item(i)]),
            textDirection: textDirection,
          ),
        );
        final start = textDirection == TextDirection.ltr ? -1.0 : 1.0;
        await tester.fling(
          find.byType(RawTextSelectionMenuBar),
          Offset(200 * start, 0),
          1000,
        );
        await tester.pumpAndSettle();
        expect(_shown(15).first, '7');
        await tester.fling(
          find.byType(RawTextSelectionMenuBar),
          Offset(-200 * start, 0),
          1000,
        );
        await tester.pumpAndSettle();
        expect(_shown(15).first, '0');
        // No page before the first.
        await tester.fling(
          find.byType(RawTextSelectionMenuBar),
          Offset(-200 * start, 0),
          1000,
        );
        await tester.pumpAndSettle();
        expect(_shown(15).first, '0');
      },
    );
  }

  testWidgets(
    'Tab goes through every child, and the bar turns to the page of the '
    'one it reaches',
    (tester) async {
      final items = [for (var i = 0; i < 15; i++) FocusNode()];
      final previous = FocusNode();
      final next = FocusNode();
      addTearDown(() {
        for (final node in [...items, previous, next]) {
          node.dispose();
        }
      });
      await tester.pumpWidget(
        _app(
          _bar(
            [for (var i = 0; i < 15; i++) _item(i, focusNode: items[i])],
            previous: previous,
            next: next,
          ),
        ),
      );
      await tester.pumpAndSettle();
      items[0].requestFocus();
      await tester.pumpAndSettle();

      Future<void> tab({bool back = false}) async {
        if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
        await tester.pumpAndSettle();
      }

      // The first page's children, then its next control.
      for (var i = 1; i < 7; i++) {
        await tab();
        expect(items[i].hasPrimaryFocus, isTrue, reason: 'item $i');
      }
      await tab();
      expect(next.hasPrimaryFocus, isTrue);
      // On to the second page's first child: the bar turns to its page.
      await tab();
      expect(items[7].hasPrimaryFocus, isTrue);
      expect(_shown(15), ['7', '8', '9', '10', '11', '12']);
      // Back: its previous control, then the first page's last child.
      await tab(back: true);
      expect(previous.hasPrimaryFocus, isTrue);
      await tab(back: true);
      expect(items[6].hasPrimaryFocus, isTrue);
      expect(_shown(15).first, '0');
      // A child on the last page, reached through the ones before it.
      for (var i = 0; i < 9; i++) {
        await tab();
      }
      expect(items[13].hasPrimaryFocus, isTrue);
      expect(_shown(15), ['13', '14']);
      // No next control to stop at on the last page.
      await tab();
      expect(items[14].hasPrimaryFocus, isTrue);
    },
  );

  testWidgets(
    'a control pressed by key that leaves with its page hands the focus to '
    'the other',
    (tester) async {
      final previous = FocusNode();
      final next = FocusNode();
      addTearDown(previous.dispose);
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          _bar(
            [for (var i = 0; i < 8; i++) _item(i)],
            previous: previous,
            next: next,
          ),
        ),
      );
      await tester.pumpAndSettle();
      next.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_shown(8), ['7']);
      expect(previous.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(_shown(8).first, '0');
      expect(next.hasPrimaryFocus, isTrue);
    },
  );

  testWidgets(
    'a control that stays keeps the focus, and one that does not show takes '
    'none',
    (tester) async {
      final previous = FocusNode();
      final next = FocusNode();
      addTearDown(previous.dispose);
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          _bar(
            [for (var i = 0; i < 15; i++) _item(i)],
            previous: previous,
            next: next,
          ),
        ),
      );
      await tester.pumpAndSettle();
      previous.requestFocus();
      await tester.pump();
      expect(previous.hasFocus, isFalse);
      next.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_shown(15).first, '7');
      expect(next.hasPrimaryFocus, isTrue);
    },
  );

  testWidgets('only the page shown is in the semantics tree', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(_bar([for (var i = 0; i < 8; i++) _item(i)])));
    expect(find.semantics.byLabel(_label('item 6')), findsOne);
    expect(find.semantics.byLabel(_label('item 7')), findsNothing);
    expect(find.semantics.byLabel(_label('previous')), findsNothing);
    // No scroll actions from the fling: the controls turn the page.
    final bar = tester
        .getSemantics(find.byType(RawTextSelectionMenuBar))
        .getSemanticsData();
    expect(bar.hasAction(SemanticsAction.scrollLeft), isFalse);
    expect(bar.hasAction(SemanticsAction.scrollRight), isFalse);
    tester.semantics.tap(find.semantics.byLabel(_label('next')));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(_label('item 6')), findsNothing);
    expect(find.semantics.byLabel(_label('item 7')), findsOne);
    expect(find.semantics.byLabel(_label('next')), findsNothing);
    expect(find.semantics.byLabel(_label('previous')), findsOne);
    semantics.dispose();
  });

  testWidgets('other children start again at the first page', (tester) async {
    Widget bar(int count) =>
        _app(_bar([for (var i = 0; i < count; i++) _item(i)]));
    await tester.pumpWidget(bar(15));
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(_shown(15).first, '7');
    // The same children again: the page stays.
    await tester.pumpWidget(bar(15));
    await tester.pumpAndSettle();
    expect(_shown(15).first, '7');
    await tester.pumpWidget(bar(14));
    await tester.pumpAndSettle();
    expect(_shown(14).first, '0');
  });

  testWidgets('a turn fades the page out and the next in, as Cupertino\'s', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_bar([for (var i = 0; i < 8; i++) _item(i)])));
    double opacity() => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RawTextSelectionMenuBar),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
    await tester.tap(_next());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity(), inExclusiveRange(0, 1));
    expect(_shown(8).first, '0');
    await tester.pump(const Duration(milliseconds: 70));
    expect(_shown(8), ['7']);
    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });

  testWidgets('a turn lands at once with motion off', (tester) async {
    await tester.pumpWidget(
      _app(
        RawMotionScope(
          mode: RawMotionMode.off,
          child: _bar([for (var i = 0; i < 8; i++) _item(i)]),
        ),
      ),
    );
    await tester.tap(_next());
    await tester.pump();
    expect(_shown(8), ['7']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a motion given drives the turn', (tester) async {
    await tester.pumpWidget(
      _app(
        _bar(
          [for (var i = 0; i < 8; i++) _item(i)],
          motion: const RawMotion.timed(duration: Duration(milliseconds: 400)),
        ),
      ),
    );
    await tester.tap(_next());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_shown(8).first, '0');
    await tester.pumpAndSettle();
    expect(_shown(8), ['7']);
  });

  test('says its builders and motion', () {
    final properties = DiagnosticPropertiesBuilder();
    _bar(const [], motion: RawMotion.none).debugFillProperties(properties);
    expect(
      properties.properties.map((property) => property.name),
      containsAll(['previousBuilder', 'nextBuilder', 'motion']),
    );
  });

  // A bar that needs no control builder for its control's own label.
  testWidgets('builds each control from its builder', (tester) async {
    await tester.pumpWidget(
      _app(
        RawTextSelectionMenuBar(
          previousBuilder: (context, onPressed) =>
              _control(context, onPressed, 'back'),
          nextBuilder: (context, onPressed) =>
              _control(context, onPressed, 'more'),
          children: [for (var i = 0; i < 8; i++) _item(i)],
        ),
      ),
    );
    expect(find.text('more'), findsOne);
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();
    expect(find.text('back'), findsOne);
  });
}
