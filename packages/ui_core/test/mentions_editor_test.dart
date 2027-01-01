// Mentions and commands in a text editor that isn't a RawTextField: here
// Flutter's own EditableText, as the app would wrap any other.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// What the editor changes, and how many listen to it.
class _Changes extends ChangeNotifier {
  int listening = 0;

  void changed() => notifyListeners();

  @override
  void addListener(VoidCallback listener) {
    listening++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    listening--;
    super.removeListener(listener);
  }
}

void main() {
  late TextEditingController text;
  late _Changes changes;
  late FocusNode focus;
  late List<(String, RawMention?)> replaced;
  final key = GlobalKey<EditableTextState>();
  setUp(() {
    changes = _Changes();
    text = TextEditingController()..addListener(changes.changed);
    focus = FocusNode();
    replaced = [];
    addTearDown(() {
      text.dispose();
      changes.dispose();
      focus.dispose();
    });
  });

  RawMentionsEditor editor() => RawMentionsEditor(
    changes: changes,
    focusNode: focus,
    value: () => text.value,
    rectOf: (range) {
      final editable = key.currentState?.renderEditable;
      if (editable == null) return null;
      final box = editable
          .getBoxesForSelection(
            TextSelection(baseOffset: range.start, extentOffset: range.end),
          )
          .first
          .toRect();
      return box.shift(editable.localToGlobal(Offset.zero));
    },
    replace: (range, mention) {
      replaced.add((range.textInside(text.text), mention));
      final put = mention == null ? '' : '${mention.text} ';
      text.value = TextEditingValue(
        text: text.text.replaceRange(range.start, range.end, put),
        selection: TextSelection.collapsed(offset: range.start + put.length),
      );
    },
  );

  Widget page({
    List<RawMentionTrigger> triggers = const [
      RawMentionTrigger(
        '@',
        label: 'People',
        options: [
          RawMentionOption('@Ada Lovelace', title: 'Ada Lovelace', value: 1),
          RawMentionOption('@Alan Turing', title: 'Alan Turing', value: 2),
          RawMentionOption('@Grace Hopper', title: 'Grace Hopper', value: 3),
        ],
      ),
    ],
    double above = 40,
    bool mentions = true,
  }) {
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // A field of the app beside the editor, such as for a link.
        SizedBox(height: above, child: const RawTextField()),
        EditableText(
          key: key,
          controller: text,
          focusNode: focus,
          maxLines: null,
          style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      ],
    );
    return harness(
      Align(
        alignment: const Alignment(-.5, -.5),
        child: SizedBox(
          width: 300,
          child: !mentions
              ? child
              : RawMentions(
                  triggers: triggers,
                  editor: editor(),
                  optionBuilder: (context, option, states) => SizedBox(
                    height: 30,
                    child: Text(
                      states.contains(WidgetState.focused)
                          ? '> ${option.title}'
                          : option.title,
                    ),
                  ),
                  surfaceBuilder: (context, list) => SizedBox(
                    key: const ValueKey('list'),
                    width: 200,
                    child: list,
                  ),
                  child: child,
                ),
        ),
      ),
    );
  }

  final list = find.byKey(const ValueKey('list'));

  Future<void> type(
    WidgetTester tester,
    String value, {
    TextRange composing = TextRange.empty,
  }) async {
    await tester.showKeyboard(find.byKey(key));
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
        composing: composing,
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the list opens at the sign and puts the mention in its place', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await type(tester, 'Ask @');
    final sign = editor().rectOf(const TextRange(start: 4, end: 5))!;
    expect(tester.getTopLeft(list).dx, closeTo(sign.left, 1));
    expect(tester.getTopLeft(list).dy, closeTo(sign.bottom + 6, 1));
    await type(tester, 'Ask @a');
    expect(find.text('> Ada Lovelace'), findsOneWidget);
    expect(find.text('Grace Hopper'), findsNothing);
    await press(tester, LogicalKeyboardKey.enter);
    expect(replaced, [
      (
        '@a',
        const RawMention(start: 4, text: '@Ada Lovelace', value: 1, sign: '@'),
      ),
    ]);
    expect(text.text, 'Ask @Ada Lovelace ');
    expect(list, findsNothing);
  });

  testWidgets('the arrow keys move in the list, and in the text once it is '
      'closed', (tester) async {
    await tester.pumpWidget(page());
    await type(tester, 'Ask\n@');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(find.text('> Grace Hopper'), findsOneWidget);
    expect(text.selection.extentOffset, 5);
    await press(tester, LogicalKeyboardKey.escape);
    expect(list, findsNothing);
    expect(text.text, 'Ask\n@');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(text.selection.extentOffset, lessThan(4));
  });

  testWidgets('a command removes the sign and runs; a list in the list keeps '
      'the sign', (tester) async {
    final ran = <String>[];
    await tester.pumpWidget(
      page(
        triggers: [
          RawMentionTrigger(
            '/',
            options: [
              RawMentionOption.action(
                'Heading',
                onSelected: () => ran.add('heading in "${text.text}"'),
              ),
              const RawMentionOption.list(
                'Files',
                options: [RawMentionOption('/plan.pdf')],
              ),
            ],
          ),
        ],
      ),
    );
    await type(tester, 'Plan /he');
    await press(tester, LogicalKeyboardKey.enter);
    expect(ran, ['heading in "Plan "']);
    await type(tester, 'Plan /fi');
    await press(tester, LogicalKeyboardKey.enter);
    expect(text.text, 'Plan /');
    expect(find.text('> /plan.pdf'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    expect(text.text, 'Plan /plan.pdf ');
  });

  testWidgets('Enter is the input method\'s while it composes', (tester) async {
    await tester.pumpWidget(page());
    await type(tester, 'Ask @a', composing: const TextRange(start: 5, end: 6));
    expect(list, findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    expect(replaced, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'the list goes where the editor goes, and closes with its focus',
    (tester) async {
      await tester.pumpWidget(page());
      await type(tester, 'Ask @');
      await tester.pumpWidget(page(above: 90));
      await tester.pump();
      await tester.pump();
      final sign = editor().rectOf(const TextRange(start: 4, end: 5))!;
      expect(tester.getTopLeft(list).dy, closeTo(sign.bottom + 6, 1));
      await tester.tapAt(
        tester.getTopLeft(find.byKey(key)) + const Offset(2, 2),
      );
      await tester.pump();
      await tester.pump();
      expect(list, findsNothing, reason: 'the cursor left the word');
      await type(tester, 'Ask @ and @');
      expect(list, findsOneWidget);
      focus.unfocus();
      await tester.pump();
      await tester.pump();
      expect(list, findsNothing);
    },
  );

  testWidgets('keys elsewhere on the page are left alone', (tester) async {
    await tester.pumpWidget(page());
    await type(tester, 'Ask @');
    await tester.tap(find.byType(RawTextField));
    await tester.pump();
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    expect(list, findsNothing);
    await press(tester, LogicalKeyboardKey.enter);
    expect(replaced, isEmpty);
  });

  testWidgets('without the mentions nothing listens any more', (tester) async {
    await tester.pumpWidget(page());
    await type(tester, 'Ask @');
    expect(changes.listening, 1);
    await tester.pumpWidget(page(mentions: false));
    await tester.pump();
    expect(changes.listening, 0);
    expect(list, findsNothing);
    await type(tester, 'Ask @a');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(tester.takeException(), isNull);
    expect(list, findsNothing);
  });
}
