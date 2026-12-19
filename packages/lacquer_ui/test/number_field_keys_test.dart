// The − and + plates stand as tall as the well between them.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  testWidgets('the keys are as tall as the well', (tester) async {
    await tester.pumpWidget(
      LacquerApp(
        home: Center(
          child: LacquerNumberField(
            value: 45,
            min: 0,
            max: 600,
            onChanged: (_) {},
            semanticLabel: 'Estimate',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final painted = [
      for (final e
          in find
              .descendant(
                of: find.byType(LacquerNumberField),
                matching: find.byWidgetPredicate(
                  (w) => w is CustomPaint && w.painter != null,
                ),
              )
              .evaluate())
        tester.getSize(find.byWidget(e.widget)),
    ];
    // The well is the widest plate; the keys are the square ones.
    final well = painted.reduce((a, b) => a.width >= b.width ? a : b);
    final keys = [
      for (final s in painted)
        if (s.width == s.height) s,
    ];
    expect(well.height, 48);
    expect(keys, hasLength(2));
    for (final key in keys) {
      expect(key.height, well.height);
    }
  });
}
