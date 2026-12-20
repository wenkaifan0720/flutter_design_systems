// The gaps either side of the current page's longer dot are the other
// dots' gaps, and the row is centred on its dots, under a pointer and a
// finger alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _row(int page, RawInput input) => PolariscopeApp(
  home: Center(
    child: Builder(
      builder: (context) => RawTapTargetScope(
        targets: RawTapTargets.of(context).copyWith(input: input),
        child: PolariscopePageDots(
          pageCount: 5,
          page: page,
          onPageChanged: (_) {},
        ),
      ),
    ),
  ),
);

void main() {
  for (final input in RawInput.values) {
    for (final page in [0, 2]) {
      testWidgets('dots evenly spaced round page ${page + 1} (${input.name})', (
        tester,
      ) async {
        await tester.pumpWidget(_row(page, input));
        await tester.pumpAndSettle();
        final dots = [
          for (final box in tester.renderObjectList<RenderBox>(
            find.descendant(
              of: find.byType(PolariscopePageDots),
              matching: find.byType(AnimatedContainer),
            ),
          ))
            box.localToGlobal(Offset.zero) & box.size,
        ]..sort((a, b) => a.left.compareTo(b.left));
        expect(dots, hasLength(5));
        expect(dots[page].width, greaterThan(dots[(page + 1) % 5].width));
        final gaps = [
          for (var i = 1; i < dots.length; i++)
            dots[i].left - dots[i - 1].right,
        ];
        for (final gap in gaps) {
          expect(gap, closeTo(gaps.first, 0.5), reason: '$gaps');
        }
        final row = tester.getRect(find.byType(PolariscopePageDots));
        expect(
          (dots.first.left + dots.last.right) / 2,
          closeTo(row.center.dx, 0.5),
        );
      });
    }
  }
}
