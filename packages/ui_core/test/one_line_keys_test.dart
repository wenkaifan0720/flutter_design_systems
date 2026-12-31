// Up, Down, Page Up and Page Down in a text field with one line. Flutter's own
// field throws at them in a debug build where the text doesn't begin at the
// left edge.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late TextEditingController text;
  setUp(() {
    text = TextEditingController();
    addTearDown(text.dispose);
  });

  Future<void> show(
    WidgetTester tester, {
    TextAlign align = TextAlign.start,
    TextDirection direction = TextDirection.ltr,
    int? maxLines = 1,
    String? suggestion,
  }) async {
    await tester.pumpWidget(
      harness(
        textDirection: direction,
        Center(
          child: SizedBox(
            width: 300,
            child: RawTextField(
              controller: text,
              autofocus: true,
              textAlign: align,
              maxLines: maxLines,
              suggestion: suggestion,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool shift = false,
  }) async {
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    expect(tester.takeException(), isNull, reason: key.keyLabel);
  }

  for (final (name, align, direction, words) in [
    ('at the start', TextAlign.start, TextDirection.ltr, 'Lisbon'),
    ('centred', TextAlign.center, TextDirection.ltr, 'Lisbon'),
    ('at the end', TextAlign.end, TextDirection.ltr, 'Lisbon'),
    ('right to left', TextAlign.start, TextDirection.rtl, 'שלום'),
  ]) {
    testWidgets(
      'a text $name: Up goes to its start, Down to its end',
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }),
      (tester) async {
        await show(tester, align: align, direction: direction);
        text.value = TextEditingValue(
          text: words,
          selection: const TextSelection.collapsed(offset: 2),
        );
        await tester.pump();

        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(text.selection, TextSelection.collapsed(offset: words.length));
        await press(tester, LogicalKeyboardKey.arrowUp);
        expect(text.selection, const TextSelection.collapsed(offset: 0));

        text.selection = const TextSelection.collapsed(offset: 2);
        await tester.pump();
        await press(tester, LogicalKeyboardKey.arrowDown, shift: true);
        expect(
          text.selection,
          TextSelection(baseOffset: 2, extentOffset: words.length),
        );
        await press(tester, LogicalKeyboardKey.arrowUp, shift: true);
        expect(
          text.selection,
          const TextSelection(baseOffset: 2, extentOffset: 0),
        );
        expect(text.text, words);
      },
    );
  }

  testWidgets(
    'Page Up and Page Down do the same',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await show(tester, direction: TextDirection.rtl);
      text.value = const TextEditingValue(
        text: 'שלום',
        selection: TextSelection.collapsed(offset: 2),
      );
      await tester.pump();
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(text.selection, const TextSelection.collapsed(offset: 4));
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(text.selection, const TextSelection.collapsed(offset: 0));
    },
  );

  testWidgets('a field with several lines keeps going line by line', (
    tester,
  ) async {
    await show(tester, maxLines: null);
    text.value = const TextEditingValue(
      text: 'one\ntwo\nthree',
      selection: TextSelection.collapsed(offset: 1),
    );
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(text.selection.baseOffset, 5);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(text.selection.baseOffset, 1);
  });

  testWidgets('with a suggestion too, and Down stays before its words', (
    tester,
  ) async {
    await show(tester, direction: TextDirection.rtl, suggestion: 'שלום לך');
    await tester.enterText(find.byType(EditableText), 'שלום');
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(text.selection, const TextSelection.collapsed(offset: 4));
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(text.selection, const TextSelection.collapsed(offset: 0));
  });

  testWidgets('an app can still take the keys for itself', (tester) async {
    final asked = <bool>[];
    await tester.pumpWidget(
      harness(
        Actions(
          actions: {
            ExtendSelectionVerticallyToAdjacentLineIntent:
                CallbackAction<ExtendSelectionVerticallyToAdjacentLineIntent>(
                  onInvoke: (intent) {
                    asked.add(intent.forward);
                    return null;
                  },
                ),
          },
          child: RawTextField(controller: text, autofocus: true),
        ),
      ),
    );
    await tester.pump();
    text.value = const TextEditingValue(
      text: 'Lisbon',
      selection: TextSelection.collapsed(offset: 2),
    );
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(asked, [false, true]);
    expect(text.selection.baseOffset, 2);
  });
}
