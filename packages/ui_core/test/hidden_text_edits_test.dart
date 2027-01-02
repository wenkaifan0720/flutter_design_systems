import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/hidden_text.dart';
import 'package:ui_core/src/internal/mac_elements.dart';
import 'package:ui_core/src/internal/mac_reader.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Mac extends Fake implements MacElements {
  @override
  bool get hasVoiceOver => true;

  @override
  bool hideEditor() => true;

  @override
  bool takeKeyboard(int number) => false;

  int names = 0;

  @override
  String get secureField {
    names++;
    return 'secure text field';
  }

  @override
  bool get hasAnswered => false;

  @override
  Object? get view => null;

  @override
  Object? typedIn(int number) => null;

  @override
  List<Object> pagesOf(int number) => const [];
}

TextEditingValue _system(WidgetTester tester) => TextEditingValue.fromJSON(
  tester.testTextInput.editingState!.cast<String, dynamic>(),
);

void _type(WidgetTester tester, String letters, {bool marked = false}) {
  final before = _system(tester);
  final over = before.composing.isCollapsed
      ? before.selection
      : before.composing;
  final end = over.start + letters.length;
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: before.text.replaceRange(over.start, over.end, letters),
      selection: TextSelection.collapsed(offset: end),
      composing: marked
          ? TextRange(start: over.start, end: end)
          : TextRange.empty,
    ),
  );
}

Future<void> _show(WidgetTester tester, Widget field) async {
  await tester.pumpWidget(harness(Center(child: field)));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Future<void> _undo(WidgetTester tester, {bool redo = false}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
  if (redo) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
  if (redo) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
  await tester.pump();
}

void main() {
  late _Mac mac;

  void test(String name, WidgetTesterCallback body) => testWidgets(
    name,
    (tester) async {
      HiddenText.reset();
      MacReader.elements = mac = _Mac();
      addTearDown(() => MacReader.elements = null);
      final semantics = tester.ensureSemantics();
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox());
        semantics.dispose();
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    semanticsEnabled: false,
  );

  TextEditingController text(String letters) {
    final controller = TextEditingController(text: letters);
    addTearDown(controller.dispose);
    return controller;
  }

  test('The letters stay where the system lets go of a selection.', (
    tester,
  ) async {
    final words = text('abc');
    await _show(
      tester,
      RawTextField(controller: words, obscureText: true, autofocus: true),
    );
    words.selection = const TextSelection(baseOffset: 1, extentOffset: 3);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '•••',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
    await tester.pump();
    expect(words.text, 'abc');
    expect(words.selection, const TextSelection.collapsed(offset: 3));
  });

  test('Pasting a password keeps its first asterisk.', (tester) async {
    final words = text('abc');
    await _show(
      tester,
      RawTextField(
        controller: words,
        obscureText: true,
        obscuringCharacter: '*',
        autofocus: true,
      ),
    );
    words.selection = const TextSelection(baseOffset: 3, extentOffset: 0);
    const paste = '*123';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': paste}
          : null,
    );
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    await field.pasteText(SelectionChangedCause.keyboard);
    expect(words.text, '*123');
    expect(_system(tester).text, '****');
  });

  test('A bullet can replace a letter that is still being composed.', (
    tester,
  ) async {
    final words = text('');
    await _show(
      tester,
      RawTextField(controller: words, obscureText: true, autofocus: true),
    );
    _type(tester, '´', marked: true);
    _type(tester, '•');
    expect(words.text, '•');
    expect(words.value.composing, TextRange.empty);
  });

  for (final letter in ['🔑', 'e\u0301', '👩‍💻']) {
    test('Backspace removes the whole $letter in the middle of a password.', (
      tester,
    ) async {
      final words = text('ab');
      await _show(
        tester,
        RawTextField(controller: words, obscureText: true, autofocus: true),
      );
      words.selection = const TextSelection.collapsed(offset: 1);
      _type(tester, letter);
      final covered = _system(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(words.text, 'ab');
      expect(words.selection, const TextSelection.collapsed(offset: 1));
      expect(covered.text, '•••');
      expect(covered.selection, const TextSelection.collapsed(offset: 2));
    });
  }

  test(
    'A password field can leave with its dialog after the controller is disposed.',
    (tester) async {
      var disposed = false;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () async {
                  final words = TextEditingController(text: 'abc');
                  await showGeneralDialog<void>(
                    context: context,
                    pageBuilder: (context, _, _) => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RawTextField(
                            controller: words,
                            obscureText: true,
                            autofocus: true,
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    ),
                  );
                  words.dispose();
                  disposed = true;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(disposed, isTrue);
      expect(find.byType(RawTextField), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
      expect(find.byType(RawTextField), findsNothing);
    },
  );

  test('Hovering over a password leaves its spoken name alone.', (
    tester,
  ) async {
    final words = text('abc');
    await _show(tester, RawTextField(controller: words, obscureText: true));
    final times = mac.names;
    expect(times, isPositive);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    await mouse.moveTo(tester.getCenter(find.byType(RawTextField)));
    await tester.pump();
    await mouse.removePointer();
    await tester.pump();
    expect(mac.names, times);
    words.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    expect(mac.names, times);
    words.text = 'abcd';
    await tester.pump();
    expect(find.bySemanticsLabel('secure text field, ••••'), findsOneWidget);
  });

  for (final redo in [false, true]) {
    test('${redo ? 'Redo' : 'Undo'} leaves a read-only password alone.', (
      tester,
    ) async {
      final words = text('abc');
      Widget field(bool readOnly) => RawTextField(
        controller: words,
        obscureText: true,
        autofocus: true,
        readOnly: readOnly,
      );
      await _show(tester, field(false));
      _type(tester, 'd');
      await tester.pump(const Duration(milliseconds: 600));
      if (redo) await _undo(tester);
      final before = redo ? 'abc' : 'abcd';
      expect(words.text, before);
      await _show(tester, field(true));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await _undo(tester, redo: redo);
      expect(words.text, before);
      await _show(tester, field(false));
      await _undo(tester, redo: redo);
      expect(words.text, redo ? 'abcd' : 'abc');
    });
  }

  test(
    'The app can undo and redo a change that kept the password the same length.',
    (tester) async {
      final words = text('abc');
      final history = UndoHistoryController();
      addTearDown(history.dispose);
      Widget field(bool readOnly) => ValueListenableBuilder(
        valueListenable: history,
        builder: (context, value, child) => Column(
          children: [
            RawTextField(
              controller: words,
              undoController: history,
              obscureText: true,
              autofocus: true,
              readOnly: readOnly,
            ),
            if (value.canRedo) const Text('Redo'),
          ],
        ),
      );
      await _show(tester, field(false));
      await tester.pump(const Duration(milliseconds: 600));
      words.selection = const TextSelection(baseOffset: 1, extentOffset: 2);
      _type(tester, 'x');
      await tester.pump(const Duration(milliseconds: 600));
      expect(words.text, 'axc');
      history.undo();
      expect(words.text, 'abc');
      await tester.pump();
      expect(find.text('Redo'), findsOneWidget);
      await _show(tester, field(true));
      expect(find.text('Redo'), findsNothing);
      history.redo();
      expect(words.text, 'abc');
      await _show(tester, field(false));
      history.redo();
      expect(words.text, 'axc');
      await _undo(tester);
      expect(words.text, 'abc');
      expect(_system(tester).text, '•••');
      words.selection = const TextSelection(baseOffset: 1, extentOffset: 2);
      _type(tester, 'z');
      expect(words.text, 'azc');
      history.undo();
      expect(words.text, 'abc');
      history.redo();
      expect(words.text, 'azc');
    },
  );

  test('The system gets the new password mask before the next edit.', (
    tester,
  ) async {
    final words = text('abc');
    Widget field(String mark) => RawTextField(
      controller: words,
      obscureText: true,
      autofocus: true,
      obscuringCharacter: mark,
    );
    await _show(tester, field('•'));
    expect(_system(tester).text, '•••');
    await _show(tester, field('*'));
    expect(_system(tester).text, '***');
    _type(tester, 'd');
    expect(_system(tester).text, '****');
    expect(words.text, 'abcd');
  });

  test('Undo follows the password when it is hidden again.', (tester) async {
    final words = text('abc');
    final history = UndoHistoryController();
    addTearDown(history.dispose);
    Widget field(bool hidden) => RawTextField(
      controller: words,
      undoController: history,
      obscureText: hidden,
      autofocus: true,
    );
    await _show(tester, field(false));
    await tester.pump(const Duration(milliseconds: 600));
    _type(tester, 'd');
    await tester.pump(const Duration(milliseconds: 600));
    await _show(tester, field(true));
    await tester.pump(const Duration(milliseconds: 600));
    _type(tester, 'e');
    await tester.pump(const Duration(milliseconds: 600));
    history.undo();
    expect(words.text, 'abcd');
    history.redo();
    expect(words.text, 'abcde');
    expect(_system(tester).text, '•••••');
    await _show(tester, field(false));
    await tester.pump(const Duration(milliseconds: 600));
    _type(tester, 'f');
    await tester.pump(const Duration(milliseconds: 600));
    history.undo();
    expect(words.text, 'abcde');
    history.redo();
    expect(words.text, 'abcdef');
  });

  test('A password field that quickly regains focus can go away at once.', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _show(
      tester,
      RawTextField(focusNode: focus, obscureText: true, autofocus: true),
    );
    focus.unfocus();
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    focus.requestFocus();
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(focus.hasFocus, isTrue);
  });

  for (final reveal in [false, true]) {
    test(
      'The pending length is silent when the password ${reveal ? 'is shown' : 'loses focus'}.',
      (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        Widget field(bool hidden) => RawTextField(
          focusNode: focus,
          obscureText: hidden,
          autofocus: true,
        );
        await _show(tester, field(true));
        tester.takeAnnouncements();
        _type(tester, 'abc');
        await tester.pump(const Duration(milliseconds: 50));
        if (reveal) {
          await _show(tester, field(false));
          expect(_system(tester).text, 'abc');
        } else {
          focus.unfocus();
          await tester.pump();
          expect(focus.hasFocus, isFalse);
        }
        await tester.pump(const Duration(milliseconds: 350));
        expect(
          tester.takeAnnouncements().map((one) => one.message),
          isNot(contains('•••')),
        );
      },
    );
  }

  for (final named in [false, true]) {
    test(
      'The group keeps its name and error above two ${named ? 'named ' : ''}fields.',
      (tester) async {
        Widget entry(String name, Widget field) => named
            ? Semantics(container: true, label: name, child: field)
            : field;
        await _show(
          tester,
          RawInputDecorator(
            labelText: 'Sign in',
            errorText: 'Try again',
            helperText: 'Use your work account',
            builder: (context, parts) => parts.control,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                entry('Email', const RawTextField()),
                entry(
                  'Password',
                  RawTextField(controller: text('abc'), obscureText: true),
                ),
              ],
            ),
          ),
        );
        final group = find.semantics.byLabel('Sign in').evaluate().single;
        expect(group.hint, 'Try again. Use your work account');
        expect(group.childrenCount, 2);
        expect(textFieldNode().parent, group);
        final password = find.semantics
            .byLabel(RegExp('secure text field, •••'))
            .evaluate()
            .single;
        expect(password.parent, group);
      },
    );
  }
}
