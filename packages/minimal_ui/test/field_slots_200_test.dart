// 2.0's field slots: a text field's label, hint, helper, error and suffix
// take widgets beside the strings (a screen reader hears the strings, else
// the widgets' words); `style` dresses the box and `textStyle` the bare
// register's words.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

void main() {
  final light = MinimalThemeData.standard();

  testWidgets('a label widget stands over the box and names the field', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      columnHost(const MinimalTextField(label: Text('Email'))),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(
      tester.getRect(find.text('Email')).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(EditableText)).top),
    );
    expect(find.bySemanticsLabel(RegExp('Email')), findsWidgets);
    semantics.dispose();
  });

  testWidgets('a hint widget shows while the field is empty', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      columnHost(
        MinimalTextField(
          controller: controller,
          hint: const Text('you@site', key: ValueKey('hint')),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('hint')), findsOneWidget);
    controller.text = 'a';
    await tester.pump();
    expect(find.byKey(const ValueKey('hint')), findsNothing);
  });

  testWidgets('an error widget shows, turns the rule and is announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      columnHost(
        const MinimalTextField(
          labelText: 'Email',
          error: Text('Enter an email'),
        ),
      ),
    );
    expect(find.text('Enter an email'), findsOneWidget);
    // The field says it, once.
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(
        label: 'Email',
        hint: 'Enter an email',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    expect(find.bySemanticsLabel('Enter an email'), findsNothing);
    final face = tester.widget(
      find
          .descendant(
            of: find.byType(MinimalTextField),
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
            ),
          )
          .first,
    );
    final box = (face as dynamic).decoration as BoxDecoration;
    expect((box.border! as Border).top.color, light.destructive);
    semantics.dispose();
  });

  testWidgets('a helper widget and a suffix widget show', (tester) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalTextField(
          helper: Text('We never share it'),
          suffix: Text('min'),
        ),
      ),
    );
    expect(find.text('We never share it'), findsOneWidget);
    expect(find.text('min'), findsOneWidget);
  });

  testWidgets("style dresses the box; textStyle the bare register's words", (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const Column(
          children: [
            MinimalTextField(
              key: ValueKey('boxed'),
              style: MinimalStyle(
                fixedSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
            ),
            MinimalTextField(
              bare: true,
              textStyle: TextStyle(fontSize: 30),
              hintText: 'Title',
            ),
          ],
        ),
      ),
    );
    final face = find
        .descendant(
          of: find.byKey(const ValueKey('boxed')),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'MinimalAnimatedBox',
          ),
        )
        .first;
    expect(tester.getSize(face).height, 48);
    final bare = tester.widget<EditableText>(find.byType(EditableText).last);
    expect(bare.style.fontSize, 30);
  });
}
