// RawTextField.cursorOffset: Apple's two-device-pixel caret offset by
// default, the design system's own when given (a caret kept on whole pixels).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import '../behaviour_harness.dart';

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

Future<void> _pump(
  WidgetTester tester,
  Widget field, {
  double devicePixelRatio = 3,
}) async {
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    harness(Center(child: SizedBox(width: 300, child: field))),
  );
}

void main() {
  testWidgets('null: two device pixels to the left on iOS and macOS, none '
      'elsewhere', (tester) async {
    await _pump(tester, const RawTextField());
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    expect(
      _editable(tester).cursorOffset,
      apple ? const Offset(-2 / 3, 0) : null,
    );
  }, variant: TargetPlatformVariant.all());

  testWidgets(
    'a pixel as large as a logical one: the caret stays off the last '
    'letter',
    (tester) async {
      await _pump(tester, const RawTextField(), devicePixelRatio: 1);
      expect(_editable(tester).cursorOffset, const Offset(-1, 0));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('given, it places the caret on every platform', (tester) async {
    await _pump(tester, const RawTextField(cursorOffset: Offset.zero));
    expect(_editable(tester).cursorOffset, Offset.zero);
    await _pump(tester, const RawTextField(cursorOffset: Offset(1, 0)));
    expect(_editable(tester).cursorOffset, const Offset(1, 0));
  }, variant: TargetPlatformVariant.all());

  testWidgets('RawTextFormField passes it on', (tester) async {
    await _pump(tester, RawTextFormField(cursorOffset: Offset.zero));
    expect(_editable(tester).cursorOffset, Offset.zero);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  test('diagnostics name cursorOffset', () {
    final props = DiagnosticPropertiesBuilder();
    const RawTextField(cursorOffset: Offset.zero).debugFillProperties(props);
    expect(
      props.properties
          .firstWhere((p) => p.name == 'cursorOffset')
          .toDescription(),
      'Offset(0.0, 0.0)',
    );
  });
}
