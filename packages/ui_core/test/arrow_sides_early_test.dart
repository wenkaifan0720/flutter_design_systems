// An arrow key that comes before the next picture: right after a paste, or from
// someone who types fast. The field holds words then that aren't drawn yet.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _left = LogicalKeyboardKey.arrowLeft,
    _right = LogicalKeyboardKey.arrowRight;
const _ltr = TextDirection.ltr, _rtl = TextDirection.rtl;

void main() {
  late TextEditingController text;
  setUp(() {
    text = TextEditingController();
    addTearDown(text.dispose);
  });

  Future<void> show(
    WidgetTester t, {
    required TextDirection direction,
    bool obscured = false,
    String? suggestion,
    bool bare = false,
  }) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await t.pumpWidget(
      harness(
        textDirection: direction,
        Center(
          child: SizedBox(
            width: 400,
            child: bare
                ? EditableText(
                    controller: text,
                    focusNode: node,
                    autofocus: true,
                    obscureText: obscured,
                    style: const TextStyle(fontSize: 14),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF000000),
                  )
                : RawTextField(
                    controller: text,
                    autofocus: true,
                    obscureText: obscured,
                    suggestion: suggestion,
                  ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  bool apple() =>
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;

  // No picture comes after it.
  Future<void> press(
    WidgetTester t,
    LogicalKeyboardKey key, {
    bool byWord = false,
    bool shift = false,
  }) async {
    final held = [
      if (shift) LogicalKeyboardKey.shiftLeft,
      if (byWord)
        apple() ? LogicalKeyboardKey.altLeft : LogicalKeyboardKey.controlLeft,
    ];
    for (final key in held) {
      await t.sendKeyDownEvent(key);
    }
    await t.sendKeyEvent(key);
    for (final key in held.reversed) {
      await t.sendKeyUpEvent(key);
    }
  }

  Future<void> type(WidgetTester t, String words) =>
      t.enterText(find.byType(EditableText), words);

  for (final (name, direction, words, towardsStart) in [
    ('Latin words', _ltr, 'open now', _left),
    ('Arabic words', _rtl, 'افتح الآن', _right),
    ('Arabic in an English field', _ltr, 'افتح الآن', _left),
    ('a number in an Arabic field', _rtl, '2027 20', _right),
  ]) {
    testWidgets(
      '$name: an arrow right after they are typed goes a letter on, twice too',
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }),
      (t) async {
        await show(t, direction: direction);
        await type(t, words);
        final end = words.length;
        await press(t, towardsStart);
        expect(text.selection, TextSelection.collapsed(offset: end - 1));
        await press(t, towardsStart);
        expect(text.selection, TextSelection.collapsed(offset: end - 2));
        await press(t, towardsStart, shift: true);
        expect(text.selection.baseOffset, end - 2);
        expect(text.selection.extentOffset, end - 3);
        expect(text.text, words);
        await t.pump();
        expect(text.selection.extentOffset, end - 3);
      },
    );

    testWidgets(
      '$name: a word jump, Home and End right after them do what they do in a '
      'plain field',
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }),
      (t) async {
        final went = <bool, List<TextSelection>>{};
        for (final bare in [true, false]) {
          final places = went[bare] = [];
          for (final (key, byWord) in [
            (towardsStart, true),
            (LogicalKeyboardKey.home, false),
            (LogicalKeyboardKey.end, false),
          ]) {
            await t.pumpWidget(const SizedBox());
            text.value = TextEditingValue.empty;
            await show(t, direction: direction, bare: bare);
            await type(t, words);
            // A plain field goes back and on for Left and Right: where the line
            // runs from right to left that is the other key.
            final back = byWord && bare ? _left : key;
            await press(t, back, byWord: byWord);
            places.add(text.selection);
            await t.pump();
            expect(text.selection, places.last);
          }
        }
        expect(went[false], went[true]);
      },
    );

    testWidgets('$name: after the text got shorter', (t) async {
      await show(t, direction: direction);
      await type(t, '$words $words');
      await t.pump();
      await type(t, words.substring(0, 3));
      await press(t, towardsStart);
      expect(text.selection, const TextSelection.collapsed(offset: 2));
      await type(t, '');
      await press(t, towardsStart);
      expect(text.selection, const TextSelection.collapsed(offset: 0));
    });

    testWidgets('$name: in a password', (t) async {
      await show(t, direction: direction, obscured: true);
      await type(t, words);
      await press(t, towardsStart);
      expect(text.selection.extentOffset, words.length - 1);
      await t.pump();
      await press(t, towardsStart);
      expect(text.selection.extentOffset, words.length - 2);
    });
  }

  testWidgets('once it is drawn the caret goes by the line again', (t) async {
    await show(t, direction: _rtl);
    await type(t, 'عام 2027');
    await press(t, _right);
    expect(text.selection.extentOffset, 7);
    await t.pump();
    // A number runs from left to right: on the right of its last figure stands
    // the word before it.
    await press(t, _right);
    expect(text.selection.extentOffset, 4);
  });

  testWidgets('before suggested words', (t) async {
    await show(t, direction: _rtl, suggestion: 'افتح الآن');
    await type(t, 'افتح');
    await press(t, _right);
    expect(text.selection, const TextSelection.collapsed(offset: 3));
    await t.pump();
    await type(t, 'افتح');
    await press(t, _left, byWord: true);
    expect(t.takeException(), isNull);
  });
}
