// A RetroDesktopColumn stretched past its children by a least height (a window set to its neighbour's foot) measures a
// growing child again when that child's content grows: the column grows with it, and shrinks back.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

void main() {
  testWidgets('a grower whose content grows makes its column grow', (
    tester,
  ) async {
    final tall = ValueNotifier(false);
    addTearDown(tall.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        // A least height and no most, as a window laid at its neighbour's foot is given.
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: 300,
          minHeight: 0,
          maxHeight: double.infinity,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200),
            child: RetroDesktopColumn(
              gap: 10,
              children: [
                const SizedBox(height: 40),
                RetroDesktopGrow(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: tall,
                    builder: (context, on, _) => SizedBox(
                      key: const ValueKey('body'),
                      height: on ? 300 : 50,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Size column() => tester.getSize(find.byType(RetroDesktopColumn));
    Size body() => tester.getSize(find.byKey(const ValueKey('body')));
    expect(column().height, 200);
    expect(body().height, 150, reason: 'the grower takes the slack');
    tall.value = true;
    await tester.pump();
    expect(body().height, 300);
    expect(
      column().height,
      350,
      reason: 'the column measured the grown child again',
    );
    tall.value = false;
    await tester.pump();
    expect(column().height, 200);
    expect(body().height, 150);
  });
}
