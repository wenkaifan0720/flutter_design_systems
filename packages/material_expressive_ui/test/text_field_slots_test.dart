/// The text field's 2.0 slots: widgets for its label, helper, error and
/// affixes (drawn in the field's type and colours, their words read with the
/// field), its own text style, and its place in a Form.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) => ExpressiveHost(
    theme: ExpressiveThemeData.baseline(),
    brightness: Brightness.light,
    child: app!,
  ),
  home: Center(child: SizedBox(width: 320, child: child)),
);

TextStyle? _drawn(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text).first).text.style;

void main() {
  testWidgets('a label, helper and affixes as widgets draw as their words', (
    tester,
  ) async {
    final first = TextEditingController(text: '12');
    final second = TextEditingController(text: '12');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpressiveTextField(
              controller: first,
              labelText: 'Amount',
              helperText: 'Per night',
              prefix: const Text(r'$'),
            ),
            ExpressiveTextField(
              controller: second,
              label: const Text('Amount 2'),
              helper: const Text('Per night 2'),
              prefix: const Text('€'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_drawn(tester, 'Amount 2'), _drawn(tester, 'Amount'));
    expect(_drawn(tester, 'Per night 2'), _drawn(tester, 'Per night'));
    expect(_drawn(tester, '€')?.color, _drawn(tester, r'$')?.color);
    // A Text label's words name the field (the prefix read after them, as
    // a String label and prefix are), a helper's are read with it.
    expect(
      tester.getSemantics(find.byType(EditableText).first).label,
      'Amount\n\$',
    );
    expect(
      tester.getSemantics(find.byType(EditableText).last),
      matchesSemantics(
        label: 'Amount 2\n€',
        hint: 'Per night 2',
        value: '12',
        isTextField: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
  });

  testWidgets('an error widget puts the field in its error state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpressiveTextField(labelText: 'A', errorText: 'Too long'),
            ExpressiveTextField(labelText: 'B', error: Text('Too short')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_drawn(tester, 'Too short'), _drawn(tester, 'Too long'));
    expect(_drawn(tester, 'B')?.color, _drawn(tester, 'A')?.color);
  });

  testWidgets('its text style over the field\'s type', (tester) async {
    final controller = TextEditingController(text: 'Bold');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        ExpressiveTextField(
          controller: controller,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.style.fontWeight, FontWeight.w700);
    expect(editable.style.fontSize, isNotNull);
  });

  testWidgets('a Form validates, saves and resets it', (tester) async {
    final form = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'ok');
    addTearDown(controller.dispose);
    String? saved;
    await tester.pumpWidget(
      _app(
        Form(
          key: form,
          child: ExpressiveTextField(
            controller: controller,
            labelText: 'Name',
            validator: (text) =>
                text == null || text.isEmpty ? 'Give a name' : null,
            onSaved: (text) => saved = text,
          ),
        ),
      ),
    );
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect(saved, 'ok');
    controller.text = '';
    await tester.pump();
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Give a name'), findsOneWidget);
    form.currentState!.reset();
    await tester.pumpAndSettle();
    expect(controller.text, 'ok');
    expect(find.text('Give a name'), findsNothing);
  });

  testWidgets('the app\'s own error comes before its validator\'s', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      _app(
        Form(
          key: form,
          child: ExpressiveTextField(
            labelText: 'Name',
            errorText: 'Taken',
            validator: (_) => 'Give a name',
          ),
        ),
      ),
    );
    form.currentState!.validate();
    await tester.pumpAndSettle();
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('Give a name'), findsNothing);
  });
}
