// An input group stands as tall as a text field in a row with it: its frame
// took the corner's inset round its line, and stood 7 taller than the
// fields beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  testWidgets(
    'one height with a text field',
    (tester) async {
      await tester.pumpWidget(
        NeumorphicApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 640,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Expanded(
                    child: NeumorphicInputGroup(
                      labelText: 'Budget',
                      suffix: 'h',
                      onChanged: (_) {},
                    ),
                  ),
                  Expanded(
                    child: NeumorphicTextField(
                      labelText: 'Client',
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final group = tester.getSize(find.byType(NeumorphicInputGroup));
      final field = tester.getSize(find.byType(NeumorphicTextField));
      expect(group.height, moreOrLessEquals(field.height, epsilon: 0.5));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );
}
