// Mentions in a text editor that isn't a field of this package: here Flutter's own.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('the list opens in any text editor', (tester) async {
    final text = TextEditingController();
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    final key = GlobalKey<EditableTextState>();
    final chosen = <(TextRange, RawMention?)>[];
    await tester.pumpWidget(
      MinimalApp(
        home: Center(
          child: MinimalMentions(
            triggers: const [
              RawMentionTrigger(
                '@',
                label: 'People',
                options: [
                  RawMentionOption('@Ada Lovelace'),
                  RawMentionOption('@Alan Turing'),
                ],
              ),
            ],
            editor: RawMentionsEditor(
              changes: text,
              focusNode: focus,
              value: () => text.value,
              rectOf: (range) => tester.getRect(find.byKey(key)),
              replace: (range, mention) => chosen.add((range, mention)),
            ),
            child: EditableText(
              key: key,
              controller: text,
              focusNode: focus,
              style: const TextStyle(fontSize: 14),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(key), 'Ask @');
    await tester.pumpAndSettle();
    expect(find.text('People'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, [
      (
        const TextRange(start: 4, end: 5),
        const RawMention(start: 4, text: '@Alan Turing', sign: '@'),
      ),
    ]);
  });
}
