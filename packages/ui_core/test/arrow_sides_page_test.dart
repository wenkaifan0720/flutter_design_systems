// Left and Right in a browser, which moves the caret itself in a text box whose
// lines run from left to right: from the start of an Arabic text Left went
// nowhere. Run with
// `flutter test --platform chrome test/arrow_sides_page_test.dart`; the Dart VM
// has no browser and skips it.
@TestOn('browser')
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _left = LogicalKeyboardKey.arrowLeft,
    _right = LogicalKeyboardKey.arrowRight;

void main() {
  testWidgets('the arrows go the way they point in Arabic', (t) async {
    final text = TextEditingController(text: 'عام 2027 جديد');
    addTearDown(text.dispose);
    await t.pumpWidget(
      harness(
        textDirection: TextDirection.rtl,
        Center(
          child: SizedBox(
            width: 600,
            child: RawTextField(controller: text, autofocus: true),
          ),
        ),
      ),
    );
    await t.pump();
    for (final (key, places) in [
      (_left, [0, 1, 2, 3, 4, 7, 6, 5, 8, 9, 10, 11, 12, 13, 13]),
      (_right, [13, 12, 11, 10, 9, 8, 5, 6, 7, 4, 3, 2, 1, 0, 0]),
    ]) {
      text.selection = TextSelection.collapsed(offset: places.first);
      await t.pump();
      final went = [places.first];
      while (went.length < places.length) {
        expect(await t.sendKeyEvent(key), isTrue, reason: 'the browser too');
        await t.pump();
        went.add(text.selection.extentOffset);
      }
      expect(went, places, reason: key.keyLabel);
    }
  });

  testWidgets('right after the words were typed', (t) async {
    for (final direction in TextDirection.values) {
      final text = TextEditingController();
      addTearDown(text.dispose);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        harness(
          textDirection: direction,
          Center(child: RawTextField(controller: text, autofocus: true)),
        ),
      );
      await t.pump();
      for (final (words, takes) in [
        ('عام جديد', true),
        ('open now', direction == TextDirection.rtl),
      ]) {
        await t.enterText(find.byType(EditableText), words);
        final back = direction == TextDirection.rtl ? _right : _left;
        expect(await t.sendKeyEvent(back), takes, reason: '$direction $words');
        expect(
          text.selection.extentOffset,
          takes ? words.length - 1 : words.length,
        );
        await t.pump();
      }
    }
  });

  testWidgets('from one wrapped line into the next', (t) async {
    final text = TextEditingController(
      text: List.filled(6, 'عام 2027 جديد').join(' '),
    );
    addTearDown(text.dispose);
    await t.pumpWidget(
      harness(
        textDirection: TextDirection.rtl,
        Center(
          child: SizedBox(
            width: 220,
            child: RawTextField(
              controller: text,
              autofocus: true,
              maxLines: null,
            ),
          ),
        ),
      ),
    );
    await t.pump();
    text.selection = const TextSelection.collapsed(offset: 0);
    await t.pump();
    final places = {0};
    for (var i = 0; i < text.text.length; i++) {
      await t.sendKeyEvent(_left);
      await t.pump();
      places.add(text.selection.extentOffset);
    }
    expect(places, hasLength(text.text.length + 1));
    expect(text.selection.extentOffset, text.text.length);
  });

  testWidgets('Latin words stay with the browser', (t) async {
    final text = TextEditingController(text: 'open now');
    addTearDown(text.dispose);
    await t.pumpWidget(
      harness(Center(child: RawTextField(controller: text, autofocus: true))),
    );
    await t.pump();
    text.selection = const TextSelection.collapsed(offset: 3);
    await t.pump();
    expect(await t.sendKeyEvent(_left), isFalse);
    expect(text.selection.extentOffset, 3);
    // Flutter moves the end of the selection as well, and in Firefox nothing was
    // selected.
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (final key in [
      _left,
      _right,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.home,
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.pageUp,
      LogicalKeyboardKey.pageDown,
    ]) {
      expect(await t.sendKeyEvent(key), isFalse, reason: key.keyLabel);
      expect(text.selection, const TextSelection.collapsed(offset: 3));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  });

  testWidgets('what stands round the field hears of a key first', (t) async {
    final text = TextEditingController(text: 'سام');
    addTearDown(text.dispose);
    final heard = <LogicalKeyboardKey>[];
    await t.pumpWidget(
      harness(
        textDirection: TextDirection.rtl,
        Focus(
          onKeyEvent: (_, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            heard.add(event.logicalKey);
            return text.selection.extentOffset == 0 &&
                    event.logicalKey == _right
                ? KeyEventResult.handled
                : KeyEventResult.ignored;
          },
          child: Center(child: RawTextField(controller: text, autofocus: true)),
        ),
      ),
    );
    await t.pump();
    text.selection = const TextSelection.collapsed(offset: 0);
    await t.pump();
    await t.sendKeyEvent(_right);
    await t.sendKeyEvent(_left);
    await t.pump();
    expect(heard, [_right, _left], reason: 'each once');
    expect(text.selection.extentOffset, 1);
  });
}
