import 'dart:ui' show ClipOp;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'scene.dart';

// In a browser the words that stand are painted in boxes round those on their way. Holes in them would take it a program for each number of holes,
// and from five on a mask that it paints on the processor in every frame.
void main() {
  SceneBinding.instance;
  setUp(() => RawArrivingText.debugInBrowser = true);
  tearDown(() => RawArrivingText.debugInBrowser = null);

  Widget at(String text, TextDirection way) => stage(
    SizedBox(
      width: 300,
      child: RawArrivingText(
        TextSpan(text: text),
        done: true,
        painter: const _Halfway(),
        style: const TextStyle(
          fontSize: 20,
          height: 1.4,
          color: Color(0xFF000000),
        ),
      ),
    ),
    color: const Color(0xFFFFFFFF),
    way: way,
  );

  for (final (name, way, first, more) in const [
    ('on a line', TextDirection.ltr, 'one two', ' six'),
    ('over lines', TextDirection.ltr, 'one two', ' three four five six seven'),
    ('from the start of a line', TextDirection.ltr, 'one two three', ' four'),
    ('right to left', TextDirection.rtl, 'אחת שתיים', ' שלוש ארבע חמש'),
    ('two ways', TextDirection.ltr, 'one אחת', ' שתיים three שלוש four'),
  ]) {
    testWidgets('words that come $name leave those that stand as they are', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(at(first, way));
      await t.pumpAndSettle();
      final RenderParagraph letters = t.renderObject(
        find.bySubtype<RichText>(),
      );
      await t.pumpWidget(at('$first$more', way));
      final frames = <Seen>[];
      var most = 0;
      for (var i = 0; i < 40; i++) {
        frames.add(await see(t));
        final canvas = TestRecordingCanvas();
        _Halfway.painted = 0;
        letters.paint(TestRecordingPaintingContext(canvas), Offset.zero);
        Iterable<Invocation> calls(Symbol name) => canvas.invocations
            .map((call) => call.invocation)
            .where((call) => call.memberName == name);
        for (final cut in calls(#clipRect)) {
          expect(cut.namedArguments[#clipOp], isNot(ClipOp.difference));
          expect(cut.namedArguments[#doAntiAlias], isFalse);
        }
        final stands = calls(#drawParagraph).length - _Halfway.painted;
        if (stands > most) most = stands;
      }
      // Above and below them, and round those on each line.
      final lines = (letters.size.height / 28).round();
      expect(most, inInclusiveRange(4, 3 * lines + 2));
      await t.pumpAndSettle();
      final last = await see(t), place = letters.localToGlobal(Offset.zero);
      final stood = [
        for (final line in letters.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: first.length),
        ))
          line.toRect().shift(place),
      ];
      expect(stood, isNotEmpty);
      for (final (i, frame) in frames.indexed) {
        for (final line in stood) {
          for (var y = line.top.ceil(); y < line.bottom.floor(); y++) {
            for (var x = line.left.ceil(); x < line.right.floor(); x++) {
              final p = Offset(x + .5, y + .5);
              if (frame.at(p) != last.at(p)) fail('frame $i, $p in $line');
            }
          }
        }
      }
      // They do come, not at once, and stand in the end as if they always had.
      expect(frames.first.changed(last), isNot(Rect.zero));
      expect(frames.last.changed(last, by: 0), Rect.zero);
    });
  }
}

// Shows words once they are half there.
class _Halfway extends RawArrivalPainter {
  const _Halfway();

  static var painted = 0;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    if (arrival.presence < .5) return;
    painted++;
    arrival.paint();
  }
}
