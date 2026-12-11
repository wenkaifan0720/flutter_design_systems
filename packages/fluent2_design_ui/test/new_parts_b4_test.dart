// Round B part 4 in Fluent2 (looks 5.2.0 on ui_core 3.5.0): the tour walks
// next, back and done; Escape skips and the focus returns; Tab stays in the
// card; the card flips above a target near the bottom; right to left; the
// screen reader hears the step and not the screen behind; 200% text; Reduce
// Motion.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawTourBarrier, RawWidgetsLocalizations;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

final _find = GlobalKey(debugLabel: 'find');
final _add = GlobalKey(debugLabel: 'add');

class _Host extends StatefulWidget {
  const _Host({this.log, this.addAtBottom = false});

  final List<String>? log;
  final bool addAtBottom;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? step;
  final FocusNode start = FocusNode(debugLabel: 'start');

  @override
  void dispose() {
    start.dispose();
    super.dispose();
  }

  Widget _target(String label, Key key) => RawButton(
    key: key,
    onPressed: () {},
    semanticLabel: label,
    builder: (context, states, child) =>
        SizedBox(width: 96, height: 40, child: Center(child: Text(label))),
  );

  @override
  Widget build(BuildContext context) => Fluent2Tour(
    steps: [
      Fluent2TourStep(
        target: _find,
        title: 'Search',
        body: 'Find any task by its words.',
      ),
      Fluent2TourStep(
        target: _add,
        title: 'New task',
        body: 'Add a task to today.',
      ),
      const Fluent2TourStep(title: 'All set', body: 'That is the tour.'),
    ],
    step: step,
    onStepChanged: (next) {
      widget.log?.add('step $next');
      setState(() => step = next);
    },
    onFinish: () => widget.log?.add('finish'),
    onSkip: () => widget.log?.add('skip'),
    child: Stack(
      children: [
        PositionedDirectional(
          start: 16,
          top: 16,
          child: Focus(focusNode: start, child: _target('Find', _find)),
        ),
        PositionedDirectional(
          end: 16,
          top: widget.addAtBottom ? null : 200,
          bottom: widget.addAtBottom ? 16 : null,
          child: _target('Add', _add),
        ),
      ],
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = const Size(420, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

_HostState _host(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host));

Future<void> _startAt(WidgetTester tester, int? step) async {
  _host(tester).setStep(step);
  await tester.pumpAndSettle();
}

extension on _HostState {
  // The test drives the host's step as its app would.
  // ignore: invalid_use_of_protected_member
  void setStep(int? s) => setState(() => step = s);
}

// The words of the control that holds the focus.
String? _focused(WidgetTester tester) {
  final at = FocusManager.instance.primaryFocus?.context;
  if (at == null) return null;
  final texts = find.descendant(
    of: find.byElementPredicate((e) => e == at),
    matching: find.byType(Text),
  );
  if (texts.evaluate().isEmpty) return null;
  return tester.widget<Text>(texts.first).data;
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the tour walks next, back and done', (tester) async {
    final log = <String>[];
    await _pump(tester, _Host(log: log));
    await _startAt(tester, 0);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    await _press(tester, 'Next');
    expect(find.text('2 of 3'), findsOneWidget);
    await _press(tester, 'Back');
    expect(find.text('1 of 3'), findsOneWidget);
    await _press(tester, 'Next');
    await _press(tester, 'Next');
    expect(find.text('All set'), findsOneWidget);
    // Skip is the dismiss at the title's end; the last step has none.
    expect(find.byType(Fluent2IconButton), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    await _press(tester, 'Done');
    expect(log, contains('finish'));
    expect(_host(tester).step, isNull);
    expect(find.text('All set'), findsNothing);
  });

  testWidgets('Next takes the first focus; Escape skips and the focus '
      'returns', (tester) async {
    final log = <String>[];
    await _pump(tester, _Host(log: log));
    _host(tester).start.requestFocus();
    await tester.pump();
    await _startAt(tester, 0);
    expect(_focused(tester)?.toUpperCase(), 'NEXT');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(log, contains('skip'));
    expect(_host(tester).step, isNull);
    expect(_host(tester).start.hasPrimaryFocus, isTrue);
  });

  testWidgets('Tab stays inside the card', (tester) async {
    await _pump(tester, const _Host());
    await _startAt(tester, 1);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus!.context!;
      // The dismiss (Skip), Back or Next: each inside the card.
      expect(
        find.ancestor(
          of: find.byElementPredicate((e) => e == at),
          matching: find.byType(Fluent2TeachingPopover),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('the card stands below a target, above one near the bottom', (
    tester,
  ) async {
    await _pump(tester, const _Host());
    await _startAt(tester, 0);
    expect(
      tester.getRect(find.text('1 of 3')).top,
      greaterThan(tester.getRect(find.byKey(_find)).bottom),
    );
    await _pump(tester, const _Host(addAtBottom: true));
    await _startAt(tester, 1);
    expect(
      tester.getRect(find.text('Next')).bottom,
      lessThan(tester.getRect(find.byKey(_add)).top),
    );
  });

  testWidgets('right to left the card lines up from the right', (tester) async {
    await _pump(tester, const _Host());
    await _startAt(tester, 0);
    final ltr = tester.getRect(find.text('1 of 3'));
    await _pump(tester, const _Host(), direction: TextDirection.rtl);
    await _startAt(tester, 0);
    final rtl = tester.getRect(find.text('1 of 3'));
    expect(ltr.center.dx, lessThan(210));
    expect(rtl.center.dx, greaterThan(210));
  });

  testWidgets('a screen reader hears the step; the screen behind is hidden', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const _Host());
    expect(find.semantics.byLabel('Add'), findsOne);
    await _startAt(tester, 0);
    expect(find.semantics.byLabel('Add'), findsNothing);
    final card = tester
        .getSemantics(find.bySemanticsLabel('Search, Step 1 of 3'))
        .getSemanticsData();
    expect(card.flagsCollection.scopesRoute, isTrue);
    expect(card.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });

  testWidgets('at 200% text the card stands inside the screen', (tester) async {
    await _pump(tester, const _Host(), textScale: 2);
    for (final step in [0, 1, 2]) {
      await _startAt(tester, step);
      expect(tester.takeException(), isNull);
      final next = tester.getRect(
        find.text('Next').evaluate().isEmpty
            ? find.text('Done')
            : find.text('Next'),
      );
      expect(next.right, lessThanOrEqualTo(420));
      expect(next.bottom, lessThanOrEqualTo(800));
      expect(next.left, greaterThanOrEqualTo(0));
    }
  });

  testWidgets('a step glides; under Reduce Motion the spotlight moves at '
      'once', (tester) async {
    Future<(Rect, Rect)> holes({required bool reduce}) async {
      await _pump(tester, const _Host(), reduceMotion: reduce);
      await _startAt(tester, 0);
      _host(tester).setStep(1);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final early = tester
          .widget<RawTourBarrier>(find.byType(RawTourBarrier))
          .hole!;
      await tester.pumpAndSettle();
      final late = tester
          .widget<RawTourBarrier>(find.byType(RawTourBarrier))
          .hole!;
      return (early, late);
    }

    final (glide, settled) = await holes(reduce: false);
    expect(glide, isNot(settled));
    final (jump, landed) = await holes(reduce: true);
    expect(jump, landed);
  });
}
