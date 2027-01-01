import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Words pulled past the edge of their field, as iOS 27.2 goes on with them.
void main() {
  final touch = const TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final lines = [for (var i = 0; i < 200; i++) 'Line $i of it'].join('\n');
  final line = [for (var i = 0; i < 100; i++) 'word$i'].join(' ');
  late TextEditingController words;
  late int pointer;
  setUp(() => pointer = 0);

  RenderEditable box(WidgetTester t) =>
      t.state<EditableTextState>(find.byType(EditableText)).renderEditable;
  double at(WidgetTester t) => (box(t).offset as ScrollPosition).pixels;
  Rect caret(WidgetTester t, int offset) {
    final field = box(t),
        place = field.getLocalRectForCaret(TextPosition(offset: offset));
    return field.localToGlobal(place.topLeft) & place.size;
  }

  // A field with the keyboard, its words marked from [from] to [to].
  Future<void> show(
    WidgetTester t,
    String text, {
    required int from,
    required int to,
    int? maxLines = 5,
    double by = 0,
  }) async {
    words = TextEditingController(text: text);
    addTearDown(words.dispose);
    final field = Center(
      child: SizedBox(
        width: 300,
        child: GlassTextField(controller: words, maxLines: maxLines),
      ),
    );
    await t.pumpWidget(GlassApp(home: field));
    await t.tapAt(
      t.getTopLeft(find.byType(EditableText)) + const Offset(20, 10),
      pointer: ++pointer,
    );
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    // By a finger, so that the knobs are there.
    if (by != 0) {
      await t.drag(
        find.byType(EditableText),
        Offset(0, -by),
        pointer: ++pointer,
      );
      await t.pumpAndSettle();
    }
    if (from == to) return;
    for (var tap = 0; tap < 2; tap++) {
      await t.tapAt(
        Offset.lerp(caret(t, from).center, caret(t, to).center, .5)!,
        pointer: ++pointer,
      );
      await t.pump(const Duration(milliseconds: 60));
    }
    await t.pumpAndSettle();
    expect((words.selection.start, words.selection.end), (from, to));
  }

  Future<TestGesture> pull(
    WidgetTester t,
    Offset from,
    Offset to, {
    Duration rest = const Duration(milliseconds: 30),
  }) async {
    final finger = await t.startGesture(from, pointer: ++pointer);
    await t.pump(rest);
    for (var i = 1; i <= 10; i++) {
      await finger.moveTo(Offset.lerp(from, to, i / 10)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  Future<void> hold(
    WidgetTester t,
    double seconds, {
    Future<void> Function()? each,
  }) async {
    for (var i = 0; i < seconds * 50; i++) {
      await t.pump(const Duration(milliseconds: 20));
      await each?.call();
    }
    await t.pump();
  }

  double gone(double seconds) =>
      180 / 1.1 * (math.exp(1.1 * (seconds - .12)) - 1);

  for (final trembles in [false, true]) {
    testWidgets(
      'a knob held past the foot goes on through the text${trembles ? ', no faster as the finger trembles' : ''}',
      (t) async {
        await show(t, lines, from: 0, to: 4);
        final field = t.getRect(find.byType(EditableText)),
            from = caret(t, 4).bottomCenter + const Offset(0, 6);
        final finger = await pull(t, from, Offset(from.dx, field.bottom + 40));
        final start = at(t);
        var side = 1.0;
        await hold(
          t,
          1.5,
          each: trembles ? () => finger.moveBy(Offset(side = -side, 0)) : null,
        );
        expect(at(t) - start, inInclusiveRange(gone(1.4), gone(1.62)));
        expect(words.selection.start, 0);
        expect(
          field.inflate(1).contains(caret(t, words.selection.end).center),
          isTrue,
          reason: 'the end that is pulled is in sight',
        );
        expect(words.selection.end, greaterThan(200));
        // Back in the field it rests.
        await finger.moveTo(field.center);
        await t.pump();
        final there = at(t);
        await hold(t, .5);
        expect(at(t), there);
        await finger.up();
        await t.pumpAndSettle();
        expect(at(t), there);
        expect(words.selection.start, 0);
      },
      variant: touch,
    );
  }

  testWidgets(
    'a knob held past the top goes back to the start, and stops there',
    (t) async {
      final word = lines.indexOf('Line 27');
      await show(t, lines, from: word, to: word + 4, by: 551);
      final field = t.getRect(find.byType(EditableText)),
          from = caret(t, word).topCenter - const Offset(0, 6);
      final was = at(t);
      expect(was, greaterThan(200));
      final finger = await pull(
        t,
        from,
        Offset(field.left + 4, field.top - 30),
      );
      await hold(t, 1);
      expect(at(t), lessThan(was - 100));
      expect(words.selection.end, word + 4);
      await hold(t, 2);
      expect(at(t), 0);
      expect((words.selection.start, words.selection.end), (0, word + 4));
      await finger.up();
      await t.pumpAndSettle();
    },
    variant: touch,
  );

  testWidgets('the cursor held and pulled past the foot goes on as well', (
    t,
  ) async {
    await show(t, lines, from: 4, to: 4);
    final field = t.getRect(find.byType(EditableText));
    final finger = await pull(
      t,
      field.center,
      Offset(field.center.dx, field.bottom + 20),
      rest: const Duration(milliseconds: 600),
    );
    final start = at(t);
    await hold(t, 1);
    expect(at(t) - start, inInclusiveRange(gone(.9), gone(1.12)));
    expect(words.selection.isCollapsed, isTrue);
    expect(
      field.inflate(1).contains(caret(t, words.selection.end).center),
      isTrue,
    );
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);

  testWidgets('one line goes on by a letter in .075 s', (t) async {
    await show(t, line, from: 0, to: 5, maxLines: 1);
    final field = t.getRect(find.byType(EditableText)),
        from = caret(t, 5).bottomCenter + const Offset(0, 6);
    final finger = await pull(t, from, Offset(field.right + 30, from.dy));
    final start = at(t), marked = words.selection.end;
    await hold(t, 1.5);
    expect(at(t) - start, closeTo(1.5 * 136, 8));
    expect(words.selection.end - marked, greaterThan(8));
    expect(words.selection.start, 0);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: touch);

  testWidgets('a finger that scrolls the text leaves what is marked', (
    t,
  ) async {
    await show(t, lines, from: 0, to: 4);
    final field = t.getRect(find.byType(EditableText));
    final finger = await pull(
      t,
      field.bottomCenter - const Offset(0, 10),
      Offset(field.center.dx, field.top - 60),
    );
    final there = at(t);
    expect(there, greaterThan(60));
    await hold(t, .5);
    expect(at(t), there);
    expect((words.selection.start, words.selection.end), (0, 4));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: ios);
}
