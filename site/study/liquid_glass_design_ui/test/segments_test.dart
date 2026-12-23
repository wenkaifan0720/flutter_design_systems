import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A segmented control is as wide as its words want on every page, never stretched over a wide window, and a page's own views lie in the
// middle under its title; the team's in the middle of the 340 points where the list stands on Projects.
void main() {
  final w = StintWords(StintLanguage.en);
  final segments = find.byWidgetPredicate((widget) => widget is GlassSegmentedControl);

  Future<void> open(WidgetTester tester, String page, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1000);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  void asWideAsItsWords(WidgetTester tester, String where) {
    for (final element in segments.evaluate()) {
      final box = element.renderObject! as RenderBox;
      expect(box.size.width, lessThanOrEqualTo(box.getMaxIntrinsicWidth(double.infinity) + .1), reason: where);
    }
  }

  for (final width in const [402.0, 780.0, 1100.0, 1440.0]) {
    testWidgets('no segmented control is wider than its words want, ${width.round()} wide', (tester) async {
      // How many each page has: the task its views and its priority.
      for (final (page, count) in const [
        ('today', 0),
        ('tasks', 0),
        ('detail', 2),
        ('comments', 1),
        ('projects', 1),
        ('project', null),
        ('team', 1),
        ('time', 1),
        ('report', 1),
        ('settings', null),
      ]) {
        await open(tester, page, width);
        if (count != null) expect(segments, findsNWidgets(count), reason: '$page at $width');
        asWideAsItsWords(tester, '$page at $width');
        if (page == 'time' || page == 'team') {
          // The team's control stands over its page.
          final list = tester.getRect(find.ancestor(of: page == 'team' ? find.text('Maya Reed') : segments, matching: find.byType(Scrollable)).first);
          expect(tester.getCenter(segments).dx, closeTo(page == 'team' && width >= 1024 ? list.left + 170 : list.center.dx, .5), reason: '$page at $width');
        }
      }
      await open(tester, 'tasks', width);
      final filters = find.bySemanticsLabel(w.filters);
      if (filters.evaluate().isNotEmpty) {
        await tester.tap(filters.first);
        await tester.pumpAndSettle();
        expect(segments, findsOneWidget, reason: 'Filters at $width');
        asWideAsItsWords(tester, 'Filters at $width');
      }
    });
  }
}
