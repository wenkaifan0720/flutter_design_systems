import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a field names its control, says its error and stars a '
      'required one', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeField(
            labelText: 'Volume',
            errorText: 'Too loud',
            required: true,
            child: PolariscopeSlider(value: 0.5, onChanged: (_) {}),
          ),
        ),
      ),
    );
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text(' *'), findsOneWidget);
    expect(find.text('Too loud'), findsOneWidget);
    final node = tester.getSemantics(find.byType(PolariscopeSlider));
    expect(node.label, contains('Volume'));
    expect(
      node.getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets('the old FieldFrame frames as PolariscopeField does', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          // The deprecated name is what this checks.
          // ignore: deprecated_member_use_from_same_package
          child: FieldFrame(
            label: 'Volume',
            window: PolariscopeSlider(value: 0.5, onChanged: (_) {}),
            helperText: 'Out loud',
            errorText: null,
            enabled: true,
          ),
        ),
      ),
    );
    expect(find.byType(PolariscopeField), findsOneWidget);
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('Out loud'), findsOneWidget);
  });
}
