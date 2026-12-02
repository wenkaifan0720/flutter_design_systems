import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

// A field's label, help, error and hint take a widget beside the words: the
// widget is drawn in their place, and the words (or a Text's) are what a
// screen reader hears.
Future<void> _pump(WidgetTester t, Widget body) async {
  t.view.physicalSize = const Size(390, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, page) => FrostedHost(child: page!),
      home: FrostedScaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: body,
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

const _star = Key('star');

Widget _starred(String words) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Icon(Icons.star, key: _star, size: 12),
    Text(words),
  ],
);

void main() {
  testWidgets('a text field draws its label widget and is named by its words', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      FrostedTextField(
        label: _starred('Email'),
        labelText: 'Email',
        hint: const Text('you@example.com'),
        helper: const Text('We never share it'),
        onChanged: (_) {},
      ),
    );
    expect(find.byKey(_star), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('you@example.com'), findsOneWidget);
    expect(find.text('We never share it'), findsOneWidget);
    final drawn = t.getSemantics(find.byType(EditableText)).getSemanticsData();
    // The same words as plain Strings: the field reads the same.
    await _pump(
      t,
      FrostedTextField(
        labelText: 'Email',
        hintText: 'you@example.com',
        helperText: 'We never share it',
        onChanged: (_) {},
      ),
    );
    final words = t.getSemantics(find.byType(EditableText)).getSemanticsData();
    expect(drawn.label, words.label);
    expect(drawn.hint, words.hint);
    expect(drawn.label, startsWith('Email'));
    handle.dispose();
  });

  testWidgets("a Text label alone names the field by the Text's words", (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      FrostedTextField(label: const Text('City'), onChanged: (_) {}),
    );
    expect(find.text('City'), findsOneWidget);
    expect(t.getSemantics(find.byType(EditableText)).label, contains('City'));
    handle.dispose();
  });

  testWidgets('an error widget makes the field wrong and is drawn', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      FrostedTextField(
        labelText: 'Amount',
        error: _starred('Too high'),
        onChanged: (_) {},
      ),
    );
    expect(find.text('Too high'), findsOneWidget);
    expect(find.byKey(_star), findsOneWidget);
    final data = t.getSemantics(find.byType(EditableText)).getSemanticsData();
    expect(data.validationResult, SemanticsValidationResult.invalid);
    handle.dispose();
  });

  testWidgets('a select, a date field and a form field take label widgets', (
    t,
  ) async {
    await _pump(
      t,
      Column(
        children: [
          FrostedSelect<int>(
            label: const Text('Plan'),
            hint: const Text('Pick a plan'),
            options: const [FrostedSelectOption(1, Text('Basic'))],
            value: null,
            onChanged: (_) {},
          ),
          FrostedDateField(
            label: const Text('Due'),
            hint: const Text('Any day'),
            value: null,
            onChanged: (_) {},
          ),
          FrostedFormField(
            label: _starred('Notify me'),
            helper: const Text('By email'),
            child: FrostedSwitch(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Notify me',
            ),
          ),
          const FrostedInputOtp(
            label: Text('Code'),
            helper: Text('Sent by text'),
          ),
        ],
      ),
    );
    for (final words in [
      'Plan',
      'Pick a plan',
      'Due',
      'Any day',
      'Notify me',
      'By email',
      'Code',
      'Sent by text',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
  });
}
