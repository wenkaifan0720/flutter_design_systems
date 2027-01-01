// Moving the panels of a window: by mouse, finger, keyboard and screen reader.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/web_views.dart';
import 'package:ui_core/ui_core.dart';

const _layout = RawDockLayout(
  RawDockSplit(
    children: [
      RawDockGroup(['tasks'], extent: 200),
      RawDockGroup(['one', 'two', 'three'], id: 'middle'),
      RawDockGroup(['notes'], extent: 400),
    ],
  ),
);

class _Content extends StatefulWidget {
  const _Content(this.id);

  final String id;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  static final built = <String>[];
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    built.add(widget.id);
    return Focus(
      focusNode: focus,
      child: SizedBox.expand(child: Text('${widget.id} panel')),
    );
  }
}

class _App extends StatefulWidget {
  const _App({
    this.direction = TextDirection.ltr,
    this.fixed = const {},
    this.minWidth = 100,
  });

  final TextDirection direction;
  final Set<String> fixed;
  final double minWidth;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  RawDockLayout layout = _layout;
  int changes = 0;

  void go(RawDockLayout Function(RawDockLayout layout) to) =>
      setState(() => layout = to(layout));

  // The panels of each group, in reading order.
  List<String> get groups {
    final found = <String>[];
    void look(RawDockNode node) {
      switch (node) {
        case RawDockGroup(:final panels):
          found.add(panels.join(' '));
        case RawDockSplit(:final children):
          children.forEach(look);
      }
    }

    look(layout.root);
    return found;
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.direction,
    child: RawDockView(
      layout: layout,
      onChanged: (next) => setState(() {
        layout = next;
        changes++;
      }),
      panelOf: (id) => RawDockPanel(
        label: id,
        closable: true,
        movable: !widget.fixed.contains(id),
        minWidth: widget.minWidth,
        builder: (context) => _Content(id),
      ),
      tabBuilder: (context, panel, details) => SizedBox(
        width: details.axis == Axis.horizontal ? 80 : 30,
        height: details.axis == Axis.horizontal ? 30 : 80,
        child: Text(
          '${panel.label} ${details.isFeedback ? 'goes' : 'tab'}',
          style: const TextStyle(fontSize: 5),
        ),
      ),
      dividerBuilder: (context, states, axis) =>
          const ColoredBox(color: Color(0xFFDDDDDD)),
      targetBuilder: (context) =>
          const ColoredBox(key: ValueKey('target'), color: Color(0x332266FF)),
    ),
  );
}

Widget _inApp(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  debugShowCheckedModeBanner: false,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Future<_AppState> _open(
  WidgetTester tester, [
  _App app = const _App(),
  Size size = const Size(1000, 600),
]) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_inApp(app));
  await tester.pump();
  _ContentState.built.clear();
  return tester.state<_AppState>(find.byType(_App));
}

Finder _tab(String id) => find.text('$id tab');
final _target = find.byKey(const ValueKey('target'));

Finder _panel(String id) =>
    find.byWidgetPredicate((widget) => widget is _Content && widget.id == id);

// All of the group that shows [id]: its tabs are 30 high.
Rect _group(WidgetTester tester, String id) {
  final Rect(:left, :top, :right, :bottom) = tester.getRect(_panel(id));
  return Rect.fromLTRB(left, top - 30, right, bottom);
}

Future<TestGesture> _take(WidgetTester tester, String id) async {
  final drag = await tester.startGesture(
    tester.getCenter(_tab(id)),
    kind: PointerDeviceKind.mouse,
  );
  addTearDown(drag.removePointer);
  await drag.moveBy(const Offset(0, 8));
  await tester.pump();
  return drag;
}

Future<void> _over(WidgetTester tester, TestGesture drag, Offset at) async {
  await drag.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _drop(WidgetTester tester, TestGesture drag) async {
  await drag.up();
  await tester.pumpAndSettle();
  expect(_target, findsNothing);
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

Future<void> _altEnter(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pump();
}

void _focus(WidgetTester tester, String id) =>
    Focus.of(tester.element(_tab(id))).requestFocus();

bool _hasFocus(WidgetTester tester, String id) =>
    Focus.of(tester.element(_tab(id))).hasPrimaryFocus;

void main() {
  group('a mouse', () {
    testWidgets('puts a panel at each side of another one', (tester) async {
      final app = await _open(tester);
      final notes = _group(tester, 'notes');
      final state = tester.state(_panel('notes'));
      final drag = await _take(tester, 'two');
      expect(find.text('two goes'), findsOneWidget);
      final half = Size(notes.width / 2, notes.height);
      for (final (at, rect) in [
        (const Alignment(0.7, 0), Alignment.centerRight.inscribe(half, notes)),
        (const Alignment(-0.7, 0), Alignment.centerLeft.inscribe(half, notes)),
        (
          const Alignment(0, 0.7),
          Alignment.bottomCenter.inscribe(
            Size(notes.width, notes.height / 2),
            notes,
          ),
        ),
        (
          const Alignment(0, -0.7),
          Alignment.topCenter.inscribe(
            Size(notes.width, notes.height / 2),
            notes,
          ),
        ),
        // In the middle it becomes a tab, and the panel is where it goes.
        (Alignment.center, Rect.fromLTRB(notes.left, 30, notes.right, 600)),
      ]) {
        await _over(tester, drag, at.withinRect(notes));
        expect(tester.getRect(_target), rect, reason: '$at');
      }
      expect(app.changes, 0);
      expect(_ContentState.built, isEmpty, reason: 'nothing is built for it');
      await _over(tester, drag, const Alignment(0.7, 0).withinRect(notes));
      await _drop(tester, drag);
      expect(app.changes, 1);
      expect(app.groups, ['tasks', 'one three', 'notes', 'two']);
      expect(_group(tester, 'two').width, closeTo(notes.width / 2, 1));
      expect(tester.state(_panel('notes')), same(state));
    });

    testWidgets('puts a tab among others, and behind the last', (tester) async {
      final app = await _open(tester);
      // Between two tabs.
      var drag = await _take(tester, 'notes');
      await _over(tester, drag, tester.getCenter(_tab('two')));
      expect(_target, findsNothing);
      await _drop(tester, drag);
      expect(app.groups.first, 'tasks');
      expect(app.groups.last, contains('notes'));
      expect(app.groups.last.split(' '), hasLength(4));
      expect(app.groups.last, isNot(endsWith('notes')));
      // Beside the tabs.
      drag = await _take(tester, 'tasks');
      await _over(tester, drag, const Offset(980, 15));
      await _drop(tester, drag);
      expect(app.groups, hasLength(1));
      expect(app.groups.single, endsWith('tasks'));
      // In the middle of a panel.
      app.go((_) => _layout);
      await tester.pump();
      drag = await _take(tester, 'one');
      await _over(tester, drag, _group(tester, 'notes').center);
      await _drop(tester, drag);
      expect(app.groups, ['tasks', 'two three', 'notes one']);
      expect(app.layout.groupOf('one')!.selected, 'one');
    });

    testWidgets('puts tabs of a row in another order', (tester) async {
      final app = await _open(tester);
      final drag = await _take(tester, 'one');
      await _over(tester, drag, tester.getCenter(_tab('three')));
      // A little under the row it still has its place there.
      await _over(
        tester,
        drag,
        tester.getCenter(_tab('one')) + const Offset(0, 35),
      );
      expect(_target, findsNothing);
      await _drop(tester, drag);
      expect(app.groups, ['tasks', 'two three one', 'notes']);
    });

    testWidgets('makes a side at an edge, which closes', (tester) async {
      final app = await _open(tester);
      var drag = await _take(tester, 'two');
      await _over(tester, drag, const Offset(995, 300));
      expect(tester.getRect(_target), const Rect.fromLTRB(750, 0, 1000, 600));
      await _over(tester, drag, const Offset(500, 595));
      expect(tester.getRect(_target), const Rect.fromLTRB(0, 450, 1000, 600));
      await _drop(tester, drag);
      expect(app.groups, ['tasks', 'one three', 'notes', 'two']);
      expect(_group(tester, 'two').width, 1000);
      await tester.tap(_tab('two'));
      await tester.pump();
      expect(app.layout.isExpanded('two'), isFalse);
      // One that is a side already keeps its size.
      drag = await _take(tester, 'tasks');
      await _over(tester, drag, const Offset(995, 300));
      expect(tester.getRect(_target).width, 200);
      await _drop(tester, drag);
      expect(app.groups.last, 'tasks');
      expect(_group(tester, 'tasks').width, 200);
    });

    testWidgets('splits the group that it comes from', (tester) async {
      final app = await _open(tester);
      final middle = _group(tester, 'one');
      final drag = await _take(tester, 'one');
      await _over(tester, drag, middle.center);
      expect(_target, findsNothing, reason: 'it is a tab there already');
      await _over(
        tester,
        drag,
        const Alignment(0, 0.8).withinRect(middle) - const Offset(0, 24),
      );
      await _drop(tester, drag);
      expect(app.groups, ['tasks', 'two three', 'one', 'notes']);
      // Alone in its group there is nothing to split.
      final alone = await _take(tester, 'one');
      await _over(
        tester,
        alone,
        const Alignment(0.8, 0).withinRect(_group(tester, 'one')),
      );
      expect(_target, findsNothing);
      await _drop(tester, alone);
      expect(app.changes, 1);
    });

    testWidgets('has no place where there is too little room', (tester) async {
      final app = await _open(tester, const _App(minWidth: 150));
      final drag = await _take(tester, 'two');
      // 200 is too narrow for two of 150: a tab, and above and below.
      final tasks = _group(tester, 'tasks');
      await _over(tester, drag, const Alignment(0.8, 0).withinRect(tasks));
      expect(tester.getRect(_target).top, 30);
      await _over(tester, drag, const Alignment(0.1, 0.7).withinRect(tasks));
      expect(tester.getRect(_target).top, 300);
      await _drop(tester, drag);
      expect(app.groups, ['tasks', 'two', 'one three', 'notes']);
    });

    testWidgets('puts it back with Escape, or outside of it all', (
      tester,
    ) async {
      final app = await _open(tester);
      final drag = await _take(tester, 'two');
      await _over(tester, drag, _group(tester, 'notes').center);
      expect(_target, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_target, findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
      expect(app.changes, 0);
    });

    testWidgets('leaves one that is fixed where it is', (tester) async {
      final app = await _open(tester, const _App(fixed: {'tasks'}));
      final drag = await _take(tester, 'tasks');
      await _over(tester, drag, _group(tester, 'notes').center);
      expect(find.text('tasks goes'), findsNothing);
      expect(_target, findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
      expect(app.groups, ['tasks', 'one two three', 'notes']);
      // Others go there.
      final other = await _take(tester, 'two');
      await _over(tester, other, _group(tester, 'tasks').center);
      await _drop(tester, other);
      expect(app.groups, ['tasks two', 'one three', 'notes']);
    });

    testWidgets('takes a tab out of a closed side, and into one', (
      tester,
    ) async {
      final app = await _open(tester);
      await tester.tap(_tab('tasks'));
      await tester.pump();
      expect(tester.getSize(_tab('tasks')).height, 80);
      var drag = await _take(tester, 'two');
      await _over(tester, drag, const Offset(15, 300));
      // Near the edge of the window, and beside tabs: it goes to these.
      expect(tester.getRect(_target), const Rect.fromLTRB(0, 0, 30, 600));
      await _drop(tester, drag);
      expect(app.groups, ['tasks two', 'one three', 'notes']);
      expect(app.layout.isExpanded('tasks'), isTrue);

      await tester.tap(_tab('two'));
      await tester.pump();
      drag = await _take(tester, 'tasks');
      await _over(tester, drag, _group(tester, 'notes').center);
      await _drop(tester, drag);
      expect(app.groups, ['two', 'one three', 'notes tasks']);
      expect(app.layout.isExpanded('two'), isFalse);
    });

    testWidgets('is over web views all the time', (tester) async {
      final heard = <bool>[];
      final before = WebViews.setHear;
      WebViews.setHear = ({required hear}) => heard.add(hear);
      addTearDown(() => WebViews.setHear = before);
      await _open(tester);
      var drag = await _take(tester, 'two');
      expect(heard, [false]);
      await _over(tester, drag, _group(tester, 'notes').center);
      await _drop(tester, drag);
      expect(heard, [false, true]);
      // Also where the view goes away with a tab in hand.
      drag = await _take(tester, 'one');
      await tester.pumpWidget(const SizedBox());
      expect(heard, [false, true, false, true]);
      await drag.up();
    });
  });

  testWidgets('right-to-left text has its sides the other way', (tester) async {
    final app = await _open(tester, const _App(direction: TextDirection.rtl));
    final notes = _group(tester, 'notes');
    expect(notes.left, 0);
    var drag = await _take(tester, 'two');
    await _over(tester, drag, const Alignment(0.7, 0).withinRect(notes));
    expect(
      tester.getRect(_target),
      Alignment.centerRight.inscribe(
        Size(notes.width / 2, notes.height),
        notes,
      ),
    );
    await _drop(tester, drag);
    expect(app.groups, ['tasks', 'one three', 'two', 'notes']);
    drag = await _take(tester, 'three');
    await _over(tester, drag, const Offset(5, 300));
    await _drop(tester, drag);
    expect(app.groups.last, 'three');
    expect(_group(tester, 'three').left, 0);
  });

  testWidgets('a finger holds a tab first', (tester) async {
    final app = await _open(tester);
    final start = tester.getCenter(_tab('two'));
    final quick = await tester.startGesture(start);
    await quick.moveBy(const Offset(0, 200));
    await tester.pump();
    expect(find.text('two goes'), findsNothing);
    await quick.up();
    await tester.pumpAndSettle();
    expect(app.changes, 0);

    final drag = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 550));
    await _over(tester, drag, _group(tester, 'notes').center);
    expect(find.text('two goes'), findsOneWidget);
    // It is held above the finger, so that the place can be seen.
    expect(
      tester.getRect(find.text('two goes')).bottom,
      lessThan(_group(tester, 'notes').center.dy - 20),
    );
    await _drop(tester, drag);
    expect(app.groups, ['tasks', 'one three', 'notes two']);
  });

  group('the keyboard', () {
    testWidgets('goes from place to place, and the focus with it', (
      tester,
    ) async {
      final app = await _open(tester);
      _focus(tester, 'two');
      await tester.pump();
      await _altEnter(tester);
      // Down from its row: above the panel, and under it.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(
        tester.getRect(_target),
        Rect.fromLTWH(201, 0, _group(tester, 'one').width, 300),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(tester.getRect(_target).bottom, 600);
      // At its right, and on into the next panel.
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      final notes = _group(tester, 'notes');
      expect(tester.getRect(_target).left, notes.left);
      expect(tester.getRect(_target).width, closeTo(notes.width / 2, 1));
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(tester.getRect(_target).width, notes.width);
      expect(app.changes, 0);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(app.groups, ['tasks', 'one three', 'notes two']);
      expect(_hasFocus(tester, 'two'), isTrue);
      expect(_target, findsNothing);
    });

    testWidgets('puts it beside others, at the edge, and back', (tester) async {
      final app = await _open(tester);
      _focus(tester, 'notes');
      await tester.pump();
      await _altEnter(tester);
      for (var i = 0; i < 8; i++) {
        await _key(tester, LogicalKeyboardKey.arrowRight);
      }
      await tester.pumpAndSettle();
      expect(tester.getRect(_target).right, 1000);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_target, findsNothing);
      expect(app.changes, 0);
      expect(_hasFocus(tester, 'notes'), isTrue);

      // Into another row of tabs.
      _focus(tester, 'two');
      await tester.pump();
      await _altEnter(tester);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(app.groups, ['tasks', 'one three', 'two notes']);
      expect(_hasFocus(tester, 'two'), isTrue);
    });

    testWidgets('goes into a side that is closed', (tester) async {
      final app = await _open(tester);
      await tester.tap(_tab('tasks'));
      await tester.pump();
      _focus(tester, 'one');
      await tester.pump();
      await _altEnter(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(app.groups, ['tasks one', 'two three', 'notes']);
      expect(app.layout.isExpanded('one'), isTrue);
      expect(_hasFocus(tester, 'one'), isTrue);
    });

    testWidgets('closes and changes the tabs of the panel with the focus', (
      tester,
    ) async {
      final app = await _open(tester);
      Future<void> withControl(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(key);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
      }

      // The row used last is another one.
      await tester.tap(_tab('one'));
      await tester.pump();
      tester.state<_ContentState>(_panel('notes')).focus.requestFocus();
      await tester.pump();
      await withControl(LogicalKeyboardKey.keyW);
      expect(app.groups, ['tasks', 'one two three']);
      tester.state<_ContentState>(_panel('one')).focus.requestFocus();
      await tester.pump();
      await withControl(LogicalKeyboardKey.tab);
      expect(app.layout.groupOf('two')!.selected, 'two');
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });

  testWidgets('a screen reader moves a panel, and hears where to', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await _open(tester);
    await tester.pump();
    SemanticsNode node(String id) =>
        tester.getSemantics(find.bySemanticsLabel(RegExp('^$id\n')));
    List<String?> actions(String id) => [
      for (final action in node(
        id,
      ).getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(action)!.label,
    ];
    void act(String id, String label) => node(id).owner!.performAction(
      node(id).id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
    );

    expect(
      actions('two'),
      unorderedEquals([
        'Pick up', 'Close', 'Move to tasks', 'Move to notes', //
        'Right of one', 'Below one',
      ]),
    );
    act('two', 'Below one');
    await tester.pump();
    await tester.pump();
    expect(app.groups, ['tasks', 'one three', 'two', 'notes']);
    expect(_hasFocus(tester, 'two'), isTrue);
    act('two', 'Move to notes');
    await tester.pump();
    await tester.pump();
    expect(app.groups, ['tasks', 'one three', 'notes two']);

    // Picked up, it goes to the next place and says it.
    act('one', 'Pick up');
    await tester.pump();
    await tester.pump();
    expect(node('one').getSemanticsData().value, 'one');
    final heard = <String>{};
    for (var i = 0; i < 20; i++) {
      node('one').owner!
          .performAction(node('one').id, SemanticsAction.increase);
      await tester.pump();
      await tester.pump();
      heard.add(node('one').getSemanticsData().value);
    }
    expect(
      heard,
      containsAll([
        'Above three', 'Left of three', 'Right of three', 'Below three', //
        'Above two', 'Left of two', 'Right of two', 'Below two',
        'Bottom edge',
      ]),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('what changes in the app meanwhile does no harm', (tester) async {
    final app = await _open(tester);
    var drag = await _take(tester, 'two');
    await _over(tester, drag, _group(tester, 'notes').center);
    expect(_target, findsOneWidget);
    // The panel under it closes.
    app.go((now) => now.remove('notes'));
    await tester.pump();
    await tester.pump();
    await _drop(tester, drag);
    expect(app.layout.panels, {'tasks', 'one', 'two', 'three'});
    // The one in hand closes.
    drag = await _take(tester, 'two');
    await _over(tester, drag, _group(tester, 'tasks').center);
    app.go((now) => now.remove('two'));
    await tester.pump();
    await tester.pump();
    await _drop(tester, drag);
    expect(app.layout.panels, {'tasks', 'one', 'three'});
    // By keys too.
    _focus(tester, 'one');
    await tester.pump();
    await _altEnter(tester);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    app.go((now) => now.remove('one'));
    await tester.pumpAndSettle();
    expect(_target, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow window moves nothing', (tester) async {
    final app = await _open(tester, const _App(), const Size(280, 600));
    final drag = await _take(tester, 'one');
    await _over(tester, drag, const Offset(140, 590));
    expect(find.text('one goes'), findsNothing);
    expect(_target, findsNothing);
    await drag.up();
    await tester.pumpAndSettle();
    expect(app.layout.root, _layout.root);
  });

  testWidgets('a panel stays in its window, and things of the app go through', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dropped = <Object>[];
    RawDockLayout layout(String prefix) => RawDockLayout(
      RawDockSplit(
        children: [
          RawDockGroup(['${prefix}1']),
          RawDockGroup(['${prefix}2']),
        ],
      ),
    );
    final changed = <RawDockLayout>[];
    Widget view(String prefix) => RawDockView(
      layout: layout(prefix),
      onChanged: changed.add,
      panelOf: (id) => RawDockPanel(
        label: id,
        builder: (context) => RawDragTarget<Object>(
          label: id,
          onWillAccept: (drag) => drag.taken is int,
          onAccept: (drag) => dropped.add((id, drag.taken)),
          builder: (context, drag) => Align(
            alignment: Alignment.topLeft,
            child: id != 'a1'
                ? null
                : RawDraggable<int>(
                    data: 7,
                    label: 'seven',
                    builder: (context, states) => const SizedBox(
                      width: 60,
                      height: 30,
                      child: Text('7', style: TextStyle(fontSize: 5)),
                    ),
                  ),
          ),
        ),
      ),
      tabBuilder: (context, panel, details) => SizedBox(
        width: 80,
        height: 30,
        child: Text('${panel.label} tab', style: const TextStyle(fontSize: 5)),
      ),
      dividerBuilder: (context, states, axis) => const SizedBox(),
      targetBuilder: (context) => const SizedBox(key: ValueKey('target')),
    );
    await tester.pumpWidget(
      _inApp(
        RawDragArea(
          child: Column(
            children: [
              Expanded(child: view('a')),
              Expanded(child: view('b')),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    for (final to in ['b1', 'b2']) {
      final drag = await _take(tester, 'a1');
      await _over(tester, drag, tester.getCenter(_tab(to)));
      await _over(tester, drag, const Offset(250, 450));
      expect(_target, findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
    }
    expect(changed, isEmpty);
    final seven = await tester.startGesture(
      tester.getCenter(find.text('7')),
      kind: PointerDeviceKind.mouse,
    );
    await seven.moveBy(const Offset(0, 20));
    await tester.pump();
    await seven.moveTo(const Offset(750, 450));
    await tester.pump();
    await tester.pump();
    await seven.up();
    await tester.pumpAndSettle();
    expect(dropped, [('b2', 7)]);
  });
}
