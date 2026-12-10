// X-E2 of the round-2 audit: a part given its own error says it is invalid,
// as Carbon's text input does (`aria-invalid`).
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CarbonApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: SizedBox(width: 360, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _anyInvalid(WidgetTester tester) {
  var invalid = false;
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    if ((d.flagsCollection.isFocused != Tristate.none || d.value.isNotEmpty) &&
        d.validationResult == SemanticsValidationResult.invalid) {
      invalid = true;
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(CarbonApp)));
  return invalid;
}

void main() {
  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'radio group',
      (e) => CarbonRadioGroup<String>(
        semanticLabel: 'Delivery',
        options: const ['Pickup', 'Courier'],
        groupValue: 'Pickup',
        labelOf: (n) => n,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => CarbonTimeField(
        labelText: 'Reminder',
        value: const CarbonTime(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'file upload',
      (e) => CarbonFileUpload(
        buttonLabel: const Text('Choose file'),
        labelText: 'Attachment',
        onPressed: () {},
        files: const [],
        onRemoved: (_) {},
        errorText: e,
      ),
    ),
  ]) {
    testWidgets('a $name given an error shows it and says it is invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, build(null));
      expect(_anyInvalid(tester), isFalse);
      await _show(tester, build('Required'));
      expect(find.text('Required'), findsOneWidget);
      expect(_anyInvalid(tester), isTrue);
      semantics.dispose();
    });
  }

  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'radio group',
      (e) => CarbonRadioGroup<String>(
        semanticLabel: 'Delivery',
        options: const ['Pickup', 'Courier'],
        groupValue: 'Pickup',
        labelOf: (n) => n,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => CarbonTimeField(
        labelText: 'Reminder',
        value: const CarbonTime(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'file upload',
      (e) => CarbonFileUpload(
        buttonLabel: const Text('Choose file'),
        labelText: 'Attachment',
        onPressed: () {},
        files: const [],
        onRemoved: (_) {},
        errorText: e,
      ),
    ),
  ]) {
    testWidgets("a $name keeps the keyboard's focus as its error comes", (
      tester,
    ) async {
      await _show(tester, build(null));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(tester, build('Required'));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  }
}
