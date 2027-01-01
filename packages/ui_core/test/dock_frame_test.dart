// Where panels are laid out, and what one keeps as it moves.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/dock_frame.dart';
import 'package:ui_core/ui_core.dart';

DockWish _wish({
  double? extent,
  double flex = 1,
  double least = 0,
  double floor = 0,
  bool isHeld = false,
}) => (
  extent: extent,
  flex: flex,
  least: least,
  floor: floor,
  isClosed: false,
  isHeld: isHeld,
);

const DockWish _closed = (
  extent: 200,
  flex: 1,
  least: 40,
  floor: 40,
  isClosed: true,
  isHeld: false,
);

// Counts how often it is made, built and laid out.
class _Panel extends StatefulWidget {
  const _Panel(this.id);

  final String id;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> with SingleTickerProviderStateMixin {
  static final made = <String>[], built = <String>[], laidOut = <String>[];
  static void forget() {
    for (final list in [made, built, laidOut]) {
      list.clear();
    }
  }

  late final AnimationController turning = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );
  final words = TextEditingController(text: 'half a comment');
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    turning.forward();
    made.add(widget.id);
  }

  @override
  void dispose() {
    turning.dispose();
    words.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    built.add(widget.id);
    return _Laid(
      onLayout: () => laidOut.add(widget.id),
      child: Column(
        children: [
          Text('${widget.id} shown'),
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
              itemExtent: 50,
              itemCount: 100,
              itemBuilder: (context, i) => Text('${widget.id} $i'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Laid extends SingleChildRenderObjectWidget {
  const _Laid({required this.onLayout, required super.child});

  final VoidCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLaid(onLayout);
}

class _RenderLaid extends RenderProxyBox {
  _RenderLaid(this.onLayout);

  final VoidCallback onLayout;

  @override
  void performLayout() {
    onLayout();
    super.performLayout();
  }
}

const _layout = RawDockLayout(
  RawDockSplit(
    children: [
      RawDockGroup(['files'], extent: 200),
      RawDockGroup(['one', 'two'], id: 'middle'),
      RawDockGroup(['notes'], extent: 200),
    ],
  ),
);

Future<ValueNotifier<RawDockLayout>> _open(
  WidgetTester tester, {
  RawDockLayout layout = _layout,
  TextDirection direction = TextDirection.ltr,
  ValueChanged<DockPlan>? onPlan,
  ValueChanged<RawDockSide>? pressed,
}) async {
  tester.view
    ..physicalSize = const Size(900, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _PanelState.forget();
  final now = ValueNotifier(layout);
  addTearDown(now.dispose);
  final held = ValueNotifier<String?>(null);
  addTearDown(held.dispose);
  final panels = layout.panels;
  final focus = FocusManager.instance.rootScope;
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(900, 600)),
        child: FocusScope(
          parentNode: focus,
          child: DockFrame(
            layout: now,
            held: held,
            least: {for (final panel in panels) panel: const Size(100, 80)},
            gap: 4,
            hitExtent: 12,
            textDirection: direction,
            onPlan: onPlan ?? (_) {},
            children: [
              for (final panel in panels)
                DockChild(
                  key: ValueKey(panel),
                  slot: (panel: panel),
                  child: _Panel(panel),
                ),
              if (pressed != null)
                for (final side in RawDockSide.values)
                  DockChild(
                    key: ValueKey(side),
                    slot: (edge: side),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => pressed(side),
                    ),
                  ),
              for (var i = 0; i < 6; i++)
                DockChild(
                  key: ValueKey(i),
                  slot: (bar: i),
                  child: const SizedBox(width: 30, height: 30),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return now;
}

void main() {
  group('sizes', () {
    test('an extent is kept, and the others share the rest', () {
      expect(
        dockSizes(1000, [_wish(extent: 200), _wish(), _wish(flex: 3), _closed]),
        [200, 190, 570, 40],
      );
    });

    test('an extent gives way before the others get too small', () {
      expect(
        dockSizes(500, [
          _wish(extent: 300, least: 100),
          _wish(least: 200),
          _wish(extent: 200, least: 100),
        ]),
        [
          moreOrLessEquals(100 + 100 * 2 / 3),
          moreOrLessEquals(200),
          moreOrLessEquals(100 + 100 / 3),
        ],
      );
    });

    test('a share is never below the least size', () {
      expect(dockSizes(400, [_wish(least: 150), _wish(), _wish(flex: 2)]), [
        150,
        moreOrLessEquals(250 / 3),
        moreOrLessEquals(500 / 3),
      ]);
    });

    test('with extents alone all of them grow', () {
      expect(dockSizes(900, [_wish(extent: 200), _wish(extent: 100)]), [
        600,
        300,
      ]);
    });

    test('where the least sizes do not fit, all shrink alike', () {
      expect(dockSizes(150, [_wish(least: 200), _wish(least: 100)]), [100, 50]);
      expect(dockSizes(0, [_wish(), _wish(extent: 9)]), [0, 0]);
      expect(dockSizes(30, [_closed]), [40]);
    });

    test(
      'then the one that is held shrinks last, the others to their tabs',
      () {
        final wishes = [
          _wish(least: 130, floor: 30),
          _wish(least: 130, floor: 30, isHeld: true),
          _wish(least: 130, floor: 30),
        ];
        expect(dockSizes(390, wishes), [130, 130, 130]);
        expect(dockSizes(250, wishes), [60, 130, 60]);
        expect(dockSizes(150, wishes), [30, 90, 30]);
        expect(dockSizes(60, wishes), [20, 20, 20]);
      },
    );
  });

  test('the least room for it all is with its gaps and its tabs', () {
    const root = RawDockSplit(
      children: [
        RawDockGroup(['files'], extent: 200),
        RawDockSplit(
          axis: Axis.vertical,
          children: [
            RawDockGroup(['one', 'two']),
            RawDockGroup(['notes']),
          ],
        ),
      ],
    );
    const least = {
      'files': Size(100, 300),
      'one': Size(120, 80),
      'two': Size(150, 60),
      'notes': Size(90, 70),
    };
    double along(RawDockNode node, Axis way) =>
        node.leastAlong(way, least, gap: 4, bar: 30);
    expect(along(root, Axis.horizontal), 100 + 4 + 150);
    expect(along(root, Axis.vertical), 300 + 30);
    expect(along(root.children.last, Axis.vertical), 80 + 30 + 4 + 70 + 30);
    final closed = const RawDockLayout(root).collapse('files').root;
    expect(along(closed, Axis.horizontal), 150 + 4);
  });

  testWidgets('what is at the edges is over panels, and not over tabs', (
    tester,
  ) async {
    final pressed = <RawDockSide>[];
    await _open(tester, pressed: pressed.add);
    await tester.tapAt(const Offset(5, 300));
    await tester.tapAt(const Offset(895, 300));
    await tester.tapAt(const Offset(450, 595));
    expect(pressed, [RawDockSide.start, RawDockSide.end, RawDockSide.bottom]);
    await tester.tapAt(const Offset(5, 15));
    await tester.tapAt(const Offset(450, 300));
    expect(pressed, hasLength(3));
  });

  testWidgets('a panel keeps all it has as it moves', (tester) async {
    final layout = await _open(tester);
    final state = tester.state<_PanelState>(find.byType(_Panel).at(1));
    expect(state.widget.id, 'one');
    final list = find.descendant(
      of: find.byWidget(state.widget),
      matching: find.byType(ListView),
    );
    await tester.drag(list, const Offset(0, -500));
    state.focus.requestFocus();
    state.words.selection = const TextSelection.collapsed(offset: 4);
    await tester.pump();
    final scrolled = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position
        .pixels;
    expect(scrolled, greaterThan(300));
    final first = tester.getRect(find.text('one shown'));
    _PanelState.forget();

    final places = <Rect>{};
    for (final move in <RawDockLayout Function(RawDockLayout)>[
      (now) => now.put('one', near: 'notes'),
      (now) => now.put('one', near: 'files', side: RawDockSide.bottom),
      (now) => now.put('one', side: RawDockSide.top),
      (now) => now.put('one', side: RawDockSide.end, extent: 300),
      (now) => now.put('one', near: 'middle', index: 0),
    ]) {
      layout.value = move(layout.value);
      await tester.pump(const Duration(milliseconds: 100));
      places.add(tester.getRect(find.byWidget(state.widget)));
      expect(state.mounted, isTrue);
      expect(state.focus.hasPrimaryFocus, isTrue);
      expect(state.words.text, 'half a comment');
      expect(state.words.selection.baseOffset, 4);
      expect(
        tester
            .state<ScrollableState>(
              find.descendant(of: list, matching: find.byType(Scrollable)),
            )
            .position
            .pixels,
        scrolled,
      );
    }
    expect(places.length, 5);
    expect(tester.getRect(find.text('one shown')), first);
    expect(state.turning.lastElapsedDuration!.inMilliseconds, greaterThan(400));
    expect(_PanelState.made, isEmpty);
    // Only laid out anew: nothing is built.
    expect(_PanelState.built, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a panel that is not shown is there, and not laid out', (
    tester,
  ) async {
    final layout = await _open(tester);
    expect(find.text('two shown'), findsNothing);
    expect(find.text('two shown', skipOffstage: false), findsOneWidget);
    expect(_PanelState.laidOut, isNot(contains('two')));
    layout.value = layout.value.select('two');
    await tester.pump();
    expect(find.text('two shown'), findsOneWidget);
    expect(find.text('one shown'), findsNothing);
    _PanelState.forget();
    // The one behind it isn't laid out as the group changes its size.
    layout.value = layout.value.remove('files');
    await tester.pump();
    expect(_PanelState.laidOut, ['two']);
    // What changes in it meanwhile is there when it is shown.
    tester
            .state<_PanelState>(
              find.byWidgetPredicate(
                (widget) => widget is _Panel && widget.id == 'one',
                skipOffstage: false,
              ),
            )
            .words
            .text =
        'changed';
    await tester.pump();
    layout.value = layout.value.select('one');
    await tester.pump();
    expect(find.text('one shown'), findsOneWidget);
    expect(find.text('changed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closed groups are as large as their tabs', (tester) async {
    DockPlan? plan;
    final layout = await _open(tester, onPlan: (now) => plan = now);
    expect([for (final area in plan!.areas) area!.rect.width], [200, 492, 200]);
    expect(plan!.areas.first!.body.top, 30);
    layout.value = layout.value.collapse('files');
    await tester.pump();
    await tester.pump();
    expect([for (final area in plan!.areas) area!.rect.width], [30, 662, 200]);
    expect(plan!.areas.first!.body.isEmpty, isTrue);
    expect(plan!.gaps.first.moves, isNull);
    expect(plan!.gaps.last.moves, (1, 2));
    expect(find.text('files shown'), findsNothing);
    layout.value = layout.value.select('files');
    await tester.pump();
    expect(tester.getSize(find.byType(_Panel).first).width, 200);
  });

  testWidgets('starts at the right in right-to-left text', (tester) async {
    DockPlan? plan;
    await _open(
      tester,
      direction: TextDirection.rtl,
      onPlan: (now) => plan = now,
    );
    expect(plan!.areas.first!.rect, const Rect.fromLTRB(700, 0, 900, 600));
    expect(plan!.areas.last!.rect, const Rect.fromLTRB(0, 0, 200, 600));
    expect(plan!.gaps.first.rect, const Rect.fromLTRB(696, 0, 700, 600));
  });
}
