import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final input in RawInput.values) {
    testWidgets('a 32 px bead uses the ambient ${input.name} target', (
      tester,
    ) async {
      final theme = GlossThemeData.light().copyWith(
        tapTargets: RawTapTargets(input: input),
      );
      await tester.pumpWidget(
        GlossApp(
          theme: theme,
          home: Center(
            child: GlossIconButton(
              icon: const Icon(IconData(0x78)),
              tooltip: 'Close',
              onPressed: () {},
              style: GlossIconButton.styleFrom(
                fixedSize: const Size.square(32),
              ),
            ),
          ),
        ),
      );
      final extent = input == RawInput.touch ? 40.0 : 32.0;
      expect(tester.getSize(find.byType(GlossIconButton)), Size.square(extent));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
  for (final direction in TextDirection.values) {
    testWidgets(
      'choice sizes and hit areas follow the app in ${direction.name}',
      (tester) async {
        final style = GlossStyle.from(
          fixedSize: const Size.square(28),
          side: const BorderSide(width: 2),
          borderRadius: BorderRadius.circular(12),
        );
        await tester.pumpWidget(
          GlossApp(
            theme: GlossThemeData.light().copyWith(
              checkboxStyle: style,
              radioStyle: style,
              switchStyle: style,
            ),
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlossCheckbox(value: true, onChanged: (_) {}),
                    GlossRadio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
                    GlossSwitch(value: true, onChanged: (_) {}),
                  ],
                ),
              ),
            ),
          ),
        );
        for (final control in [
          find.byType(GlossCheckbox),
          find.byType(GlossRadio<int>),
          find.byType(GlossSwitch),
        ]) {
          final paint = find.descendant(
            of: control,
            matching: find.byType(CustomPaint),
          );
          expect(tester.getSize(paint.first), const Size.square(28));
          final target = tester.getSize(control);
          expect(target.width, greaterThanOrEqualTo(40));
          expect(target.height, greaterThanOrEqualTo(40));
        }
      },
    );
  }
}
