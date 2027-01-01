import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A mouse that marks words in a field and rests past its edge: the field scrolls on, and marks what comes. As fast as on a Mac, where a text view
// goes as far as the mouse is past its edge ten times a second.
void main() {
  late TextEditingController words;
  late ScrollController scroll;
  setUp(() {
    words = TextEditingController(
      text: [for (var i = 0; i < 200; i++) 'line $i'].join('\n'),
    );
    scroll = ScrollController();
  });
  tearDown(() {
    words.dispose();
    scroll.dispose();
  });

  const desks = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.iOS,
  });

  // A field of 300 by 100, 100 from the top and the left.
  Future<Rect> pump(WidgetTester t, {int? lines}) async {
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) => Overlay.wrap(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(100),
              child: SizedBox(
                width: 300,
                height: lines == 1 ? null : 100,
                child: RawTextField(
                  controller: words,
                  scrollController: scroll,
                  maxLines: lines,
                  expands: lines == null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return t.getRect(find.byType(EditableText));
  }

  // A mouse pressed at [from], pulled to [to] in some steps.
  Future<TestGesture> pull(WidgetTester t, Offset from, Offset to) async {
    final mouse = await t.startGesture(from, kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 4; i++) {
      await mouse.moveTo(Offset.lerp(from, to, i / 4)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    return mouse;
  }

  Future<void> rest(WidgetTester t, int milliseconds) async {
    for (var i = 0; i < milliseconds ~/ 10; i++) {
      await t.pump(const Duration(milliseconds: 10));
    }
  }

  for (final (past, most) in [(20.0, 200.0), (60.0, 600.0)]) {
    testWidgets('goes on at $most a second, $past past its foot', (t) async {
      final box = await pump(t);
      final mouse = await pull(
        t,
        box.topLeft + const Offset(30, 20),
        box.bottomLeft + Offset(30, past),
      );
      await rest(t, 200);
      final was = scroll.offset, marked = words.selection.extentOffset;
      await rest(t, 500);
      expect(scroll.offset - was, moreOrLessEquals(most / 2, epsilon: 16));
      expect(words.selection.extentOffset, greaterThan(marked));
      await mouse.up();
      await t.pump();
      final end = scroll.offset;
      await rest(t, 400);
      expect(scroll.offset, moreOrLessEquals(end, epsilon: 16));
      expect(words.selection.baseOffset, lessThan(10));
    }, variant: desks);
  }

  testWidgets('goes back past its top, to the start of the words', (t) async {
    final box = await pump(t);
    scroll.jumpTo(300);
    await t.pump();
    final mouse = await pull(
      t,
      box.topLeft + const Offset(30, 60),
      box.topLeft + const Offset(1, -50),
    );
    await rest(t, 300);
    expect(scroll.offset, inExclusiveRange(0, 260));
    await rest(t, 700);
    expect(scroll.offset, 0);
    expect(words.selection.extentOffset, 0);
    await mouse.up();
    await t.pumpAndSettle();
  }, variant: desks);

  testWidgets('marks the last words as it comes to their end', (t) async {
    final box = await pump(t);
    scroll.jumpTo(scroll.position.maxScrollExtent - 60);
    await t.pump();
    final mouse = await pull(
      t,
      box.topLeft + const Offset(30, 20),
      box.bottomRight + const Offset(-10, 40),
    );
    await rest(t, 600);
    expect(scroll.offset, scroll.position.maxScrollExtent);
    expect(words.selection.extentOffset, words.text.length);
    await mouse.up();
    await t.pumpAndSettle();
  }, variant: desks);

  testWidgets('rests while the mouse is inside, and as it comes back', (
    t,
  ) async {
    final box = await pump(t);
    final mouse = await pull(
      t,
      box.topLeft + const Offset(30, 20),
      box.bottomLeft + const Offset(30, -12),
    );
    await rest(t, 400);
    final was = scroll.offset;
    await rest(t, 400);
    expect(scroll.offset, was);
    await mouse.moveTo(box.bottomLeft + const Offset(30, 30));
    await rest(t, 300);
    expect(scroll.offset, greaterThan(was + 40));
    await mouse.moveTo(box.center);
    await rest(t, 200);
    final back = scroll.offset;
    await rest(t, 400);
    expect(scroll.offset, back);
    await mouse.up();
    await t.pumpAndSettle();
  }, variant: desks);

  testWidgets('rests once the press is taken from it', (t) async {
    final box = await pump(t);
    final mouse = await pull(
      t,
      box.topLeft + const Offset(30, 20),
      box.bottomLeft + const Offset(30, 40),
    );
    await rest(t, 200);
    await mouse.cancel();
    await t.pump();
    final end = scroll.offset;
    await rest(t, 400);
    expect(scroll.offset, moreOrLessEquals(end, epsilon: 16));
  }, variant: desks);

  testWidgets('a finger that moves the caret does not scroll it on', (t) async {
    final box = await pump(t);
    await t.tapAt(box.topLeft + const Offset(30, 20));
    await t.pump(const Duration(milliseconds: 500));
    final finger = await t.startGesture(box.topLeft + const Offset(30, 20));
    await t.pump(const Duration(milliseconds: 600));
    await finger.moveTo(box.bottomLeft + const Offset(30, 8));
    await rest(t, 400);
    final was = scroll.offset;
    await rest(t, 400);
    expect(scroll.offset, was);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('goes sideways in a field of one line', (t) async {
    words.text = [for (var i = 0; i < 200; i++) 'word $i'].join(' ');
    final box = await pump(t, lines: 1);
    final mouse = await pull(
      t,
      box.centerLeft + const Offset(30, 0),
      box.centerRight + const Offset(40, 0),
    );
    await rest(t, 200);
    final was = scroll.offset;
    await rest(t, 500);
    expect(scroll.offset - was, moreOrLessEquals(200, epsilon: 16));
    await mouse.up();
    await t.pumpAndSettle();
  }, variant: desks);

  testWidgets('with a double click it goes on by whole words', (t) async {
    final box = await pump(t);
    final at = box.topLeft + const Offset(16, 20);
    await t.tapAt(at, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 60));
    final mouse = await pull(t, at, box.bottomLeft + const Offset(16, 30));
    await rest(t, 200);
    final was = scroll.offset;
    await rest(t, 500);
    expect(scroll.offset - was, moreOrLessEquals(150, epsilon: 16));
    final chosen = words.selection.textInside(words.text);
    expect(chosen, startsWith('line'));
    expect(chosen, anyOf(endsWith('line'), matches(RegExp(r'\d$'))));
    await mouse.up();
    await t.pumpAndSettle();
  }, variant: desks);
}
