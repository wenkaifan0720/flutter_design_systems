// RawEscapeClears: what Escape does in a search field, and what it leaves alone.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final heard = <String>[];
  var passed = 0;
  setUp(() {
    heard.clear();
    passed = 0;
  });

  // The field, and round it something that takes and counts the keys that go on.
  Future<TextEditingController> show(
    WidgetTester tester, {
    VoidCallback? onClear,
    bool readOnly = false,
    Widget Function(Widget field)? round,
  }) async {
    final text = TextEditingController(text: 'oak');
    addTearDown(text.dispose);
    final field = RawTextField(
      controller: text,
      autofocus: true,
      readOnly: readOnly,
      onChanged: heard.add,
    );
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (_, _) => Overlay.wrap(
          child: Focus(
            onKeyEvent: (_, event) {
              if (event is! KeyUpEvent) passed++;
              return KeyEventResult.handled;
            },
            child: RawEscapeClears(
              onClear: onClear,
              child: round?.call(field) ?? field,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return text;
  }

  bool focused(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('it empties the field, which keeps the focus', (tester) async {
    final text = await show(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(text.text, isEmpty);
    expect(heard, ['']);
    expect(focused(tester), isTrue);
    expect(passed, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(passed, 1, reason: 'in an empty field it goes on');
    expect(heard, ['']);
  });

  testWidgets('held longer, it goes no further', (tester) async {
    await show(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    expect(passed, 0);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    expect(passed, 2);
  });

  testWidgets('Command-Period does the same on a Mac', (tester) async {
    final text = await show(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.period);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(text.text, isEmpty);
  }, variant: macOS);

  testWidgets('a word that an input method is composing keeps the key', (
    tester,
  ) async {
    final text = await show(tester);
    text.value = const TextEditingValue(
      text: 'oak',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(text.text, 'oak');
    expect(passed, 1);
  }, variant: macOS);

  testWidgets('onClear clears in its own way', (tester) async {
    var cleared = 0;
    final text = await show(tester, onClear: () => cleared++);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(cleared, 1);
    expect(text.text, 'oak');
    expect(heard, isEmpty);
  });

  testWidgets('a field to read keeps its text', (tester) async {
    final text = await show(tester, readOnly: true);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(text.text, 'oak');
    expect(passed, 1);
  });

  testWidgets('it leaves a button beside the field alone', (tester) async {
    final button = FocusNode();
    addTearDown(button.dispose);
    final text = await show(
      tester,
      round: (field) => Column(
        children: [
          field,
          Focus(focusNode: button, child: const SizedBox(height: 20)),
        ],
      ),
    );
    button.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(text.text, 'oak');
    expect(passed, 1);
  });

  testWidgets('in a command palette Escape goes on at once', (tester) async {
    var closed = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (_, _) => Overlay.wrap(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () => closed++,
            },
            child: RawCommandPalette(
              commands: const [],
              fieldBuilder: (context, field) => RawEscapeClears(
                child: RawTextField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                ),
              ),
              itemBuilder: (context, command, states) => Text(command.label),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'save');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, 1);
  });
}
