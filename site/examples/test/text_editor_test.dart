// The text editor of the documentation, which an app copies: the lists after @
// and /, the keys, and what a screen reader hears.
import 'package:design_system_examples/components/text-editor/minimal/write_note.dart';
import 'package:design_system_examples/minimal/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  Future<QuillController> show(WidgetTester tester) async {
    await tester.pumpWidget(
      wrapLook(
        Brightness.light,
        null,
        null,
        GlobalKey<NavigatorState>(),
        (context, child) => child!,
        Column(
          children: [
            const Flexible(child: WriteNote()),
            MinimalButton(onPressed: () {}, child: const Text('Send')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.widget<QuillEditor>(find.byType(QuillEditor)).controller;
  }

  // Types at the cursor, as a keyboard does.
  Future<void> type(
    WidgetTester tester,
    QuillController note,
    String text,
  ) async {
    final at = note.selection.start;
    final old = note.plainTextEditingValue.text;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: old.replaceRange(at, note.selection.end, text),
        selection: TextSelection.collapsed(offset: at + text.length),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Puts the cursor at the end of the note.
  Future<void> begin(WidgetTester tester, QuillController note) async {
    tester
        .widget<QuillEditor>(find.byType(QuillEditor))
        .focusNode
        .requestFocus();
    note.updateSelection(
      TextSelection.collapsed(offset: note.document.length - 1),
      ChangeSource.local,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('@ puts a name in, which one Backspace deletes', (tester) async {
    final note = await show(tester);
    await begin(tester, note);
    final length = note.document.length;
    await type(tester, note, ' with @');
    expect(find.text('Chloe Park'), findsOneWidget);
    await type(tester, note, 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('@Ben Okafor'), findsOneWidget);
    expect(note.document.length, length + ' with '.length + 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(find.text('@Ben Okafor'), findsNothing);
    expect(note.document.length, length + ' with '.length);
  });

  testWidgets('/ makes the line a heading', (tester) async {
    final note = await show(tester);
    await begin(tester, note);
    await type(tester, note, ' /he');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(note.document.toPlainText(), isNot(contains('/')));
    expect(note.getSelectionStyle().attributes[Attribute.header.key]?.value, 1);
  });

  testWidgets('Tab writes in the text, and after Escape it leaves', (
    tester,
  ) async {
    final note = await show(tester);
    await begin(tester, note);
    final editor = tester
        .widget<QuillEditor>(find.byType(QuillEditor))
        .focusNode;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(note.document.toPlainText(), contains('\t'));
    expect(editor.hasFocus, isTrue);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(editor.hasFocus, isFalse);
  });

  testWidgets('a link goes on the selected word, and off again', (
    tester,
  ) async {
    final note = await show(tester);
    await begin(tester, note);
    final at = note.document.toPlainText().indexOf('corrected');
    Object? link() => note.getSelectionStyle().attributes['link']?.value;
    Future<void> save(String address) async {
      note.updateSelection(
        TextSelection(baseOffset: at, extentOffset: at + 9),
        ChangeSource.local,
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(MinimalTextFormField), address);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await save('https://example.com');
    expect(link(), 'https://example.com');
    await save('');
    expect(link(), isNull);
    expect(note.document.toPlainText(), contains('Send the corrected cover'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a screen reader gets the text with its names', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Note')),
      isSemantics(
        isTextField: true,
        isMultiline: true,
        value:
            'Call with the printer\n'
            'The cover is two days late. They print the inside first.\n'
            'Ask @Ada Moss for the new date\n'
            'Send the corrected cover',
      ),
    );
    semantics.dispose();
  });

  testWidgets(
    'the buttons are above the text, and on a phone below it',
    (tester) async {
      await show(tester);
      final onPhone = defaultTargetPlatform == TargetPlatform.iOS;
      expect(
        tester.getTopLeft(find.bySemanticsLabel('Bold')).dy >
            tester.getTopLeft(find.byType(QuillEditor)).dy,
        onPhone,
      );
      expect(
        find.bySemanticsLabel('Hide the keyboard'),
        onPhone ? findsOneWidget : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );
}
