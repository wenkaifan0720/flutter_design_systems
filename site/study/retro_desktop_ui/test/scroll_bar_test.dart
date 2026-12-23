// The task window's scroll bar stands beside the form, not over the ends of
// its fields.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

void main() {
  for (final rtl in [false, true]) {
    for (final width in const [320.0, 390.0, 820.0, 1160.0, 1440.0]) {
      testWidgets('at $width, ${rtl ? "right to left" : "left to right"}: '
          'the form ends before the scroll bar', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          StintRetroDesktop(
            launch: StintLaunch.fromUri(
              Uri.parse(
                'https://stint.example/?page=detail'
                '&dir=${rtl ? "rtl" : "ltr"}',
              ),
            ),
            repository: StintRepository(),
          ),
        );
        await tester.pumpAndSettle();
        final area = find.byType(RetroDesktopScrollArea);
        final window = tester.getRect(area);
        final fields = find.descendant(
          of: area,
          matching: find.byType(RetroDesktopTextField),
        );
        expect(fields, findsWidgets);
        for (final field in fields.evaluate()) {
          final box = tester.getRect(
            find.byElementPredicate((e) => e == field),
          );
          expect(
            rtl ? box.left - window.left : window.right - box.right,
            greaterThanOrEqualTo(16),
            reason: 'field $box, window $window',
          );
        }
      });
    }
  }
}
