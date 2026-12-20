// The chosen tab's plaque is open at its foot (its trim an arch): it stands
// on the bar's rule. Set 7 above it, it floated, its frame open onto
// nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the plaque stands on the rule (${brightness.name})', (
      tester,
    ) async {
      final theme = brightness == Brightness.light
          ? LacquerThemeData.light()
          : LacquerThemeData.dark();
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          theme: LacquerThemeData.light(),
          darkTheme: LacquerThemeData.dark(),
          brightness: brightness,
          home: LacquerScreen(
            body: LacquerTabBar<int>(
              semanticLabel: 'Views',
              value: 0,
              onChanged: (_) {},
              tabs: const [
                LacquerSegment(value: 0, label: Text('Details')),
                LacquerSegment(value: 1, label: Text('Comments')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(LacquerTabBar<int>));
      final plaque = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == theme.colors.lacquer,
      );
      expect(plaque, findsOneWidget);
      // The rule is the bar's bottom [stroke]; the plaque's foot meets it.
      expect(tester.getRect(plaque).bottom, bar.bottom - theme.stroke);
    });
  }
}
