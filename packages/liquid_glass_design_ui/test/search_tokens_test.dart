import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/search_tokens.dart';

void main() {
  const leaves = GlassSearchToken('Leaves'), tall = GlassSearchToken('Tall');

  test('tokens with one label are equal', () {
    expect(leaves, const GlassSearchToken('Leaves', icon: SizedBox()));
    expect(leaves, isNot(tall));
    expect(leaves.hashCode, const GlassSearchToken('Leaves').hashCode);
  });

  group('the words with their tokens', () {
    late TextEditingController words;
    late TokenText typed;
    late List<GlassSearchToken> removed;
    setUp(() {
      words = TextEditingController();
      typed = TokenText(words)..onRemoved = (t) => removed.add(t);
      removed = [];
    });
    tearDown(() {
      typed.dispose();
      words.dispose();
    });

    // As the keyboard does it.
    void type(String more) {
      final at = typed.selection;
      typed.value = TextEditingValue(
        text: typed.text.replaceRange(at.start, at.end, more),
        selection: TextSelection.collapsed(offset: at.start + more.length),
      );
    }

    void backspace() {
      final at = typed.selection;
      final from = at.isCollapsed ? at.start - 1 : at.start;
      if (from < 0) return;
      typed.value = TextEditingValue(
        text: typed.text.replaceRange(from, at.end, ''),
        selection: TextSelection.collapsed(offset: from),
      );
    }

    test('the app reads its words alone, and a token is one letter', () {
      typed.tokens = [leaves, tall];
      expect(typed.text.length, 2);
      typed.selection = const TextSelection.collapsed(offset: 2);
      type('oa');
      expect(words.text, 'oa');
      expect(typed.text.length, 4);
      expect(typed.selection.baseOffset, 4);
      words.text = 'elm';
      expect(typed.text.substring(2), 'elm');
      expect(typed.tokens, [leaves, tall]);
    });

    test("Backspace chooses a token and then deletes it, as Apple's", () {
      typed.tokens = [leaves, tall];
      typed.selection = const TextSelection.collapsed(offset: 2);
      type('o');
      backspace();
      expect(typed.selection, const TextSelection.collapsed(offset: 2));
      expect(removed, isEmpty);
      backspace();
      expect(
        typed.selection,
        const TextSelection(baseOffset: 1, extentOffset: 2),
      );
      expect(removed, isEmpty);
      backspace();
      expect(removed, [tall]);
      expect(typed.text.length, 1);
      expect(typed.selection, const TextSelection.collapsed(offset: 1));
      // The app follows.
      typed.tokens = [leaves];
      expect(typed.text.length, 1);
      backspace();
      backspace();
      expect(removed, [tall, leaves]);
      expect(typed.text, isEmpty);
    });

    test('typed over a selection, the tokens in it go', () {
      typed.tokens = [leaves, tall];
      typed.selection = const TextSelection.collapsed(offset: 2);
      type('oak');
      typed.selection = const TextSelection(baseOffset: 1, extentOffset: 4);
      type('p');
      expect(removed, [tall]);
      expect(words.text, 'pk');
      expect(typed.text.length, 3);
      expect(typed.selection.baseOffset, 2);
    });

    test('words typed before a token stand behind it', () {
      typed.tokens = [leaves];
      typed.selection = const TextSelection.collapsed(offset: 0);
      type('o');
      expect(words.text, 'o');
      expect(typed.text.codeUnitAt(1), 'o'.codeUnitAt(0));
      expect(typed.selection.baseOffset, 2);
      expect(removed, isEmpty);
    });

    test('a token that comes keeps the cursor behind the words', () {
      typed.value = const TextEditingValue(
        text: 'oa',
        selection: TextSelection.collapsed(offset: 2),
      );
      typed.tokens = [leaves];
      expect(typed.selection.baseOffset, 3);
      expect(words.text, 'oa');
    });

    test('cleared, all go', () {
      typed.tokens = [leaves, tall];
      words.text = 'oa';
      typed.clear();
      expect(words.text, isEmpty);
      expect(removed, [leaves, tall]);
    });

    test('a screen reader deletes one', () {
      typed.tokens = [leaves, tall];
      words.text = 'oa';
      typed.remove(leaves);
      expect(removed, [leaves]);
      expect(words.text, 'oa');
      expect(typed.tokens, [tall]);
    });
  });

  testWidgets(
    'in the field the tokens are heard and drawn before the words, and the app hears only words',
    (t) async {
      final heard = <String>[], sent = <String>[];
      var tokens = [leaves];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await loadGlass();
      late StateSetter set;
      await t.pumpWidget(
        GlassApp(
          home: Align(
            alignment: Alignment.bottomCenter,
            child: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return GlassToolbar(
                  children: [
                    GlassToolbarSearch(
                      focusNode: focus,
                      tokens: tokens,
                      onTokenRemoved: (token) => set(
                        () => tokens = [
                          for (final t in tokens)
                            if (t != token) t,
                        ],
                      ),
                      onChanged: heard.add,
                      onSubmitted: sent.add,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      focus.requestFocus();
      await t.pumpAndSettle();
      expect(find.text('Leaves'), findsOneWidget);
      final box = t.getRect(find.byType(EditableText)),
          plate = t.getRect(find.text('Leaves'));
      expect(plate.left - box.left, closeTo(4.8, .5));
      // The field is as high as without it.
      expect(box.height, closeTo(20.7, 1));
      final edit = t.state<EditableTextState>(find.byType(EditableText));
      edit.userUpdateTextEditingValue(
        TextEditingValue(
          text: '${edit.textEditingValue.text}oa',
          selection: const TextSelection.collapsed(offset: 3),
        ),
        SelectionChangedCause.keyboard,
      );
      await t.pumpAndSettle();
      expect(heard, ['oa']);
      final handle = t.ensureSemantics();
      await t.pump();
      final node = t.getSemantics(find.byType(EditableText));
      expect(node.value, 'Leaves, oa');
      handle.dispose();
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(sent, ['oa']);
      // The clearing mark takes them too.
      focus.requestFocus();
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel(RegExp('Clear')));
      await t.pumpAndSettle();
      expect(tokens, isEmpty);
      expect(heard.last, '');
    },
  );
}
