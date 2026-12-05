// DesignDragCursorCheck: the parts a mouse drags, dragged.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

enum _Cursors {
  // One cursor from the slider's state: click over the track, the thumb
  // grabs, grabbing while dragged.
  family,
  // The track always shows the click cursor: a quick drag flickers.
  trackClicks,
  // The thumb shows the click cursor too.
  thumbClicks,
  // The track grabs as the thumb does.
  trackGrabs,
}

// A slider as doc/recipes.md builds one: a track's gesture detector, and a
// RawValueHandle on it for its thumb.
class _Slider extends StatefulWidget {
  const _Slider(this.cursors, {this.enabled = true});

  final _Cursors cursors;
  final bool enabled;

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  static const _thumb = 20.0;
  double _value = .2;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    height: 40,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final run = constraints.maxWidth - _thumb;
        void drag(Offset local) => setState(
          () => _value = ((local.dx - _thumb / 2) / run).clamp(0.0, 1.0),
        );
        final on = widget.enabled;
        final track = switch (widget.cursors) {
          _ when !on => MouseCursor.defer,
          _Cursors.family =>
            _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.click,
          _Cursors.trackClicks ||
          _Cursors.thumbClicks => SystemMouseCursors.click,
          _Cursors.trackGrabs =>
            _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        };
        return MouseRegion(
          cursor: track,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: on ? (d) => drag(d.localPosition) : null,
            onHorizontalDragStart: on
                ? (d) {
                    setState(() => _dragging = true);
                    drag(d.localPosition);
                  }
                : null,
            onHorizontalDragUpdate: on ? (d) => drag(d.localPosition) : null,
            onHorizontalDragEnd: (_) => setState(() => _dragging = false),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                const SizedBox(width: double.infinity, height: 40),
                PositionedDirectional(
                  start: _value * run + _thumb / 2 - 20,
                  child: RawValueHandle(
                    value: _value,
                    onChanged: on ? (v) => setState(() => _value = v) : null,
                    dragging: _dragging,
                    semanticLabel: 'Volume',
                    mouseCursor: widget.cursors == _Cursors.thumbClicks
                        ? SystemMouseCursors.click
                        : null,
                    builder: (context, states) =>
                        const SizedBox(width: _thumb, height: _thumb),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _List extends StatefulWidget {
  const _List({super.key, this.cursor});

  final MouseCursor? cursor;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  final _items = ['Milk', 'Eggs', 'Bread', 'Tea', 'Rice'];

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    height: 300,
    child: RawReorderableList<String>(
      items: _items,
      labelOf: (item) => item,
      mouseCursor: widget.cursor,
      onReorder: (from, to) =>
          setState(() => _items.insert(to, _items.removeAt(from))),
      itemBuilder: (context, item, reorder) => SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(child: Text(item)),
            reorder.handle(const SizedBox(width: 40, height: 40)),
          ],
        ),
      ),
    ),
  );
}

Future<DesignReport> _check(WidgetTester tester, Widget part) async {
  await tester.pumpWidget(
    harness(Center(key: const Key('screen'), child: part)),
  );
  return const DesignDragCursorCheck(label: 'Test').check(
    tester.element(find.byKey(const Key('screen'))),
    sendEventToBinding: tester.sendEventToBinding,
    pump: tester.pump,
  );
}

void main() {
  testWidgets('a slider with one cursor from its state passes', (tester) async {
    final report = await _check(tester, const _Slider(_Cursors.family));
    expect(report.problems, isEmpty);
  });

  testWidgets('a slider whose track shows the click cursor while dragged '
      'flickers', (tester) async {
    final report = await _check(tester, const _Slider(_Cursors.trackClicks));
    expect(
      report.problems,
      contains(
        allOf(
          contains('a drag from the thumb of a slider "Volume"'),
          contains('click, grabbing (it changes'),
          contains('not grabbing throughout'),
        ),
      ),
    );
    expect(report.verify, throwsA(isA<DesignCheckError>()));
  });

  testWidgets('a slider whose thumb shows the click cursor has no grab', (
    tester,
  ) async {
    final report = await _check(tester, const _Slider(_Cursors.thumbClicks));
    expect(
      report.problems,
      contains(contains('shows no grab cursor over its thumb')),
    );
  });

  testWidgets('a slider whose track grabs is named', (tester) async {
    final report = await _check(tester, const _Slider(_Cursors.trackGrabs));
    expect(
      report.problems,
      contains(contains('shows the grab cursor over its track')),
    );
  });

  testWidgets('a slider that is off shows the arrow and passes', (
    tester,
  ) async {
    final report = await _check(
      tester,
      const _Slider(_Cursors.family, enabled: false),
    );
    expect(report.problems, isEmpty);
  });

  testWidgets("ui_core's range slider passes", (tester) async {
    final report = await _check(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          var values = const RawRangeValues(20, 80);
          return SizedBox(
            width: 300,
            child: RawRangeSlider(
              values: values,
              max: 100,
              onChanged: (next) => setState(() => values = next),
              trackBuilder: (context, track) => const SizedBox(height: 4),
              thumbBuilder: (context, index, states) =>
                  const SizedBox(width: 20, height: 20),
            ),
          );
        },
      ),
    );
    expect(report.problems, isEmpty);
  });

  testWidgets("ui_core's reorderable list passes; one whose handles show "
      'no cursor is named', (tester) async {
    expect((await _check(tester, const _List())).problems, isEmpty);
    final report = await _check(
      tester,
      const _List(key: ValueKey('defer'), cursor: MouseCursor.defer),
    );
    expect(report.problems, [
      contains('the reorderable item "Milk" shows no grab cursor over it'),
    ]);
  });

  testWidgets('a Draggable that shows no cursor is named', (tester) async {
    final report = await _check(
      tester,
      const Draggable<String>(
        data: 'card',
        feedback: SizedBox(width: 60, height: 60),
        child: SizedBox(width: 60, height: 60, child: Text('Card')),
      ),
    );
    expect(report.problems, [
      allOf(contains('"Card"'), contains('shows the arrow cursor')),
    ]);
  });
  testWidgets('a range slider with bar handles is read along its track', (
    tester,
  ) async {
    var values = const RawRangeValues(20, 80);
    final report = await _check(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 300,
          child: RawRangeSlider(
            values: values,
            max: 100,
            thumbSize: const Size(4, 40),
            onChanged: (next) => setState(() => values = next),
            trackBuilder: (context, track) => const SizedBox(height: 4),
            thumbBuilder: (context, index, states) =>
                const SizedBox(width: 4, height: 40),
          ),
        ),
      ),
    );
    expect(report.problems, isEmpty);
  });

  testWidgets('a slider as wide as the screen is read as a slider', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final good = await _check(
      tester,
      const SizedBox(width: 1400, child: _Slider(_Cursors.family)),
    );
    expect(good.problems, isEmpty);
    final bad = await _check(
      tester,
      const SizedBox(
        key: ValueKey('track clicks'),
        width: 1400,
        child: _Slider(_Cursors.trackClicks),
      ),
    );
    expect(bad.problems, [
      contains('a drag from the thumb'),
      contains('a drag from the track'),
    ]);
  });

  testWidgets("ui_core's wheel, wider than it is tall, is turned along its "
      "scroll axis and passes; ui_core's split view passes", (tester) async {
    var selection = const [3, 9];
    final wheel = await _check(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 400,
          height: 180,
          child: RawPicker(
            semanticLabel: 'Time',
            selection: selection,
            itemExtent: 36,
            onChanged: (next) => setState(() => selection = next),
            columns: (s) => [
              RawPickerColumn(
                itemCount: 12,
                itemLabel: (i) => '${i + 1}',
                semanticLabel: 'Hour',
              ),
              RawPickerColumn(
                itemCount: 60,
                itemLabel: (i) => '$i',
                semanticLabel: 'Minute',
              ),
            ],
            itemBuilder: (context, details) =>
                Center(child: Text(details.label)),
          ),
        ),
      ),
    );
    expect(wheel.problems, isEmpty);
    final split = await _check(
      tester,
      const SizedBox(
        width: 400,
        height: 200,
        child: RawSplitView(
          first: SizedBox.expand(),
          second: SizedBox.expand(),
          dividerBuilder: _rule,
        ),
      ),
    );
    expect(split.problems, isEmpty);
  });
}

Widget _rule(BuildContext context, Set<WidgetState> states, Axis axis) =>
    const ColoredBox(color: Color(0xFF000000));
