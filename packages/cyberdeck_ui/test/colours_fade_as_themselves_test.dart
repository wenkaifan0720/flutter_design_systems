// A tab that is chosen no longer fades out in its own yellow. Its fill went to a clear black, so that on the way it was
// olive and grey.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final theme in [CyberdeckThemeData.light(), CyberdeckThemeData.dark()]) {
    testWidgets('the tabs of a change, in ${theme.colors.brightness.name}', (
      tester,
    ) async {
      final chosen = ValueNotifier(0);
      addTearDown(chosen.dispose);
      await tester.pumpWidget(
        CyberdeckApp(
          theme: theme,
          home: Align(
            alignment: Alignment.topLeft,
            child: ValueListenableBuilder(
              valueListenable: chosen,
              builder: (context, index, _) => CyberdeckTabBar(
                tabs: const [Text('Overview'), Text('Activity')],
                selectedIndex: index,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Color fillOf(String name) =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.ancestor(
                                of: find.text(name),
                                matching: find.byType(CyberdeckSurface),
                              ),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as ShapeDecoration)
              .color!;
      final yellow = theme.colors.fill;
      expect(fillOf('OVERVIEW'), yellow);
      chosen.value = 1;
      var between = 0;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        for (final name in ['OVERVIEW', 'ACTIVITY']) {
          final fill = fillOf(name);
          if (fill.a < .05 || fill.a > .95) continue;
          between++;
          expect(fill.r, moreOrLessEquals(yellow.r, epsilon: .02));
          expect(fill.g, moreOrLessEquals(yellow.g, epsilon: .02));
          expect(fill.b, moreOrLessEquals(yellow.b, epsilon: .02));
        }
      }
      expect(between, greaterThan(4));
      await tester.pumpAndSettle();
      expect(fillOf('ACTIVITY'), yellow);
      expect(fillOf('OVERVIEW').a, 0);
    });
  }
}
