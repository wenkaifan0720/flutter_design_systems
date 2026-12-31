// Text that arrives in pieces: whole words, nothing that has come moves, and
// a long text costs what its last paragraph costs.
import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

class _Painter extends RawArrivalPainter {
  const _Painter(this.seen);

  final List<(Rect, double)> seen;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    seen.add((arrival.box, arrival.presence));
    arrival.paint();
  }
}

// Leaves out all that is on its way.
class _None extends RawArrivalPainter {
  const _None();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {}
}

// A widget in the text that counts its paints.
class _Dot extends LeafRenderObjectWidget {
  const _Dot();

  static int painted = 0;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDot();
}

class _RenderDot extends RenderBox {
  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) => _Dot.painted++;
}

void main() {
  final seen = <(Rect, double)>[];
  setUp(seen.clear);

  Widget text(
    String text, {
    bool done = false,
    bool still = false,
    bool oneByOne = false,
    InlineSpan? span,
  }) => _host(
    still: still,
    SizedBox(
      width: 100,
      child: RawArrivingText(
        span ?? TextSpan(text: text),
        done: done,
        painter: _Painter(seen),
        oneByOne: oneByOne,
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          curve: Curves.linear,
        ),
      ),
    ),
  );
  RenderParagraph paragraph(WidgetTester tester) =>
      tester.renderObject(find.byWidgetPredicate((w) => w is RichText));
  String shown(WidgetTester tester) => paragraph(tester).text.toPlainText();

  testWidgets('the last word waits until it is whole', (tester) async {
    await tester.pumpWidget(text('one tw'));
    expect(shown(tester), 'one ');
    await tester.pumpWidget(text('one two th'));
    expect(shown(tester), 'one two ');
    await tester.pumpWidget(text('one two th', done: true));
    expect(shown(tester), 'one two th');
    await tester.pumpAndSettle();
    await tester.pumpWidget(text('你好世界'));
    expect(shown(tester), '你好世');
    await tester.pumpAndSettle();
  });

  testWidgets('what has come never moves', (tester) async {
    const whole = 'aa bbb c dddd ee fffff g hh iii jjjj k ll';
    final placed = <int, Rect>{};
    for (var n = 1; n <= whole.length; n++) {
      await tester.pumpWidget(
        text(whole.substring(0, n), done: n == whole.length),
      );
      final letters = shown(tester).trimRight().length;
      for (var i = 0; i < letters; i++) {
        final box = paragraph(tester)
            .getBoxesForSelection(
              TextSelection(baseOffset: i, extentOffset: i + 1),
            )
            .first
            .toRect();
        expect(placed.putIfAbsent(i, () => box), box, reason: 'letter $i');
      }
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('what has come keeps its shadow while more comes', (
    tester,
  ) async {
    addTearDown(() => RawArrivingText.debugInBrowser = null);

    const page = Key('page'), at = Offset(100, 40);
    const black = Color(0xFF000000), red = Color(0xFFFF0000);
    // Below its line, above it and before it: there the next word's is behind
    // the first.
    const style = TextStyle(
      fontSize: 20,
      height: 1,
      color: black,
      shadows: [
        Shadow(color: red, offset: Offset(0, 24)),
        Shadow(color: red, offset: Offset(0, -24)),
        Shadow(color: red, offset: Offset(-80, 0)),
      ],
    );
    Widget made(String words) => _host(
      RepaintBoundary(
        key: page,
        child: SizedBox(
          width: 400,
          height: 120,
          child: Padding(
            padding: EdgeInsets.only(left: at.dx, top: at.dy),
            child: RawArrivingText(
              TextSpan(text: words),
              done: false,
              style: style,
              painter: _Painter(seen),
            ),
          ),
        ),
      ),
    );
    // Its ink left of where the next word will stand, without the breath of it
    // that a letter leaves on the pixels round its edge.
    Future<List<int>> before(double x) async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(page))
          .toImage();
      final bytes = (await tester.runAsync(image.toByteData))!;
      final width = image.width, height = image.height;
      image.dispose();
      return [
        for (var y = 0; y < height; y++)
          for (var i = 0; i < x; i++)
            if (bytes.getUint32((y * width + i) * 4) case final p)
              p & 0xFF < 128 ? 0 : p,
      ];
    }

    for (final browser in [false, true]) {
      RawArrivingText.debugInBrowser = browser;
      await tester.pumpWidget(made('one '));
      final next = at.dx + 4 * 20;
      // Without the last column, which the next shadow's edge touches.
      final stood = await before(next - 1);
      // 3 letters and their 3 shadows.
      expect(stood.where((p) => p == 0xFF0000FF).length, 3 * 3 * 400);
      await tester.pumpWidget(made('one two '));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(seen, isNotEmpty);
        expect(await before(next - 1), stood, reason: 'frame $i, $browser');
      }
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });

  // Its boxes and the holes of other platforms leave out the same.
  for (final (what, height, widgets) in [
    ('tight lines of several sizes', .8, <Size>[]),
    (
      'widgets lower and taller than a line',
      1.0,
      [const Size(12, 6), const Size(12, 34)],
    ),
  ]) {
    testWidgets('a browser shows no more before it comes: $what', (
      tester,
    ) async {
      addTearDown(() => RawArrivingText.debugInBrowser = null);
      const page = Key('page');
      Widget made(bool more) => _host(
        RepaintBoundary(
          key: page,
          child: SizedBox(
            width: 130,
            height: 180,
            child: RawArrivingText(
              TextSpan(
                children: [
                  const TextSpan(text: 'one '),
                  if (more) ...[
                    const TextSpan(text: 'two three '),
                    for (final size in widgets)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: SizedBox.fromSize(size: size),
                      ),
                    const TextSpan(
                      text: 'four ',
                      style: TextStyle(fontSize: 33),
                    ),
                    const TextSpan(text: 'five '),
                  ],
                ],
              ),
              done: false,
              style: TextStyle(
                fontSize: 20,
                height: height,
                color: const Color(0xFF000000),
              ),
              painter: const _None(),
            ),
          ),
        ),
      );
      // The pixels with some ink.
      Future<Set<int>> ink() async {
        final image = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(page))
            .toImage(pixelRatio: 3);
        final bytes = (await tester.runAsync(image.toByteData))!;
        image.dispose();
        return {
          for (var i = 0; i < bytes.lengthInBytes; i += 4)
            if (bytes.getUint8(i + 3) > 0) i,
        };
      }

      final shown = <Set<int>>[];
      for (final browser in [false, true]) {
        RawArrivingText.debugInBrowser = browser;
        await tester.pumpWidget(made(false));
        expect(await ink(), isNotEmpty);
        await tester.pumpWidget(made(true));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 16));
        shown.add(await ink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
      }
      expect(shown.last.difference(shown.first), isEmpty);
    });
  }

  group('in a browser', () {
    setUp(() => RawArrivingText.debugInBrowser = true);
    tearDown(() => RawArrivingText.debugInBrowser = null);

    // What is painted of the letters in one paint, and how it is cut.
    Iterable<Invocation> calls(WidgetTester tester, Symbol name) {
      final canvas = TestRecordingCanvas();
      paragraph(tester)
          .paint(TestRecordingPaintingContext(canvas), Offset.zero);
      return canvas.invocations
          .map((call) => call.invocation)
          .where((call) => call.memberName == name);
    }

    testWidgets('each line that comes has what stands painted twice more', (
      tester,
    ) async {
      Widget made(String words) => text('one two three $words', oneByOne: true);
      await tester.pumpWidget(made(''));
      await tester.pumpWidget(made('four five six ' * 12));
      var most = 0;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.clear();
        most = math.max(most, calls(tester, #drawParagraph).length);
        final cuts = calls(tester, #clipRect);
        expect(
          cuts.where((cut) => cut.namedArguments[#clipOp] == ClipOp.difference),
          isEmpty,
        );
      }
      final lines = (paragraph(tester).size.height / 10).round();
      expect(lines, greaterThan(12));
      expect(most, inInclusiveRange(lines, 3 * lines + 2));
      await tester.pumpAndSettle();
    });

    testWidgets('a very long text that comes at once is cut in one go', (
      tester,
    ) async {
      await tester.pumpWidget(text('one '));
      await tester.pumpWidget(text('one ${'two three ' * 300}'));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 1));
      seen.clear();
      final paints = calls(tester, #drawParagraph).length;
      expect(paints, lessThanOrEqualTo(seen.length + 1));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('new words come one after another, then rest', (tester) async {
    await tester.pumpWidget(text('one '));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'there from the start',
    );
    await tester.pumpWidget(text('one two three '));
    await tester.pump(const Duration(milliseconds: 16));
    seen.clear();
    await tester.pump(const Duration(milliseconds: 100));
    expect(seen, hasLength(2));
    expect(seen.first.$2, greaterThan(seen.last.$2));
    expect(
      seen.first.$1.left - tester.getTopLeft(find.byType(RawArrivingText)).dx,
      40,
    );
    await tester.pumpAndSettle();
    seen.clear();
    paragraph(tester).markNeedsPaint();
    await tester.pump();
    expect(seen, isEmpty);
  });

  testWidgets('however much comes at once is there soon', (tester) async {
    await tester.pumpWidget(text(''));
    await tester.pumpWidget(text('word ' * 300));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      {for (final (_, presence) in seen) presence},
      hasLength(lessThanOrEqualTo(12)),
      reason: 'a few groups, not 300 words',
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Reduce Motion: there at once', (tester) async {
    await tester.pumpWidget(text('one ', still: true));
    await tester.pumpWidget(text('one two ', still: true));
    expect(tester.hasRunningAnimations, isFalse);
    expect(seen, isEmpty);
    expect(shown(tester), 'one two ');
  });

  testWidgets('a widget in the text comes with its words', (tester) async {
    InlineSpan span(String end) => TextSpan(
      children: [
        const TextSpan(text: 'one two', style: TextStyle(fontSize: 12)),
        const WidgetSpan(
          child: SizedBox.square(dimension: 8, child: Text('1')),
        ),
        TextSpan(text: end),
      ],
    );
    await tester.pumpWidget(text('', span: span('')));
    expect(find.text('1'), findsNothing, reason: 'the word is not whole');
    await tester.pumpWidget(text('', span: span(' three')));
    expect(find.text('1'), findsOne);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('a screen reader reads what has come', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(text('one two thr'));
    expect(find.bySemanticsLabel(RegExp('^one two')), findsOne);
    handle.dispose();
  });

  testWidgets('a finger near a widget in the text reaches it, a mouse does '
      'not', (tester) async {
    final pressed = <int>[];
    Widget mark(int n) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pressed.add(n),
      child: const SizedBox(width: 6, height: 10),
    );
    Widget page(RawInput input) => RawTapTargetScope(
      targets: RawTapTargets.fallback.copyWith(input: input),
      child: text(
        '',
        done: true,
        span: TextSpan(
          children: [
            const TextSpan(text: 'aaa'),
            WidgetSpan(child: mark(1)),
            const TextSpan(text: 'b'),
            WidgetSpan(child: mark(2)),
            const TextSpan(text: ' cc dddddd'),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page(RawInput.touch));
    await tester.pumpAndSettle();
    final at = tester.getTopLeft(find.byWidgetPredicate((w) => w is RichText));
    // Letters 10 wide: the marks stand at 30 to 36 and at 46 to 52.
    await tester.tapAt(at + const Offset(20, 5));
    expect(pressed, [1]);
    await tester.tapAt(at + const Offset(44, 5));
    expect(pressed, [1, 2]);
    await tester.tapAt(at + const Offset(95, 5));
    expect(pressed, [1, 2]);
    await tester.pumpWidget(page(RawInput.pointer));
    await tester.tapAt(at + const Offset(20, 5));
    expect(pressed, [1, 2]);
    await tester.tapAt(at + const Offset(33, 5));
    expect(pressed, [1, 2, 1]);
  });

  testWidgets('one by one, a line fills before the next begins', (
    tester,
  ) async {
    // Ten letters to a line, and more words at once than there are groups.
    final words = [for (var i = 0; i < 40; i++) 'a${i % 10}b '].join();
    await tester.pumpWidget(text('one ', oneByOne: true));
    await tester.pumpWidget(text('one $words', oneByOne: true));
    var lines = 0;
    for (var i = 0; i < 40 && tester.hasRunningAnimations; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      expect(
        seen.where((s) => s.$2 > 0 && s.$2 < 1).length,
        lessThanOrEqualTo(1),
        reason: 'one line at a time',
      );
      lines += seen.length;
      seen.clear();
    }
    expect(lines, greaterThan(10));
    await tester.pumpAndSettle();
  });

  testWidgets('one by one, a widget comes when its place is reached', (
    tester,
  ) async {
    InlineSpan span(bool more) => TextSpan(
      children: [
        const TextSpan(text: 'one '),
        if (more) ...const [
          TextSpan(text: 'two'),
          WidgetSpan(child: SizedBox(width: 20, height: 10, child: _Dot())),
          TextSpan(text: ' '),
        ],
      ],
    );
    await tester.pumpWidget(text('', oneByOne: true, span: span(false)));
    await tester.pumpWidget(text('', oneByOne: true, span: span(true)));
    final box = tester.renderObject<RenderBox>(find.byType(SizedBox).last);
    final at = box.localToGlobal(Offset.zero).dx;
    _Dot.painted = 0;
    var before = 0;
    for (var i = 0; i < 40 && tester.hasRunningAnimations; i++) {
      seen.clear();
      final was = _Dot.painted;
      await tester.pump(const Duration(milliseconds: 8));
      final came = seen.where((s) => s.$1.left < at && s.$2 > 0 && s.$2 < 1);
      if (came.isNotEmpty) {
        expect(_Dot.painted, was, reason: 'the word before it first');
        before++;
      }
    }
    expect(before, greaterThan(0));
    await tester.pumpAndSettle();
    expect(_Dot.painted, greaterThan(0));
  });

  testWidgets('a new colour reaches words at rest and on their way', (
    tester,
  ) async {
    Color? ink() => paragraph(tester).text.style?.color;
    Widget styled(String words, Color ink) => _host(
      RawArrivingText(
        TextSpan(text: words),
        done: false,
        style: TextStyle(color: ink),
        painter: _Painter(seen),
      ),
    );
    const dark = Color(0xFF111111), light = Color(0xFFEEEEEE);
    await tester.pumpWidget(styled('one ', dark));
    expect(ink(), dark);
    await tester.pumpWidget(styled('one ', light));
    expect(ink(), light);
    await tester.pumpWidget(styled('one two three ', light));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(styled('one two three ', dark));
    await tester.pump(const Duration(milliseconds: 16));
    expect(ink(), dark);
    await tester.pumpAndSettle();
  });

  testWidgets('a new paragraph comes in from its first word', (tester) async {
    Widget made({required bool isNew, bool still = false, Key? key}) => _host(
      still: still,
      RawArrivingText(
        const TextSpan(text: 'one two three '),
        key: key,
        done: false,
        isNew: isNew,
        painter: _Painter(seen),
      ),
    );
    await tester.pumpWidget(made(isNew: false, key: const Key('a')));
    expect(tester.binding.hasScheduledFrame, isFalse);
    seen.clear();
    await tester.pumpWidget(made(isNew: true, key: const Key('b')));
    expect(paragraph(tester).text.toPlainText(), 'one two three ');
    await tester.pump(const Duration(milliseconds: 60));
    expect(seen, isNotEmpty);
    await tester.pumpAndSettle();
    // Reduce Motion: there at once.
    seen.clear();
    await tester.pumpWidget(
      made(isNew: true, still: true, key: const Key('c')),
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(seen, isEmpty);
  });
}
