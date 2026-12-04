// RawSlider: one value along a track. A press sends the thumb there and a
// drag moves it (Material's Slider), the keys step it, a screen reader
// hears one slider over the whole box; the look paints the track, thumb,
// marks and value bubble through builders, laid out in the slider's box.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

late RawSliderDetails _track;
late RawSliderDetails _thumb;
RawSliderDetails? _bubble;
final List<RawSliderMark> _marks = [];
final List<String> _calls = [];

// A slider 440 wide with a 40 by 40 thumb: the thumb's centre runs from 20
// to 420, so x = 20 + 400 * fraction.
class _Host extends StatefulWidget {
  const _Host({
    this.enabled = true,
    this.value = 50,
    this.divisions,
    this.marks,
    this.axis = Axis.horizontal,
    this.growsToward = VerticalDirection.up,
    this.interaction = RawSliderInteraction.tapAndSlide,
    this.bubble = false,
    this.showValueIndicator = RawSliderValueIndicator.whileActive,
    this.mouseCursor,
    this.formatter = true,
  });

  final bool enabled;
  final double value;
  final int? divisions;
  final List<double>? marks;
  final Axis axis;
  final VerticalDirection growsToward;
  final RawSliderInteraction interaction;
  final bool bubble;
  final RawSliderValueIndicator showValueIndicator;
  final MouseCursor? mouseCursor;
  final bool formatter;

  @override
  State<_Host> createState() => _HostState();
}

late _HostState _host;

class _HostState extends State<_Host> {
  late double value = widget.value;

  @override
  Widget build(BuildContext context) {
    _host = this;
    final slider = RawSlider(
      value: value,
      max: 100,
      divisions: widget.divisions,
      marks: widget.marks,
      axis: widget.axis,
      growsToward: widget.growsToward,
      interaction: widget.interaction,
      showValueIndicator: widget.showValueIndicator,
      mouseCursor: widget.mouseCursor,
      semanticLabel: 'Volume',
      semanticFormatterCallback: widget.formatter
          ? (v) => '${v.round()}'
          : null,
      onChangeStart: (v) => _calls.add('start ${v.round()}'),
      onChangeEnd: (v) => _calls.add('end ${v.round()}'),
      onChanged: widget.enabled
          ? (next) => setState(() {
              value = next;
              _calls.add('change ${next.round()}');
            })
          : null,
      trackBuilder: (context, details) {
        _track = details;
        return const ColoredBox(
          key: ValueKey('track'),
          color: Color(0xFFCCCCCC),
        );
      },
      thumbBuilder: (context, details) {
        _thumb = details;
        return const SizedBox(
          key: ValueKey('thumb'),
          width: 20,
          height: 20,
          child: ColoredBox(color: Color(0xFF333333)),
        );
      },
      markBuilder: (context, mark, details) {
        _marks.add(mark);
        return SizedBox(
          key: ValueKey('mark ${mark.index}'),
          width: 2,
          height: 6,
        );
      },
      valueIndicatorBuilder: widget.bubble
          ? (context, details) {
              _bubble = details;
              return SizedBox(
                key: const ValueKey('bubble'),
                width: 30,
                height: 20,
                child: Text('${details.value.round()}'),
              );
            }
          : null,
    );
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: widget.axis == Axis.horizontal
            ? SizedBox(width: 440, child: slider)
            : SizedBox(height: 440, child: slider),
      ),
    );
  }
}

// A point [fraction] along the slider's run (horizontal: x = 20 + 400 *
// fraction from its left, mid-height).
Offset _at(WidgetTester tester, double fraction, {bool rtl = false}) {
  final box = tester.getTopLeft(find.byType(RawSlider));
  final f = rtl ? 1 - fraction : fraction;
  return box + Offset(20 + 400 * f, 20);
}

Future<MouseCursor?> _cursorAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  addTearDown(mouse.removePointer);
  await tester.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

Widget _app(Widget child, {TextDirection dir = TextDirection.ltr}) =>
    harness(child, textDirection: dir);

void main() {
  setUp(() {
    _calls.clear();
    _marks.clear();
    _bubble = null;
  });

  behaviourContract(
    'RawSlider',
    build: (c) => _Host(enabled: c.enabled),
    node: () => find.bySemanticsLabel('Volume'),
    root: () => find.byType(RawSlider),
    semantics: isSemantics(
      label: 'Volume',
      value: '50',
      increasedValue: '51',
      decreasedValue: '49',
      isSlider: true,
      isFocusable: true,
      hasEnabledState: true,
      isEnabled: true,
      hasIncreaseAction: true,
      hasDecreaseAction: true,
    ),
    disabled: isSemantics(
      label: 'Volume',
      value: '50',
      isSlider: true,
      hasEnabledState: true,
      isEnabled: false,
      isFocusable: false,
      hasIncreaseAction: false,
      hasDecreaseAction: false,
    ),
    keyboard: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowRight);
      expect(p.data.value, '51');
      await p.key(LogicalKeyboardKey.arrowUp);
      expect(p.data.value, '52');
      await p.key(LogicalKeyboardKey.pageDown);
      expect(p.data.value, '42');
      await p.key(LogicalKeyboardKey.end);
      expect(p.data.value, '100');
      await p.key(LogicalKeyboardKey.home);
      expect(p.data.value, '0');
    },
    rtl: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowLeft);
      expect(p.data.value, '51', reason: 'Left is up, right to left');
    },
    motion: (p) async {
      await p.tabInto();
      await p.key(LogicalKeyboardKey.arrowRight);
    },
  );

  testWidgets('one slider node covers the whole box', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(const _Host()));
    final node = tester.getSemantics(find.bySemanticsLabel('Volume'));
    expect(node.rect.size, const Size(440, 40));
    expect(
      find.bySemanticsLabel(RegExp('.')),
      findsOneWidget,
      reason: 'nothing the builders paint is read',
    );
    semantics.dispose();
  });

  testWidgets('without a formatter it speaks a whole percentage', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(const _Host(value: 25, formatter: false)));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      isSemantics(value: '25%', increasedValue: '26%', decreasedValue: '24%'),
    );
    semantics.dispose();
  });

  testWidgets('a press sends the thumb under the pointer, one change', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host()));
    await tester.tapAt(_at(tester, 0.25));
    await tester.pump();
    expect(_host.value, 25);
    expect(_calls, ['start 50', 'change 25', 'end 25']);
  });

  testWidgets('right to left, the track starts at the right', (tester) async {
    await tester.pumpWidget(_app(const _Host(), dir: TextDirection.rtl));
    await tester.tapAt(_at(tester, 0.25, rtl: true));
    await tester.pump();
    expect(_host.value, 25);
    expect(_track.fraction, 0.25);
    final thumb = tester.getCenter(find.byKey(const ValueKey('thumb')));
    expect(thumb.dx, _at(tester, 0.25, rtl: true).dx);
  });

  testWidgets('a drag moves it under the pointer, snapped to divisions', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host(divisions: 4)));
    final g = await tester.startGesture(_at(tester, 0.5));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      _thumb.states,
      containsAll(<WidgetState>{WidgetState.pressed, WidgetState.dragged}),
    );
    await g.moveBy(const Offset(30, 0));
    await g.moveTo(_at(tester, 0.8));
    await tester.pump();
    expect(_host.value, 75, reason: '80 snaps to the nearest quarter');
    await g.moveTo(_at(tester, 1.4));
    await tester.pump();
    expect(_host.value, 100, reason: 'past the end it holds the end');
    await g.up();
    await tester.pump();
    expect(_thumb.states, isNot(contains(WidgetState.dragged)));
    expect(_calls.first, 'start 50');
    expect(_calls.last, 'end 100');
    expect(_calls.where((c) => c.startsWith('start')), hasLength(1));
    expect(_calls.where((c) => c.startsWith('end')), hasLength(1));
  });

  testWidgets('a quick drag is one change: one start, one end', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    await tester.dragFrom(_at(tester, 0.1), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(_host.value, closeTo(50, 0.001));
    expect(_calls.where((c) => c.startsWith('start')), hasLength(1));
    expect(_calls.where((c) => c.startsWith('end')), hasLength(1));
    expect(_calls.first, 'start 50');
  });

  testWidgets('a press takes the focus without showing it', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    await tester.tapAt(_at(tester, 0.3));
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'RawSlider');
    expect(_thumb.states, isNot(contains(WidgetState.focused)));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_host.value, 31, reason: 'the keys after a press move it');
  });

  testWidgets('a vertical slider grows up from the bottom', (tester) async {
    await tester.pumpWidget(_app(const _Host(axis: Axis.vertical)));
    final box = tester.getTopLeft(find.byType(RawSlider));
    expect(tester.getSize(find.byType(RawSlider)), const Size(40, 440));
    // A quarter up from the bottom: y = 420 - 400 * 0.25.
    await tester.tapAt(box + const Offset(20, 320));
    await tester.pump();
    expect(_host.value, 25);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_host.value, 26);
    final thumb = tester.getCenter(find.byKey(const ValueKey('thumb')));
    expect(thumb.dy, closeTo(box.dy + 420 - 400 * 0.26, 0.001));
  });

  testWidgets('a vertical slider that grows down starts at the top', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const _Host(axis: Axis.vertical, growsToward: VerticalDirection.down),
      ),
    );
    final box = tester.getTopLeft(find.byType(RawSlider));
    await tester.tapAt(box + const Offset(20, 120));
    await tester.pump();
    expect(_host.value, 25);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_host.value, 26);
  });

  testWidgets('the track fills the box; the thumb sits at the value', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host(value: 75)));
    expect(
      tester.getRect(find.byKey(const ValueKey('track'))),
      tester.getRect(find.byType(RawSlider)),
    );
    expect(_track.inset, 20);
    expect(_track.fraction, 0.75);
    expect(
      tester.getCenter(find.byKey(const ValueKey('thumb'))),
      _at(tester, 0.75),
    );
  });

  testWidgets('marks stand on each division, the filled ones active', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host(divisions: 4)));
    expect(_marks.map((m) => m.value), [0, 25, 50, 75, 100]);
    expect(_marks.map((m) => m.active), [true, true, true, false, false]);
    for (final m in _marks) {
      expect(
        tester.getCenter(find.byKey(ValueKey('mark ${m.index}'))),
        _at(tester, m.fraction),
      );
    }
  });

  testWidgets('marks it is given stand where their values do', (tester) async {
    await tester.pumpWidget(_app(const _Host(marks: [90, 10])));
    expect(_marks.map((m) => m.value), [10, 90]);
    expect(
      tester.getCenter(find.byKey(const ValueKey('mark 1'))),
      _at(tester, 0.9),
    );
  });

  testWidgets('no marks without divisions or values', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    expect(_marks, isEmpty);
  });

  testWidgets('hover over the slider; the thumb hovers only under it', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: _at(tester, 0.1));
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(_track.states, contains(WidgetState.hovered));
    expect(_thumb.thumbStates, isNot(contains(WidgetState.hovered)));
    await mouse.moveTo(_at(tester, 0.5));
    await tester.pump();
    expect(_thumb.thumbHovered, isTrue);
    expect(_thumb.thumbStates, contains(WidgetState.hovered));
  });

  testWidgets('the cursor clicks over the track', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    expect(await _cursorAt(tester, _at(tester, 0.1)), SystemMouseCursors.click);
  });

  testWidgets('the cursor grabs over the thumb', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    expect(await _cursorAt(tester, _at(tester, 0.5)), SystemMouseCursors.grab);
  });

  testWidgets('the cursor is grabbing over the track while dragged', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: _at(tester, 0.5));
    addTearDown(mouse.removePointer);
    await mouse.down(_at(tester, 0.5));
    await mouse.moveTo(_at(tester, 0.9));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.grabbing,
    );
    await mouse.up();
  });

  testWidgets('the cursor is the arrow while it is off', (tester) async {
    await tester.pumpWidget(_app(const _Host(enabled: false)));
    expect(await _cursorAt(tester, _at(tester, 0.5)), SystemMouseCursors.basic);
    expect(_track.states, contains(WidgetState.disabled));
    expect(_track.enabled, isFalse);
  });

  testWidgets('a given cursor resolves per state', (tester) async {
    await tester.pumpWidget(
      _app(
        _Host(
          enabled: false,
          mouseCursor: WidgetStateMouseCursor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.precise,
          ),
        ),
      ),
    );
    expect(
      await _cursorAt(tester, _at(tester, 0.1)),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('a disabled slider takes no press', (tester) async {
    await tester.pumpWidget(_app(const _Host(enabled: false)));
    await tester.tapAt(_at(tester, 0.2));
    await tester.pump();
    expect(_host.value, 50);
    expect(_calls, isEmpty);
  });

  testWidgets('tapOnly: a press moves it, a drag does not', (tester) async {
    await tester.pumpWidget(
      _app(const _Host(interaction: RawSliderInteraction.tapOnly)),
    );
    await tester.dragFrom(_at(tester, 0.5), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(_host.value, 50);
    await tester.tapAt(_at(tester, 0.2));
    await tester.pump();
    expect(_host.value, 20);
  });

  testWidgets('slideOnly: a press does nothing, a drag moves by its length', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const _Host(interaction: RawSliderInteraction.slideOnly)),
    );
    await tester.tapAt(_at(tester, 0.2));
    await tester.pump();
    expect(_host.value, 50);
    final g = await tester.startGesture(_at(tester, 0.1));
    await g.moveBy(const Offset(20, 0));
    await g.moveBy(const Offset(40, 0));
    await g.up();
    await tester.pump();
    expect(
      _host.value,
      greaterThan(50),
      reason: 'it moves from where it was, by the drag',
    );
    expect(_host.value, lessThanOrEqualTo(65));
  });

  testWidgets('slideThumb: only a drag from the thumb moves it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const _Host(interaction: RawSliderInteraction.slideThumb)),
    );
    await tester.dragFrom(_at(tester, 0.1), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(_host.value, 50, reason: 'a drag on the track does nothing');
    final g = await tester.startGesture(_at(tester, 0.5));
    await g.moveBy(const Offset(20, 0));
    await g.moveBy(const Offset(40, 0));
    await g.up();
    await tester.pump();
    expect(_host.value, greaterThan(50));
    expect(_host.value, lessThanOrEqualTo(65));
  });

  testWidgets('the bubble shows in the overlay while a pointer holds it', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host(bubble: true)));
    expect(find.byKey(const ValueKey('bubble')), findsNothing);
    final g = await tester.startGesture(_at(tester, 0.5));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    final bubble = find.byKey(const ValueKey('bubble'));
    expect(bubble, findsOneWidget);
    final sliderBox = tester.renderObject(find.byType(RawSlider));
    var paints = tester.renderObject(bubble).parent;
    while (paints != null && paints != sliderBox) {
      paints = paints.parent;
    }
    expect(paints, isNull, reason: 'painted in the overlay, not the slider');
    // Its bottom centre on the thumb box's top centre (20 above the
    // track's middle).
    expect(tester.getBottomLeft(bubble).dy, _at(tester, 0.5).dy - 20);
    expect(tester.getCenter(bubble).dx, _at(tester, 0.5).dx);
    expect(_bubble?.value, 50);
    await g.moveTo(_at(tester, 0.75));
    await tester.pump();
    expect(find.text('75'), findsOneWidget, reason: 'it follows the value');
    expect(tester.getCenter(bubble).dx, _at(tester, 0.75).dx);
    await g.up();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('bubble')), findsNothing);
  });

  testWidgets('the bubble shows while the keyboard focus shows', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Host(bubble: true)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('bubble')), findsOneWidget);
  });

  testWidgets('the bubble always shows when asked', (tester) async {
    await tester.pumpWidget(
      _app(
        const _Host(
          bubble: true,
          showValueIndicator: RawSliderValueIndicator.always,
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('bubble')), findsOneWidget);
  });

  testWidgets('without an overlay the bubble shows in the slider', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(),
          child: _Host(
            bubble: true,
            showValueIndicator: RawSliderValueIndicator.always,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('bubble')), findsOneWidget);
  });

  testWidgets('a drag across a division plays the step', (tester) async {
    var steps = 0;
    await tester.pumpWidget(
      _app(
        RawHapticsScope(
          haptics: RawHaptics(selectionChanged: () => steps++),
          child: const _Host(divisions: 4),
        ),
      ),
    );
    final g = await tester.startGesture(_at(tester, 0.5));
    await g.moveBy(const Offset(30, 0));
    await g.moveTo(_at(tester, 0.75));
    await tester.pump();
    await g.moveTo(_at(tester, 1));
    await tester.pump();
    await g.up();
    expect(steps, greaterThanOrEqualTo(2));
  });

  testWidgets('a vertical drag in a scroll view scrolls, the value stays', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        ListView(
          controller: controller,
          children: const [_Host(), SizedBox(height: 2000)],
        ),
      ),
    );
    await tester.dragFrom(_at(tester, 0.2), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(_host.value, 50);
    expect(_calls, isEmpty);
  });

  testWidgets('turned off mid-drag, the drag ends', (tester) async {
    await tester.pumpWidget(_app(const _Host()));
    final g = await tester.startGesture(_at(tester, 0.5));
    await g.moveBy(const Offset(40, 0));
    await tester.pump();
    await tester.pumpWidget(_app(const _Host(enabled: false)));
    await g.moveBy(const Offset(40, 0));
    await g.up();
    await tester.pump();
    expect(_track.states, isNot(contains(WidgetState.dragged)));
  });

  testWidgets('it describes itself', (tester) async {
    final slider = RawSlider(
      value: 0.5,
      onChanged: null,
      trackBuilder: (context, details) => const SizedBox(),
      divisions: 4,
      axis: Axis.vertical,
    );
    final props = slider
        .toDiagnosticsNode()
        .getProperties()
        .where((p) => !p.isFiltered(DiagnosticLevel.info))
        .map((p) => p.toString())
        .toList();
    expect(
      props,
      containsAll(<String>[
        'value: 0.5',
        'has trackBuilder',
        'divisions: 4',
        'axis: vertical',
      ]),
    );
  });
}
