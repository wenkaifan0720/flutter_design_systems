// Left and Right in a field whose words run from right to left, or both ways.
// The places are those of a Mac's own text view (NSTextView, macOS 27.3): a
// letter at a time the caret goes by how the line is drawn.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _left = LogicalKeyboardKey.arrowLeft,
    _right = LogicalKeyboardKey.arrowRight;
const _ltr = TextDirection.ltr, _rtl = TextDirection.rtl;

enum _By { letter, word, line }

void main() {
  late TextEditingController text;
  setUp(() {
    text = TextEditingController();
    addTearDown(text.dispose);
  });

  Future<void> show(
    WidgetTester t,
    String words, {
    TextDirection direction = _rtl,
    int? maxLines = 1,
    double width = 600,
    String? suggestion,
    bool obscured = false,
  }) async {
    text.text = words;
    await t.pumpWidget(
      harness(
        textDirection: direction,
        Center(
          child: SizedBox(
            width: width,
            child: RawTextField(
              controller: text,
              autofocus: true,
              maxLines: maxLines,
              suggestion: suggestion,
              obscureText: obscured,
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

  Future<void> press(
    WidgetTester t,
    LogicalKeyboardKey key, {
    _By by = _By.letter,
    bool shift = false,
  }) async {
    final held = [
      if (shift) LogicalKeyboardKey.shiftLeft,
      if (by == _By.word)
        apple() ? LogicalKeyboardKey.altLeft : LogicalKeyboardKey.controlLeft,
      if (by == _By.line)
        apple() ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.altLeft,
    ];
    for (final key in held) {
      await t.sendKeyDownEvent(key);
    }
    await t.sendKeyEvent(key);
    for (final key in held.reversed) {
      await t.sendKeyUpEvent(key);
    }
    await t.pump();
  }

  // The places a key goes to, until it stays.
  Future<List<int>> walk(
    WidgetTester t,
    LogicalKeyboardKey key, {
    required int from,
    _By by = _By.letter,
  }) async {
    text.selection = TextSelection.collapsed(offset: from);
    await t.pump();
    final places = [from];
    for (var i = 0; i < text.text.length + 3; i++) {
      await press(t, key, by: by);
      expect(text.selection.isCollapsed, isTrue);
      if (text.selection.extentOffset == places.last) break;
      places.add(text.selection.extentOffset);
    }
    return places;
  }

  // Where the caret is seen.
  double seen(WidgetTester t) => t
      .state<EditableTextState>(find.byType(EditableText))
      .renderEditable
      .getLocalRectForCaret(text.selection.extent)
      .left;

  const arabic = 'مرحبا يا سام',
      number = 'عام 2027 جديد',
      latinIn = 'افتح Stint الآن',
      arabicIn = 'open مرحبا now';
  List<int> upTo(int n) => [for (var i = 0; i <= n; i++) i];
  List<int> back(List<int> places) => places.reversed.toList();

  for (final (name, direction, words, left, right, wordLeft, wordRight) in [
    (
      'Arabic',
      _rtl,
      arabic,
      upTo(12),
      back(upTo(12)),
      [0, 5, 8, 12],
      [12, 9, 6, 0],
    ),
    (
      'Arabic with a number',
      _rtl,
      number,
      [0, 1, 2, 3, 4, 7, 6, 5, 8, 9, 10, 11, 12, 13],
      [13, 12, 11, 10, 9, 8, 5, 6, 7, 4, 3, 2, 1, 0],
      [0, 3, 8, 13],
      [13, 9, 4, 0],
    ),
    (
      'Arabic with a Latin word',
      _rtl,
      latinIn,
      [0, 1, 2, 3, 4, 5, 9, 8, 7, 6, 10, 11, 12, 13, 14, 15],
      [15, 14, 13, 12, 11, 10, 6, 7, 8, 9, 5, 4, 3, 2, 1, 0],
      [0, 4, 10, 15],
      [15, 11, 5, 0],
    ),
    (
      'Latin with an Arabic word',
      _ltr,
      arabicIn,
      [14, 13, 12, 11, 10, 6, 7, 8, 9, 5, 4, 3, 2, 1, 0],
      [0, 1, 2, 3, 4, 5, 9, 8, 7, 6, 10, 11, 12, 13, 14],
      [14, 11, 5, 0],
      [0, 4, 10, 14],
    ),
    // A Mac goes to 0 here. It draws the caret at the number's other side then,
    // so it stays where it is seen.
    (
      'Arabic after a number',
      _rtl,
      '2027 عام',
      [0, 5, 6, 7, 8],
      [8, 7, 6, 5, 4, 1, 2, 3, 4],
      [0, 8],
      [8, 5, 4],
    ),
    // Against the paragraph, all one way: as the letters run.
    (
      'a mail address in an Arabic field',
      _rtl,
      'sam open',
      back(upTo(8)),
      upTo(8),
      [8, 4, 0],
      [0, 3, 8],
    ),
    (
      'Arabic in a field from left to right',
      _ltr,
      arabic,
      upTo(12),
      back(upTo(12)),
      [0, 5, 8, 12],
      [12, 9, 6, 0],
    ),
    ('Hebrew', _rtl, 'שלום עולם', upTo(9), back(upTo(9)), [0, 4, 9], [9, 5, 0]),
    ('Latin', _ltr, 'open now', back(upTo(8)), upTo(8), [8, 5, 0], [0, 4, 8]),
  ]) {
    testWidgets(
      '$name: Left and Right go the way they point',
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.iOS,
      }),
      (t) async {
        await show(t, words, direction: direction);
        expect(await walk(t, _left, from: left.first), left, reason: 'Left');
        expect(
          await walk(t, _right, from: right.first),
          right,
          reason: 'Right',
        );
        expect(
          await walk(t, _left, from: wordLeft.first, by: _By.word),
          wordLeft,
          reason: 'a word to the left',
        );
        expect(
          await walk(t, _right, from: wordRight.first, by: _By.word),
          wordRight,
          reason: 'a word to the right',
        );
      },
    );
  }

  testWidgets(
    'with Shift the arrows take the end of the chosen words along',
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
    (t) async {
      for (final (words, direction, from, key, by, ends) in [
        (arabic, _rtl, 6, _left, _By.letter, [7, 8, 9]),
        (arabic, _rtl, 6, _right, _By.letter, [5, 4, 3]),
        (arabic, _rtl, 6, _left, _By.word, [8, 12]),
        (arabic, _rtl, 6, _left, _By.line, [12]),
        (arabic, _rtl, 6, _right, _By.line, [0]),
        // Inside the number as the digits run, and on past it.
        (number, _rtl, 6, _left, _By.letter, [5, 4, 9, 10]),
        (number, _rtl, 6, _right, _By.letter, [7, 8, 3, 2]),
        (number, _rtl, 6, _left, _By.word, [4, 13]),
        (number, _rtl, 6, _left, _By.line, [13]),
        (latinIn, _rtl, 7, _left, _By.word, [5, 15]),
        (arabicIn, _ltr, 7, _left, _By.letter, [8, 9, 10, 4]),
        (arabicIn, _ltr, 7, _left, _By.word, [10, 0]),
        (arabicIn, _ltr, 7, _left, _By.line, [0]),
      ]) {
        await show(t, words, direction: direction);
        text.selection = TextSelection.collapsed(offset: from);
        await t.pump();
        final places = <int>[];
        for (var i = 0; i < ends.length; i++) {
          await press(t, key, by: by, shift: true);
          expect(text.selection.baseOffset, from);
          places.add(text.selection.extentOffset);
        }
        expect(places, ends, reason: '$words, ${key.keyLabel}, $by');
      }
    },
  );

  testWidgets('beside a number Shift chooses the letter on its side', (
    t,
  ) async {
    await show(t, number);
    // The caret stands at the number's left side, the text's places 4 and 8.
    for (final (key, chosen) in [
      (_right, const TextRange(start: 4, end: 5)),
      (_left, const TextRange(start: 8, end: 9)),
    ]) {
      text.selection = const TextSelection.collapsed(offset: 8);
      await t.pump();
      await press(t, key, shift: true);
      expect(
        TextRange(start: text.selection.start, end: text.selection.end),
        chosen,
        reason: key.keyLabel,
      );
    }
  });

  testWidgets('Shift with one arrow and then the other comes back', (t) async {
    await show(t, number);
    for (final from in [3, 4, 6, 8, 9]) {
      for (final (there, back) in [(_left, _right), (_right, _left)]) {
        text.selection = TextSelection.collapsed(offset: from);
        await t.pump();
        for (final key in [there, there, there, back, back, back]) {
          await press(t, key, shift: true);
        }
        expect(
          text.selection,
          TextSelection.collapsed(offset: from),
          reason: '$from, ${there.keyLabel}',
        );
      }
    }
  });

  testWidgets('an arrow goes to its side of the chosen words', (t) async {
    for (final (words, direction, left, right) in [
      (arabic, _rtl, 5, 2),
      (number, _rtl, 8, 2),
      (latinIn, _rtl, 5, 2),
      (arabicIn, _ltr, 2, 5),
      (arabic, _ltr, 5, 2),
      ('sam open', _rtl, 2, 5),
    ]) {
      await show(t, words, direction: direction);
      for (final (key, place) in [(_left, left), (_right, right)]) {
        text.selection = const TextSelection(baseOffset: 2, extentOffset: 5);
        await t.pump();
        await press(t, key);
        expect(
          text.selection,
          isA<TextSelection>()
              .having((s) => s.isCollapsed, 'collapsed', isTrue)
              .having((s) => s.extentOffset, 'place', place),
          reason: '$words, $direction, ${key.keyLabel}',
        );
      }
    }
  });

  testWidgets(
    'the key for the end of a line goes to the end on its side',
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
    (t) async {
      for (final (words, direction, from, left, right) in [
        (arabic, _rtl, 6, 12, 0),
        (number, _rtl, 6, 13, 0),
        (arabicIn, _ltr, 7, 0, 14),
        (arabic, _ltr, 6, 12, 0),
        ('sam open', _rtl, 4, 0, 8),
        ('sam open.', _rtl, 4, 9, 8),
      ]) {
        await show(t, words, direction: direction);
        for (final (key, place) in [(_left, left), (_right, right)]) {
          text.selection = TextSelection.collapsed(offset: from);
          await t.pump();
          final before = seen(t);
          await press(t, key, by: _By.line);
          expect(
            text.selection.extentOffset,
            place,
            reason: '$words, $direction, ${key.keyLabel}',
          );
          expect(
            seen(t) - before,
            key == _left ? lessThan(0) : greaterThan(0),
            reason: '$words, $direction, ${key.keyLabel}',
          );
        }
      }
    },
  );

  testWidgets('the caret is never seen going the other way', (t) async {
    for (final (words, direction) in [
      (arabic, _rtl),
      (number, _rtl),
      (latinIn, _rtl),
      ('2027 عام', _rtl),
      ('عام 2027', _rtl),
      ('sam open', _rtl),
      ('sam open.', _rtl),
      ('sam@open.org ', _rtl),
      ('+49 170 1234', _rtl),
      (arabicIn, _ltr),
      (arabic, _ltr),
      ('open مرحبا 2027 now', _ltr),
      ('مرحبا 2027 open', _ltr),
      ('مُحَمَّد 👩‍👩‍👧 لا', _rtl),
    ]) {
      await show(t, words, direction: direction);
      for (final by in [_By.letter, _By.word]) {
        for (final key in [_left, _right]) {
          // From the far side, and back over the whole line.
          text.selection = const TextSelection.collapsed(offset: 0);
          await t.pump();
          for (var i = 0; i < words.length + 2; i++) {
            await press(t, key == _left ? _right : _left);
          }
          final first = seen(t);
          var last = first, moves = 0;
          for (var i = 0; i < words.length + 2; i++) {
            await press(t, key, by: by);
            if (seen(t) != last) moves++;
            expect(
              (seen(t) - last) * (key == _left ? -1 : 1),
              greaterThanOrEqualTo(0),
              reason: '$words, $direction, ${key.keyLabel}, $i',
            );
            last = seen(t);
          }
          expect((last - first).abs(), greaterThan(90), reason: words);
          if (by == _By.letter) {
            expect(
              moves,
              words.characters.length,
              reason: '$words, $direction, ${key.keyLabel}',
            );
          }
        }
      }
    }
  });

  testWidgets('from one line into the next and back', (t) async {
    // Three words wide, so that it goes on by itself, and a line break.
    const words = 'عام 2027 جديد Stint الآن\nمرحبا';
    await show(t, words, maxLines: null, width: 150);
    final lines = <double>{};
    Offset caret() => t
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable
        .getLocalRectForCaret(text.selection.extent)
        .topLeft;
    for (final (key, start, onwards) in [
      (_left, 0, true),
      (_right, words.length, false),
    ]) {
      text.selection = TextSelection.collapsed(offset: start);
      await t.pump();
      var last = caret();
      final places = {start};
      for (var i = 0; i < words.length + 4; i++) {
        final before = text.selection.extentOffset;
        await press(t, key);
        final now = caret();
        lines.add(now.dy);
        places.add(text.selection.extentOffset);
        final stays = text.selection.extentOffset == before;
        if (!stays && (now.dy - last.dy).abs() < 1) {
          expect(now.dx, onwards ? lessThan(last.dx) : greaterThan(last.dx));
        } else if (!stays) {
          expect(now.dy, onwards ? greaterThan(last.dy) : lessThan(last.dy));
        }
        last = now;
      }
      expect(lines.length, greaterThan(2), reason: 'it has several lines');
      expect(places, hasLength(words.length + 1), reason: key.keyLabel);
      expect(text.selection.extentOffset, onwards ? words.length : 0);
    }
  });

  testWidgets(
    'Control B and Control F go back and on, as on a Mac',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async {
      await show(t, arabic);
      text.selection = const TextSelection.collapsed(offset: 6);
      await t.pump();
      void back({required bool on}) => Actions.invoke(
        (t.state(
          find.byType(EditableText),
        ) as EditableTextState).widget.focusNode.context!,
        ExtendSelectionByCharacterIntent(forward: on, collapseSelection: true),
      );
      back(on: false);
      expect(text.selection.extentOffset, 5);
      back(on: true);
      back(on: true);
      expect(text.selection.extentOffset, 7);
    },
  );

  testWidgets('in an endless line they go the way of the paragraph', (t) async {
    await show(t, List.filled(100, number).join(' '));
    text.selection = const TextSelection.collapsed(offset: 700);
    await t.pump();
    await press(t, _left);
    expect(text.selection.extentOffset, 701);
    await press(t, _right);
    await press(t, _right);
    expect(text.selection.extentOffset, 699);
  });

  testWidgets('a password in an Arabic field gives nothing away', (t) async {
    await show(t, 'سر2027abc', obscured: true);
    text.selection = const TextSelection.collapsed(offset: 4);
    await t.pump();
    await press(t, _left);
    expect(text.selection.extentOffset, 5);
    await press(t, _left, by: _By.word);
    expect(text.selection.extentOffset, 9);
    await press(t, _right, by: _By.word);
    expect(text.selection.extentOffset, 0);
  });

  testWidgets(
    'the keys don\'t go on into suggested words, and do go back',
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
    (t) async {
      await show(t, 'مرحبا يا', suggestion: ' سام');
      text.selection = const TextSelection.collapsed(offset: 8);
      await t.pump();
      await press(t, _left, by: _By.line);
      expect(text.selection.extentOffset, 8);
      await press(t, _right, by: _By.word);
      expect(text.selection.extentOffset, 6);
      expect(text.text, 'مرحبا يا');
    },
  );
}
