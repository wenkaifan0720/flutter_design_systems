// A page whose body holds its own scroll view runs it down to the pane's
// foot: 24 of page under it cut its last row off in mid air, above a band of
// page, when the rows scrolled.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

void main() {
  testWidgets('a body that scrolls itself runs to the page foot', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CarbonApp(
        debugShowCheckedModeBanner: false,
        home: CarbonScreen(
          scroll: false,
          body: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    final page = tester.getRect(find.byType(CarbonScreen));
    final rows = tester.getRect(find.byType(Scrollable));
    expect(rows.bottom, page.bottom);
  });
}
