import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What is wrong with a field stands under it in words, a screen reader hears it, and the field stays the same one as the words come and go.
void main() {
  const wrong = 'Choose one of these';
  Widget text(String? error, TextEditingController words) => GlassTextField(
    controller: words,
    semanticLabel: 'City',
    errorText: error,
  );

  // What a screen reader hears as invalid.
  List<SemanticsNode> invalid(WidgetTester t) {
    final found = <SemanticsNode>[];
    bool look(SemanticsNode node) {
      if (node.getSemanticsData().validationResult ==
          SemanticsValidationResult.invalid) {
        found.add(node);
      }
      node.visitChildren(look);
      return true;
    }

    look(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return found;
  }

  final fields = <(String, Widget Function(String? error))>[
    (
      'number',
      (e) => GlassNumberField(value: 2, onChanged: (_) {}, errorText: e),
    ),
    (
      'number with a label',
      (e) => GlassNumberField(
        label: const Text('Guests'),
        value: 2,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'combo box',
      (e) => GlassComboBox<String>(
        options: const ['Lisbon'],
        onSelected: (_) {},
        semanticLabel: 'City',
        errorText: e,
      ),
    ),
    (
      'tags',
      (e) => GlassTagInput<String>(
        values: const ['Lisbon'],
        onChanged: (_) {},
        semanticLabel: 'Places',
        errorText: e,
      ),
    ),
    (
      'date',
      (e) => GlassDatePicker(
        value: DateTime(2026, 12, 29),
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2028),
        errorText: e,
      ),
    ),
    (
      'menu picker',
      (e) => GlassMenuPicker<String>(
        value: 'Lisbon',
        options: const ['Lisbon', 'Porto'],
        onChanged: (_) {},
        semanticLabel: 'City',
        errorText: e,
      ),
    ),
    ('text', (e) => GlassTextField(semanticLabel: 'City', errorText: e)),
  ];
  for (final (name, field) in fields) {
    for (final desk in const [false, true]) {
      testWidgets('$name${desk ? ", a Mac's" : ''}', (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        Future<Rect> put(String? error) async {
          final it = Align(
            alignment: Alignment.topLeft,
            child: KeyedSubtree(key: const Key('it'), child: field(error)),
          );
          await t.pumpWidget(
            stage(
              Overlay.wrap(child: desk ? GlassSizes.desktop(child: it) : it),
            ),
          );
          await t.pumpAndSettle();
          return t.getRect(find.byKey(const Key('it')));
        }

        final alone = await put(null);
        expect(find.text(wrong), findsNothing);
        final under = await put(wrong), words = t.getRect(find.text(wrong));
        expect(words.top, moreOrLessEquals(alone.bottom + 8, epsilon: .01));
        expect(under.bottom, words.bottom);
        expect(under.top, alone.top);
        expect(invalid(t), isNotEmpty);
        expect(await put(null), alone);
        handle.dispose();
      });
    }
  }

  for (final (name, field) in <(String, Widget Function(String? error))>[
    ...fields,
    (
      'time',
      (e) => GlassDatePicker(
        value: DateTime(2026, 12, 29, 9, 41),
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2028),
        mode: GlassDatePickerMode.time,
        errorText: e,
      ),
    ),
    (
      'password',
      (e) => GlassPasswordField(semanticLabel: 'Password', errorText: e),
    ),
    (
      'one-time code',
      (e) => GlassOtpField(
        semanticLabel: 'Code',
        errorText: e,
        onCompleted: (_) {},
      ),
    ),
  ]) {
    for (final desk in const [false, true]) {
      testWidgets(
        '$name${desk ? ", a Mac's" : ''}: the keyboard stays as the words come and go',
        (t) async {
          await ready(t);
          Future<void> put(String? error) async {
            final it = Align(alignment: Alignment.topLeft, child: field(error));
            await t.pumpWidget(
              stage(
                Overlay.wrap(child: desk ? GlassSizes.desktop(child: it) : it),
              ),
            );
            await t.pumpAndSettle();
          }

          await put(null);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pumpAndSettle();
          // Where the keys go, the part that draws it, and the text with its keyboard, if one types in it.
          (FocusNode?, State?, bool) has() => (
            FocusManager.instance.primaryFocus,
            find.byType(EditableText).evaluate().isEmpty
                ? null
                : t.state(find.byType(EditableText).first),
            t.testTextInput.isVisible,
          );
          final before = has();
          expect(before.$1?.context, isNotNull);
          final part = before.$1!.context;
          for (final error in [wrong, null]) {
            await put(error);
            expect(has(), before, reason: '$error');
            expect(before.$1!.context, same(part), reason: '$error');
          }
        },
      );
    }
  }

  testWidgets('the cursor stays in the field as the words come and go', (
    t,
  ) async {
    await ready(t);
    final words = TextEditingController();
    addTearDown(words.dispose);
    Future<void> put(String? error) => t.pumpWidget(
      stage(Overlay.wrap(child: Center(child: text(error, words)))),
    );
    await put(null);
    await t.enterText(find.byType(EditableText), 'Lis');
    final field = t.state(find.byType(EditableText));
    await put(wrong);
    await t.pump();
    expect(t.state(find.byType(EditableText)), same(field));
    expect(
      t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    expect(words.text, 'Lis');
    await put(null);
    expect(t.state(find.byType(EditableText)), same(field));
  });

  for (final desk in const [false, true]) {
    testWidgets(
      "in the last row of a card they keep the row's room to its edge${desk ? ", a Mac's" : ''}",
      (t) async {
        await ready(t);
        Widget card(List<Widget> rows) => stage(
          Overlay.wrap(
            child: Center(
              child: SizedBox(
                width: 360,
                child: desk
                    ? GlassSizes.desktop(
                        child: GlassListSection(children: rows),
                      )
                    : GlassListSection(children: rows),
              ),
            ),
          ),
        );
        Future<Rect> put(String? error) async {
          await t.pumpWidget(
            card([
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'City',
                errorText: error,
              ),
            ]),
          );
          await t.pumpAndSettle();
          return t.getRect(find.byType(GlassTextField));
        }

        final alone = await put(null),
            row = await put(wrong),
            line = t.getRect(find.byType(EditableText)),
            words = t.getRect(find.text(wrong));
        // The words come where the field ends without them.
        expect(words.top - row.top, alone.height);
        expect(row.bottom - words.bottom, desk ? 8 : 15);
        expect(words.left, line.left);
      },
    );
  }

  for (final (name, control) in <(String, Widget Function(String? error))>[
    (
      'menu picker',
      (e) => GlassMenuPicker<String>(
        value: 'Lisbon',
        options: const ['Lisbon', 'Porto'],
        onChanged: (_) {},
        semanticLabel: 'City',
        errorText: e,
      ),
    ),
    (
      'date',
      (e) => GlassDatePicker(
        value: DateTime(2026, 12, 29),
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2028),
        semanticLabel: 'City',
        errorText: e,
      ),
    ),
    (
      'number',
      (e) => GlassNumberField(
        value: 2,
        onChanged: (_) {},
        semanticLabel: 'City',
        errorText: e,
      ),
    ),
  ]) {
    for (final desk in const [false, true]) {
      testWidgets('$name at the end of a row${desk ? ", a Mac's" : ''}', (
        t,
      ) async {
        await ready(t);
        final handle = t.ensureSemantics(),
            end = find.byWidgetPredicate(
              (w) => w.runtimeType == control(null).runtimeType,
            );
        Future<({Rect row, Rect title, Rect control})> put(
          String? error, {
          String? note,
        }) async {
          final list = GlassListSection(
            children: [
              GlassListRow(
                title: const Text('Row'),
                subtitle: note == null ? null : Text(note),
                trailing: control(error),
              ),
              const GlassListRow(title: Text('Next')),
            ],
          );
          await t.pumpWidget(
            stage(
              Overlay.wrap(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 360,
                    child: desk ? GlassSizes.desktop(child: list) : list,
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          return (
            row: t.getRect(find.byType(GlassListRow).first),
            title: t.getRect(find.text('Row')),
            control: t.getRect(end),
          );
        }

        for (final note in [null, 'A second line']) {
          final alone = await put(null, note: note),
              one = t.element(end),
              told = await put(wrong, note: note),
              words = t.getRect(find.text(wrong));
          // The words come where the row ends without them, with its room under them, and nothing over them moves.
          expect(told.title, alone.title);
          expect(told.control, alone.control);
          expect(t.element(end), same(one));
          expect(words.top, alone.row.bottom);
          expect(told.row.bottom - words.bottom, desk ? 8 : 15);
          expect(words.right, told.row.right - (desk ? 12 : 20));
          expect(invalid(t), isNotEmpty);
          // Many words take more lines, not more room beside the row's own.
          final long = await put('$wrong, ' * 8, note: note);
          expect(long.control, alone.control);
          expect(t.takeException(), isNull);
        }
        handle.dispose();
      });
    }
  }

  testWidgets('right to left the words start at the right', (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Overlay.wrap(
            child: const Center(
              child: SizedBox(
                width: 300,
                child: GlassTextField(errorText: 'خطأ'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getRect(find.text('خطأ')).right,
      t.getRect(find.byType(GlassTextField)).right - 16,
    );
  });
}
