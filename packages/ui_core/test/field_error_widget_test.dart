import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  Widget below({String? errorText, Widget? error}) => harness(
    Center(
      child: RawErrorBelow(
        errorText: errorText,
        error: error,
        errorBuilder: (context, error) => error,
        child: RawButton(
          onPressed: () {},
          builder: (context, states, child) => const Text('Delivery'),
        ),
      ),
    ),
  );

  testWidgets('a widget in place of an error text is not read beside it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      below(errorText: 'Pick one', error: const Text('Pick one')),
    );
    expect(
      tester.getSemantics(find.text('Delivery')),
      isSemantics(
        hint: 'Pick one',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    expect(find.bySemanticsLabel('Pick one'), findsNothing);
    semantics.dispose();
  });

  testWidgets('without an error text the widget is read itself', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(below(error: const Text('Pick one')));
    expect(
      tester.getSemantics(find.text('Delivery')),
      isSemantics(
        hint: '',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    expect(find.bySemanticsLabel('Pick one'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an empty error text marks the field and says nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final told = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        told.add(message);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    Widget field(String? error) => harness(
      Center(
        child: RawInputDecorator(
          labelText: 'Email',
          helperText: 'Work address',
          errorText: error,
          builder: (context, parts) => parts.control,
          child: RawButton(
            onPressed: () {},
            builder: (context, states, child) => const Text('Any'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(field(null));
    await tester.pumpWidget(field(''));
    await tester.pump(const Duration(seconds: 1));
    expect(told, isEmpty);
    expect(
      tester.getSemantics(find.text('Any')),
      isSemantics(
        hint: 'Work address',
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    semantics.dispose();
  });
}
