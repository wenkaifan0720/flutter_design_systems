// The view of docked panels: what a panel keeps, tabs, dividers, closed sides, a
// narrow window, keys and a screen reader.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/panes.dart';
import 'package:ui_core/ui_core.dart';

const _layout = RawDockLayout(
  RawDockSplit(
    axis: Axis.vertical,
    children: [
      RawDockSplit(
        children: [
          RawDockGroup(['tasks'], extent: 200),
          RawDockGroup(['one', 'two', 'three'], id: 'middle'),
          RawDockGroup(['comments'], extent: 240),
        ],
      ),
      RawDockGroup(['time'], extent: 150, expanded: false),
    ],
  ),
);

// A panel with a field and a list, which counts how often it is built.
class _Content extends StatefulWidget {
  const _Content(this.id);

  final String id;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  static final Map<String, int> built = {};

  late final TextEditingController words = TextEditingController(
    text: 'about ${widget.id}',
  );
  late final FocusNode focus = FocusNode(debugLabel: 'field ${widget.id}');
  final scroll = ScrollController();

  @override
  void dispose() {
    words.dispose();
    focus.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    built.update(widget.id, (n) => n + 1, ifAbsent: () => 1);
    final runs = TickerMode.valuesOf(context).enabled;
    return Column(
      children: [
        Text('${widget.id} panel ${runs ? 'on' : 'off'}'),
        SizedBox(
          height: 20,
          child: EditableText(
            controller: words,
            focusNode: focus,
            style: const TextStyle(fontSize: 12),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF000000),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: scroll,
            itemExtent: 40,
            itemCount: 60,
            itemBuilder: (context, i) => Text('${widget.id} $i'),
          ),
        ),
      ],
    );
  }
}

class _App extends StatefulWidget {
  const _App({
    this.layout = _layout,
    this.direction = TextDirection.ltr,
    this.gone = const {},
    this.takes = true,
    this.textScale = 1,
    this.onAdd,
  });

  final RawDockLayout layout;
  final TextDirection direction;
  final Set<String> gone;
  final bool takes;
  final double textScale;
  final ValueChanged<RawDockGroup>? onAdd;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  late RawDockLayout layout = widget.layout;
  final changes = <RawDockLayout>[];

  void go(RawDockLayout Function(RawDockLayout layout) to) =>
      setState(() => layout = to(layout));

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.direction,
    child: MediaQuery(
      data: MediaQueryData.fromView(View.of(context))
          .copyWith(textScaler: TextScaler.linear(widget.textScale)),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 14, height: 1),
        child: RawDockView(
          layout: layout,
          onChanged: (next) {
            changes.add(next);
            if (widget.takes) setState(() => layout = next);
          },
          panelOf: (id) => widget.gone.contains(id)
              ? null
              : RawDockPanel(
                  label: id,
                  closable: id != 'tasks',
                  builder: (context) => _Content(id),
                ),
          tabBuilder: (context, panel, details) => RotatedBox(
            quarterTurns: details.axis == Axis.vertical ? 1 : 0,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${panel.label} tab'
                      '${details.states.contains(WidgetState.selected) ? '*' : ''}',
                      maxLines: 1,
                    ),
                  ),
                  if (details.canClose)
                    details.buildClose(
                      (context, states, _) => Text('x ${panel.label}'),
                    ),
                ],
              ),
            ),
          ),
          dividerBuilder: (context, states, axis) => ColoredBox(
            color: states.contains(WidgetState.pressed)
                ? const Color(0xFF0000FF)
                : const Color(0xFFDDDDDD),
          ),
          targetBuilder: (context) => const ColoredBox(
            key: ValueKey('target'),
            color: Color(0x332266FF),
          ),
          maxTabWidth: 1000,
          trailingBuilder: (context, group) => switch (widget.onAdd) {
            final onAdd? when group.id != null => GestureDetector(
              onTap: () => onAdd(group),
              child: const Text('+'),
            ),
            _ => null,
          },
          emptyBuilder: (context, group) => Text('nothing in ${group.id}'),
        ),
      ),
    ),
  );
}

Future<_AppState> _open(
  WidgetTester tester,
  _App app, {
  Size size = const Size(1000, 600),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _ContentState.built.clear();
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: app,
    ),
  );
  await tester.pump();
  return tester.state<_AppState>(find.byType(_App));
}

Future<void> _resize(
  WidgetTester tester,
  double width, [
  double? height,
]) async {
  tester.view.physicalSize = Size(
    width,
    height ?? tester.view.physicalSize.height,
  );
  await tester.pump();
  await tester.pump();
}

Finder _panel(String id) =>
    find.byWidgetPredicate((widget) => widget is _Content && widget.id == id);

Finder _hidden(String id) => find.byWidgetPredicate(
  (widget) => widget is _Content && widget.id == id,
  skipOffstage: false,
);

Finder _tab(String id) => find.textContaining('$id tab');

double _width(WidgetTester tester, String id) =>
    tester.getSize(_panel(id)).width;

Offset _dividerAfter(WidgetTester tester, String id) =>
    tester.getRect(_panel(id)).centerRight + const Offset(0.5, 0);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

String? _focus() => FocusManager.instance.primaryFocus?.debugLabel;

Future<void> _tabTo(WidgetTester tester, String label) async {
  for (var i = 0; i < 20 && _focus() != label; i++) {
    await _key(tester, LogicalKeyboardKey.tab);
  }
  expect(_focus(), label);
}

void main() {
  testWidgets('a panel keeps what it has, wherever it goes', (tester) async {
    final app = await _open(tester, const _App());
    final state = tester.state<_ContentState>(_panel('one'));
    state.focus.requestFocus();
    state.words.value = const TextEditingValue(
      text: 'half a comment',
      selection: TextSelection.collapsed(offset: 6),
    );
    state.scroll.jumpTo(300);
    await tester.pump();
    final places = <Rect>{tester.getRect(_panel('one'))};
    for (final move in <RawDockLayout Function(RawDockLayout)>[
      (now) => now.put('one', near: 'comments'),
      (now) => now.put('one', near: 'tasks', side: RawDockSide.bottom),
      (now) => now.put('one', side: RawDockSide.top),
      (now) => now.put('one', near: 'time'),
      (now) => now.put('one', side: RawDockSide.start, extent: 300),
    ]) {
      app.go(move);
      await tester.pump();
      places.add(tester.getRect(_panel('one')));
      expect(tester.state(_panel('one')), same(state));
      expect(state.focus.hasPrimaryFocus, isTrue);
      expect(state.words.selection.baseOffset, 6);
      expect(state.words.text, 'half a comment');
      expect(state.scroll.offset, 300);
    }
    expect(places.length, 6);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tab says whether it can be dragged now', (tester) async {
    final can = <String, bool>{};
    Widget view({bool takes = true}) => RawDockView(
      layout: _layout,
      onChanged: takes ? (_) {} : null,
      panelOf: (id) => RawDockPanel(
        label: id,
        movable: id != 'tasks',
        builder: (context) => const SizedBox.expand(),
      ),
      tabBuilder: (context, panel, details) {
        can[panel.label] = details.canMove;
        return SizedBox(
          width: details.axis == Axis.horizontal ? 60 : 20,
          height: details.axis == Axis.horizontal ? 20 : 60,
        );
      },
      dividerBuilder: (context, states, axis) => const SizedBox.expand(),
      targetBuilder: (context) => const SizedBox.expand(),
    );
    Future<void> open(Widget home, double width) async {
      tester.view
        ..physicalSize = Size(width, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      can.clear();
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: home,
        ),
      );
      await tester.pump();
    }

    await open(view(), 1000);
    expect(can['tasks'], isFalse, reason: 'it stays where it is');
    expect(can['one'], isTrue);
    expect(can['time'], isTrue, reason: 'also while its side is closed');
    await open(view(), 300);
    expect(can['one'], isFalse, reason: 'a narrow window moves nothing');
    await open(view(takes: false), 1000);
    expect(can['one'], isFalse);
  });

  testWidgets('a panel behind another tab is there, and does nothing', (
    tester,
  ) async {
    final app = await _open(tester, const _App());
    // Never shown, never built.
    expect(_hidden('two'), findsNothing);
    await tester.tap(_tab('two'));
    await tester.pump();
    expect(app.layout.groupOf('two')!.selected, 'two');
    expect(find.text('two panel on'), findsOneWidget);
    expect(_panel('one'), findsNothing);
    expect(_hidden('one'), findsOneWidget);
    expect(
      find.text('one panel off', skipOffstage: false),
      findsOneWidget,
      reason: 'it can let go of something large',
    );
    // The app builds anew: what can't be seen doesn't.
    final before = {..._ContentState.built};
    app.go((now) => now.put('four', near: 'comments'));
    await tester.pump();
    expect(_ContentState.built['one'], before['one']);
    expect(find.text('two panel on'), findsOneWidget);
    await tester.tap(_tab('one'));
    await tester.pump();
    expect(find.text('one panel on'), findsOneWidget);
  });

  group('a divider', () {
    testWidgets('moves without a build, and tells once', (tester) async {
      final app = await _open(tester, const _App());
      final lines = find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == const Color(0xFFDDDDDD),
      );
      expect(
        [for (final line in lines.evaluate()) line.size],
        const [Size(1000, 1), Size(1, 569), Size(1, 569)],
      );
      final before = {..._ContentState.built};
      final middle = _width(tester, 'one');
      final drag = await tester.startGesture(
        _dividerAfter(tester, 'tasks'),
        kind: PointerDeviceKind.mouse,
      );
      // A mouse sends several moves in a frame.
      for (var i = 0; i < 6; i++) {
        await drag.moveBy(const Offset(10, 0));
        if (i.isOdd) await tester.pump();
      }
      expect(_width(tester, 'tasks'), moreOrLessEquals(260, epsilon: 1));
      expect(_width(tester, 'comments'), 240);
      expect(_width(tester, 'one'), moreOrLessEquals(middle - 60, epsilon: 1));
      expect(app.changes, isEmpty);
      expect(_ContentState.built, before);
      await drag.up();
      await tester.pump();
      expect(app.changes, hasLength(1));
      expect(
        app.layout.groupOf('tasks')!.extent,
        moreOrLessEquals(260, epsilon: 1),
      );
      expect(app.layout.groupOf('one')!.extent, isNull);
      // Past the least size it waits.
      await tester.dragFrom(
        _dividerAfter(tester, 'tasks'),
        const Offset(-400, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(_width(tester, 'tasks'), 160);
      await tester.pump();
      // And so it stands below the pointer as that comes back.
      final back = await tester.startGesture(
        _dividerAfter(tester, 'tasks'),
        kind: PointerDeviceKind.mouse,
      );
      for (final by in const [60.0, -300.0, 100.0, 180.0]) {
        await back.moveBy(Offset(by, 0));
      }
      await tester.pump();
      expect(_width(tester, 'tasks'), moreOrLessEquals(200, epsilon: 1));
      await back.up();
      await tester.pump();
    });

    testWidgets('goes back with Escape, and tells nothing', (tester) async {
      final app = await _open(tester, const _App());
      final drag = await tester.startGesture(
        _dividerAfter(tester, 'one'),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(-50, 0));
      await tester.pump();
      expect(_width(tester, 'comments'), greaterThan(280));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();
      expect(_width(tester, 'comments'), moreOrLessEquals(240));
      await drag.up();
      await tester.pump();
      expect(app.changes, isEmpty);
    });

    testWidgets('goes back if the app does not take it', (tester) async {
      final app = await _open(tester, const _App(takes: false));
      await tester.dragFrom(
        _dividerAfter(tester, 'tasks'),
        const Offset(60, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump();
      expect(app.changes, hasLength(1));
      expect(_width(tester, 'tasks'), 200);
    });

    testWidgets('moves and closes by keys', (tester) async {
      final app = await _open(tester, const _App());
      // To the divider behind the tasks: their tab, their field, the divider.
      await tester.tap(_tab('tasks'));
      await tester.pump();
      expect(app.layout.groupOf('tasks')!.expanded, isFalse);
      await tester.tap(_tab('tasks'));
      await tester.pump();
      tester.state<_ContentState>(_panel('tasks')).focus.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      final wider = _width(tester, 'tasks');
      expect(wider, greaterThan(200));
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_panel('tasks'), findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_width(tester, 'tasks'), moreOrLessEquals(wider));
    });

    testWidgets('a double click shares the room evenly', (tester) async {
      await _open(
        tester,
        const _App(
          layout: RawDockLayout(
            RawDockSplit(
              children: [
                RawDockGroup(['one'], flex: 3),
                RawDockGroup(['two']),
              ],
            ),
          ),
        ),
      );
      expect(_width(tester, 'one'), moreOrLessEquals(749.25));
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(
          _dividerAfter(tester, 'one'),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pump();
      expect(_width(tester, 'one'), moreOrLessEquals(499.5));
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('closing', () {
    testWidgets('a side closes to its tabs and opens as large as before', (
      tester,
    ) async {
      final app = await _open(tester, const _App());
      final state = tester.state<_ContentState>(_panel('comments'));
      await tester.tap(_tab('comments'));
      await tester.pump();
      expect(app.layout.groupOf('comments')!.expanded, isFalse);
      expect(_panel('comments'), findsNothing);
      // Its strip is at the side, and the middle has the room.
      expect(tester.getTopRight(_tab('comments')).dx, 992);
      expect(_width(tester, 'one'), 1000 - 200 - 30 - 2);
      await tester.tap(_tab('comments'));
      await tester.pump();
      expect(_width(tester, 'comments'), 240);
      expect(tester.state(_panel('comments')), same(state));
      // Those in the middle share the room, and stay.
      await tester.tap(_tab('one'));
      await tester.pump();
      expect(_panel('one'), findsOneWidget);
      // The one below is closed to a row.
      await tester.tap(_tab('time'));
      await tester.pump();
      expect(tester.getSize(_panel('time')).width, 1000);
      expect(tester.getSize(_panel('time')).height, 150 - 30);
    });

    testWidgets('a button, a key and a screen reader close a panel', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await _open(tester, const _App());
      await tester.tap(find.text('x two'));
      await tester.pump();
      expect(app.layout.panels, isNot(contains('two')));
      await _tabTo(tester, 'RawTabStrip one');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(app.layout.groupOf('one')!.selected, 'three');
      // On a Mac the key is Backspace.
      await _key(tester, LogicalKeyboardKey.backspace);
      expect(app.layout.panels, isNot(contains('three')));
      // The focus goes on to the one that is shown now.
      expect(_focus(), 'RawTabStrip one');
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^comments\n')),
      );
      final close = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Close'),
      );
      expect(node.getSemanticsData().customSemanticsActionIds, contains(close));
      node.owner!.performAction(node.id, SemanticsAction.customAction, close);
      await tester.pump();
      expect(app.layout.panels, isNot(contains('comments')));
      // This one can't be closed.
      await _tabTo(tester, 'RawTabStrip tasks');
      await _key(tester, LogicalKeyboardKey.delete);
      expect(app.layout.panels, contains('tasks'));
      semantics.dispose();
    });

    testWidgets('an app can ask before one closes', (tester) async {
      final app = await _open(tester, const _App(takes: false));
      await tester.tap(find.text('x one'));
      await tester.pump();
      expect(_panel('one'), findsOneWidget);
      expect(app.layout.panels.difference(app.changes.single.panels), {'one'});
      app.go((_) => app.changes.single);
      await tester.pump();
      expect(_panel('one'), findsNothing);
      expect(_panel('two'), findsOneWidget);
    });

    testWidgets('a button stands after the last tab', (tester) async {
      final added = <RawDockGroup>[];
      final app = await _open(tester, _App(onAdd: added.add));
      // For the group with an id alone.
      final add = find.text('+');
      expect(add, findsOneWidget);
      double gap(String id) =>
          tester.getRect(add).left - tester.getRect(find.text('x $id')).right;
      // In sight at the end, as the tabs are wider than the group.
      expect(tester.getRect(add).right, 759);
      await tester.tap(add);
      expect(added.single.panels, ['one', 'two', 'three']);
      app.go((now) => now.remove('three'));
      await tester.pumpAndSettle();
      expect(gap('two'), 8);
      await _resize(tester, 300);
      await tester.pumpAndSettle();
      await tester.tap(add);
      expect(added.last.id, 'middle');
    });

    testWidgets('a group with an id stays', (tester) async {
      final app = await _open(tester, const _App());
      app.go((now) => now.remove('one').remove('two').remove('three'));
      await tester.pump();
      expect(find.text('nothing in middle'), findsOneWidget);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('nothing in middle'),
                    matching: find.byType(Focus),
                  )
                  .first,
            )
            .width,
        558,
      );
      app.go((now) => now.put('one'));
      await tester.pump();
      expect(_width(tester, 'one'), 558);
    });
  });

  group('a narrow window', () {
    testWidgets('has all panels in one group, and loses nothing', (
      tester,
    ) async {
      final app = await _open(tester, const _App());
      final state = tester.state<_ContentState>(_panel('comments'));
      state.focus.requestFocus();
      state.words.selection = const TextSelection.collapsed(offset: 3);
      state.scroll.jumpTo(120);
      await tester.pump();
      final wide = {
        for (final id in ['tasks', 'one', 'comments'])
          id: tester.getRect(_panel(id)),
      };
      // As wide as the least sizes with two dividers, they are all there.
      await _resize(tester, 482);
      expect(_width(tester, 'tasks'), 160);
      expect(_width(tester, 'one'), 160);
      await _resize(tester, 481);
      expect(_width(tester, 'comments'), 481);
      expect(_panel('one'), findsNothing);
      expect(state.focus.hasPrimaryFocus, isTrue);
      expect(state.words.selection.baseOffset, 3);
      expect(state.scroll.offset, 120);
      // All tabs in reading order, in one row.
      expect(
        [
          for (final tab in tester.widgetList<Text>(
            find.textContaining(' tab'),
          ))
            tab.data,
        ],
        [
          'tasks tab', 'one tab', 'two tab', 'three tab', 'comments tab*', //
          'time tab',
        ],
      );
      // Not to and fro at the limit.
      for (final width in [482.0, 490.0, 505.0]) {
        await _resize(tester, width);
        expect(_width(tester, 'comments'), width);
      }
      await _resize(tester, 1000);
      expect({
        for (final id in wide.keys) id: tester.getRect(_panel(id)),
      }, wide);
      expect(app.changes, isEmpty);
      expect(tester.state(_panel('comments')), same(state));
      expect(state.focus.hasPrimaryFocus, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selects, closes, and keeps the arrangement', (tester) async {
      final app = await _open(tester, const _App(), size: const Size(390, 700));
      expect(_panel('tasks'), findsOneWidget);
      await tester.ensureVisible(_tab('two'));
      await tester.tap(_tab('two'));
      await tester.pump();
      expect(_width(tester, 'two'), 390);
      // A side that is closed in a wide window stays so.
      app.go((now) => now.select('comments'));
      await tester.pump();
      expect(_panel('comments'), findsOneWidget);
      await tester.ensureVisible(_tab('time'));
      await tester.tap(_tab('time'));
      await tester.pump();
      expect(_panel('time'), findsOneWidget);
      expect(app.layout.groupOf('time')!.expanded, isFalse);
      // The selected tab closes nothing here.
      await tester.tap(_tab('time'));
      await tester.pump();
      expect(_panel('time'), findsOneWidget);
      await _resize(tester, 1000);
      expect(_panel('time'), findsNothing);
      expect(_panel('two'), findsOneWidget);
      expect(_width(tester, 'tasks'), 200);
      expect(tester.takeException(), isNull);
    });
  });

  group('a side with two groups', () {
    for (final direction in TextDirection.values) {
      testWidgets('closes as a whole and opens as it was ($direction)', (
        tester,
      ) async {
        final app = await _open(
          tester,
          _App(
            direction: direction,
            layout: const RawDockLayout(
              RawDockSplit(
                children: [
                  RawDockSplit(
                    axis: Axis.vertical,
                    extent: 220,
                    children: [
                      RawDockGroup(['tasks'], flex: 2),
                      RawDockGroup(['outline', 'tags']),
                    ],
                  ),
                  RawDockGroup(['one'], id: 'middle'),
                ],
              ),
            ),
          ),
        );
        final state = tester.state<_ContentState>(_panel('tasks'));
        state.scroll.jumpTo(200);
        final tasks = tester.getRect(_panel('tasks'));
        final outline = tester.getRect(_panel('outline'));

        await tester.tap(_tab('tasks'));
        await tester.pump();
        expect(_panel('tasks'), findsNothing);
        expect(_panel('outline'), findsNothing);
        // What is left are all tabs at that side, one below the other.
        final tabs = [
          for (final id in ['tasks', 'outline', 'tags'])
            tester.getRect(_tab(id)),
        ];
        expect({for (final tab in tabs) tab.left.round()}, hasLength(1));
        expect(tabs[0].bottom, lessThan(tabs[1].top));
        expect(tabs[1].bottom, lessThan(tabs[2].top));
        expect(_width(tester, 'one'), greaterThan(950));

        await tester.tap(_tab('tags'));
        await tester.pump();
        expect(tester.getRect(_panel('tasks')), tasks);
        expect(tester.getRect(_panel('tags')), outline);
        expect(tester.state(_panel('tasks')), same(state));
        expect(state.scroll.offset, 200);

        // Enter on its divider does the same.
        await tester.ensureVisible(_tab('outline'));
        await tester.tap(_tab('outline'));
        await tester.pump();
        expect(_panel('outline'), findsOneWidget);
        final open = app.layout;
        tester.state<_ContentState>(_panel('outline')).focus.requestFocus();
        await tester.pump();
        await _key(tester, LogicalKeyboardKey.tab);
        for (final isOpen in [false, true]) {
          await _key(tester, LogicalKeyboardKey.enter);
          expect(_panel('tasks'), isOpen ? findsOneWidget : findsNothing);
          expect(_panel('outline'), isOpen ? findsOneWidget : findsNothing);
        }
        expect(app.layout.root, open.root);
      });
    }

    testWidgets('closes to a row at the bottom', (tester) async {
      await _open(
        tester,
        const _App(
          layout: RawDockLayout(
            RawDockSplit(
              axis: Axis.vertical,
              children: [
                RawDockGroup(['one'], id: 'middle'),
                RawDockSplit(
                  extent: 200,
                  children: [
                    RawDockGroup(['time']),
                    RawDockGroup(['log', 'tags']),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      final height = tester.getSize(_panel('one')).height;
      await tester.tap(_tab('log'));
      await tester.pump();
      expect(_panel('time'), findsNothing);
      final tabs = [
        for (final id in ['time', 'log', 'tags']) tester.getRect(_tab(id)),
      ];
      expect({for (final tab in tabs) tab.top.round()}, hasLength(1));
      expect(tabs[0].right, lessThan(tabs[1].left));
      expect(tester.getSize(_panel('one')).height, greaterThan(height + 150));
      await tester.tap(_tab('time'));
      await tester.pump();
      expect(tester.getSize(_panel('one')).height, height);
      expect(_panel('log'), findsOneWidget);
    });
  });

  testWidgets('with little height the one with the focus keeps its own', (
    tester,
  ) async {
    await _open(
      tester,
      const _App(
        layout: RawDockLayout(
          RawDockSplit(
            axis: Axis.vertical,
            children: [
              RawDockGroup(['one']),
              RawDockGroup(['two']),
              RawDockGroup(['three']),
            ],
          ),
        ),
      ),
    );
    final state = tester.state<_ContentState>(_panel('two'));
    state.focus.requestFocus();
    await tester.pump();
    await _resize(tester, 1000, 200);
    final bar = tester.getRect(_panel('two')).top;
    expect(tester.getSize(_panel('two')).height, 96);
    expect(bar, lessThan(100));
    // The others are their tabs, and a little of the panel.
    expect(_tab('three'), findsOneWidget);
    expect(tester.getRect(_tab('three')).bottom, lessThanOrEqualTo(200));
    expect(state.focus.hasPrimaryFocus, isTrue);
    expect(tester.takeException(), isNull);
    await _resize(tester, 1000, 600);
    expect(tester.getSize(_panel('two')).height, greaterThan(150));
  });

  testWidgets('a panel that is gone takes no room and keeps its place', (
    tester,
  ) async {
    final app = await _open(tester, const _App(gone: {'comments', 'one'}));
    expect(_tab('comments'), findsNothing);
    expect(_panel('two'), findsOneWidget);
    expect(tester.getRect(_panel('two')).right, 1000);
    expect(app.layout.panels, contains('comments'));
    // The divider beside what is gone isn't there; the others are right.
    await tester.dragFrom(
      _dividerAfter(tester, 'tasks'),
      const Offset(40, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(
      app.layout.groupOf('tasks')!.extent,
      moreOrLessEquals(240, epsilon: 1),
    );
    expect(app.layout.groupOf('comments')!.extent, 240);
  });

  group('keys', () {
    testWidgets('Tab goes from a group to its panel, and on', (tester) async {
      await _open(tester, const _App());
      final stops = <String?>[];
      for (var i = 0; i < 10; i++) {
        await _key(tester, LogicalKeyboardKey.tab);
        stops.add(_focus());
      }
      expect(stops.whereType<String>().where((s) => s != 'RawValueHandle'), [
        'RawTabStrip tasks', 'field tasks', //
        'RawTabStrip one', 'field one',
        'RawTabStrip comments', 'field comments',
        'RawTabStrip time',
      ], reason: '$stops');
    });

    testWidgets('F6 has one order with the areas round the view', (
      tester,
    ) async {
      final menu = FocusNode(debugLabel: 'menu');
      addTearDown(menu.dispose);
      tester.view
        ..physicalSize = const Size(1000, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: PaneCycle(
            child: Column(
              children: [
                Pane(
                  child: Focus(
                    focusNode: menu,
                    child: const SizedBox(height: 40, width: 1000),
                  ),
                ),
                const Expanded(child: Pane(child: _App())),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      tester.state<_ContentState>(_panel('one')).focus.requestFocus();
      await tester.pump();
      final stops = <String?>[];
      for (var i = 0; i < 5; i++) {
        await _key(tester, LogicalKeyboardKey.f6);
        stops.add(_focus());
      }
      expect(stops, [
        'RawTabStrip comments', 'RawTabStrip time', 'menu', //
        'RawTabStrip tasks', 'field one',
      ]);
    });
  });

  testWidgets('a screen reader hears tabs, their panel, and no others', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, const _App());
    final heard = <String>[];
    void walk(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.role == SemanticsRole.tab) {
        heard.add('tab ${data.label.split('\n').first}');
      }
      if (data.role == SemanticsRole.tabPanel) heard.add('panel');
      if (data.label == 'Resize') heard.add('divider');
      node
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
          .forEach(walk);
    }

    walk(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(heard, [
      'tab tasks', 'panel', 'divider', //
      'tab one', 'tab two', 'tab three', 'panel', 'divider',
      'tab comments', 'panel', 'divider',
      'tab time',
    ]);
    semantics.dispose();
  });

  testWidgets('starts at the right in right-to-left text', (tester) async {
    final app = await _open(tester, const _App(direction: TextDirection.rtl));
    expect(tester.getRect(_panel('tasks')).right, 1000);
    expect(tester.getRect(_panel('comments')).left, 0);
    final edge = tester.getRect(_panel('tasks')).centerLeft;
    await tester.dragFrom(
      edge - const Offset(0.5, 0),
      const Offset(-50, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(
      app.layout.groupOf('tasks')!.extent,
      moreOrLessEquals(250, epsilon: 1),
    );
    await tester.tap(_tab('tasks'));
    await tester.pump();
    expect(tester.getTopRight(_tab('tasks')).dx, greaterThan(980));
  });

  testWidgets('tabs grow with the text', (tester) async {
    await _open(tester, const _App());
    final small = tester.getRect(_panel('one'));
    await tester.pumpWidget(const SizedBox());
    await _open(tester, const _App(textScale: 2));
    final large = tester.getRect(_panel('one'));
    expect(large.top, small.top + 14);
    expect(large.bottom, small.bottom - 14);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without onChanged nothing of it changes', (tester) async {
    tester.view
      ..physicalSize = const Size(1000, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: RawDockView(
            layout: _layout,
            onChanged: null,
            panelOf: (id) => RawDockPanel(
              label: id,
              closable: true,
              builder: (context) => Text('$id panel'),
            ),
            tabBuilder: (context, panel, details) =>
                Text(details.canClose ? 'can close' : '${panel.label} tab'),
            dividerBuilder: (context, states, axis) =>
                const ColoredBox(color: Color(0xFFDDDDDD)),
            targetBuilder: (context) => const SizedBox(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('can close'), findsNothing);
    await tester.tap(find.text('two tab'));
    await tester.dragFrom(const Offset(200.5, 300), const Offset(60, 0));
    await tester.pump();
    expect(find.text('one panel'), findsOneWidget);
    expect(tester.getTopLeft(find.text('one panel')).dx, 201);
  });
}
