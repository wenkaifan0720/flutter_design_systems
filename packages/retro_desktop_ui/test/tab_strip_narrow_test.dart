// A strip of counted tabs in a narrow column: nothing overflows, and the open
// tab keeps its count.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(retroDesktopLoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [104.0, 120.0, 160.0, 200.0, 240.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('counted tabs fit, $width wide at $scale, '
            '${direction.name}', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 600);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            RetroDesktopApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: RetroDesktopTabBar(
                  tabs: const [Text('Today'), Text('Soon'), Text('Later')],
                  counts: const ['3', '4', '12'],
                  selectedIndex: 2,
                  onChanged: (_) {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final count = tester.getRect(find.text('12'));
          final strip = tester.getRect(find.byType(Scrollable).first);
          expect(count.left, greaterThanOrEqualTo(strip.left));
          expect(count.right, lessThanOrEqualTo(strip.right));
        });
      }
    }
  }
}
