import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a phone a page's large title, its cards and its other parts stand on one line: 16 points from the sides of a screen 402 wide, 20 of one
// 440 wide.
void main() {
  final w = StintWords(StintLanguage.en);

  for (final (width, margin) in const [(402.0, 16.0), (440.0, 20.0)]) {
    testWidgets('every page keeps ${margin.round()} points from the sides, ${width.round()} wide', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 4000);
      addTearDown(tester.view.reset);

      Future<void> open(String page) async {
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

      for (final (page, place) in const [
        ('today', Place.today),
        ('tasks', Place.tasks),
        ('projects', Place.projects),
        ('team', Place.projects),
        ('time', Place.time),
        ('report', Place.time),
        ('settings', Place.settings),
        ('detail', null),
        ('project', null),
      ]) {
        await open(page);
        if (place != null) {
          final titles = find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.place(place)));
          final left = [for (var i = 0; i < titles.evaluate().length; i++) tester.getRect(titles.at(i)).left].reduce((a, b) => a < b ? a : b);
          expect(left, closeTo(margin, .5), reason: 'title of $page');
        }
        // Its cards look alike: none of them has a shadow, as a list's has none.
        expect(tester.widgetList<GlassCard>(find.byType(GlassCard)).where((card) => card.shadow), isEmpty, reason: 'cards on $page');
        // What fills the page's width: the cards of its lists, the tiles and the search field.
        for (final (what, part) in [
          ('card', find.descendant(of: find.byType(GlassListSection), matching: find.byType(Column))),
          ('tile', find.byType(GlassStat)),
          ('search', find.byType(GlassSearchField)),
        ]) {
          if (part.evaluate().isEmpty) continue;
          final sides = [for (var i = 0; i < part.evaluate().length; i++) tester.getRect(part.at(i))];
          final left = sides.map((r) => r.left).reduce((a, b) => a < b ? a : b), right = sides.map((r) => r.right).reduce((a, b) => a > b ? a : b);
          expect((left, width - right), (margin, margin), reason: '$what on $page');
        }
      }
    });
  }
}
