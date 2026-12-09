// A scroll area is a Tab stop that the keys scroll, and it shows the
// keyboard's focus as Terminal shows it on a bar: the cursor on the bar's
// cells, the rule and the thumb cut out of it. It drew nothing.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');

Widget _app(
  ScrollController controller, {
  required int lines,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  Axis axis = Axis.vertical,
}) => TermApp(
  brightness: brightness,
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        key: _frame,
        child: SizedBox(
          width: 240,
          height: 120,
          child: TermScrollArea(
            controller: controller,
            axis: axis,
            semanticLabel: 'Log',
            child: SingleChildScrollView(
              controller: controller,
              scrollDirection: axis,
              child: axis == Axis.vertical
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < lines; i++) Text('line $i'),
                      ],
                    )
                  : Row(
                      children: [
                        for (var i = 0; i < lines; i++) Text(' column $i '),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// How many of the six pixels at the frame's left, right and bottom edges
/// are the accent's: for each row at the sides, for each column at the
/// bottom.
Future<({List<int> left, List<int> right, List<int> bottom})> _accentAtEdges(
  WidgetTester tester,
) async {
  final accent = TermTheme.of(tester.element(find.byType(TermScrollArea)))
      .accent;
  final pixels = await paintedPixels(tester, find.byKey(_frame));
  final size = tester.getSize(find.byKey(_frame));
  final w = size.width.round();
  final h = size.height.round();
  bool isAccent(int x, int y) {
    final i = (y * w + x) * 4;
    return (pixels[i] - (accent.r * 255).round()).abs() <= 2 &&
        (pixels[i + 1] - (accent.g * 255).round()).abs() <= 2 &&
        (pixels[i + 2] - (accent.b * 255).round()).abs() <= 2;
  }

  int count(Iterable<(int, int)> cells) =>
      cells.where((c) => isAccent(c.$1, c.$2)).length;
  return (
    left: [
      for (var y = 0; y < h; y++) count([for (var x = 0; x < 6; x++) (x, y)]),
    ],
    right: [
      for (var y = 0; y < h; y++)
        count([for (var x = w - 6; x < w; x++) (x, y)]),
    ],
    bottom: [
      for (var x = 0; x < w; x++)
        count([for (var y = h - 6; y < h; y++) (x, y)]),
    ],
  );
}

int _least(List<int> counts) => counts.reduce((a, b) => a < b ? a : b);
int _most(List<int> counts) => counts.reduce((a, b) => a > b ? a : b);

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final where = '${brightness.name}, ${direction.name}';
      testWidgets("the keyboard's focus is the cursor down the bar at the "
          "area's end, the thumb a heavier cut in it: $where", (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(
            controller,
            lines: 40,
            brightness: brightness,
            direction: direction,
          ),
        );
        await tester.pumpAndSettle();
        final rest = await _accentAtEdges(tester);
        expect(_most(rest.left), 0);
        expect(_most(rest.right), 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = await _accentAtEdges(tester);
        final ltr = direction == TextDirection.ltr;
        final end = ltr ? keyed.right : keyed.left;
        final start = ltr ? keyed.left : keyed.right;
        expect(_most(start), 0, reason: 'the cursor stands at the end alone');
        // The cursor runs the bar's length; the thumb, at the top, cuts
        // more out of it than the track's rule does.
        expect(_least(end), greaterThan(0), reason: 'the cursor has a gap');
        expect(end.first, _least(end), reason: 'no thumb at the top');
        expect(end.last, _most(end));
        expect(_least(end), lessThan(_most(end)));

        // The keys scroll, and the thumb's cut goes to the foot.
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(controller.offset, controller.position.maxScrollExtent);
        final after = await _accentAtEdges(tester);
        final foot = ltr ? after.right : after.left;
        expect(_least(foot), greaterThan(0));
        expect(foot.first, _most(foot));
        expect(foot.last, _least(foot), reason: 'the thumb did not move');
      });
    }
  }

  testWidgets("with nothing to scroll the cursor stands where the bar would", (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller, lines: 2));
    await tester.pumpAndSettle();
    expect(_most((await _accentAtEdges(tester)).right), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final keyed = await _accentAtEdges(tester);
    expect(_least(keyed.right), greaterThan(0), reason: 'no cursor at the end');
    expect(_least(keyed.right), _most(keyed.right), reason: 'a thumb shows');
    expect(_most(keyed.left), 0);
  });

  testWidgets("an area that scrolls sideways shows it on the bar under it", (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller, lines: 40, axis: Axis.horizontal));
    await tester.pumpAndSettle();
    expect(_most((await _accentAtEdges(tester)).bottom), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final keyed = (await _accentAtEdges(tester)).bottom;
    expect(_least(keyed), greaterThan(0), reason: 'the cursor has a gap');
    expect(keyed.first, _least(keyed), reason: 'no thumb at the start');
    expect(keyed.last, _most(keyed));
    expect(_least(keyed), lessThan(_most(keyed)));
  });

  testWidgets("a pointer's press on the area shows no cursor", (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller, lines: 40));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_least((await _accentAtEdges(tester)).right), greaterThan(0));
    await tester.tap(find.text('line 2'));
    await tester.pumpAndSettle();
    expect(_most((await _accentAtEdges(tester)).right), 0);
  });
}
