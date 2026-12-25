import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Windows wider than an iPad's: a page stops growing at 1376 points and stands in the middle, its bar with it.
void main() {
  final w = StintWords(StintLanguage.en), ar = StintWords(StintLanguage.forCode('ar'));
  final bar = find.byType(GlassNavigationBar);

  Future<void> open(WidgetTester tester, String query, Size size, {bool hide = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    if (hide) {
      await tester.tap(find.bySemanticsLabel(w.hideSidebar));
      await tester.pumpAndSettle();
    }
  }

  const sizes = [Size(1440, 900), Size(1920, 1080), Size(2560, 1440)];

  for (final size in sizes) {
    for (final hide in [false, true]) {
      testWidgets("${size.width} wide${hide ? ', the sidebar hidden' : ''}, the title and the first card start at one edge on every page", (tester) async {
        for (final (query, title) in [
          ('today', w.place(Place.today)),
          ('tasks', w.place(Place.tasks)),
          ('team', w.place(Place.projects)),
          ('time', w.place(Place.time)),
          ('report', w.place(Place.time)),
          ('settings', w.place(Place.settings)),
        ]) {
          await open(tester, 'page=$query', size, hide: hide);
          // The large title, not the small one that waits in the bar's middle.
          final large = [for (final text in find.descendant(of: bar, matching: find.text(title)).evaluate()) tester.getRect(find.byElementPredicate((e) => e == text))]
              .reduce((a, b) => a.top > b.top ? a : b);
          // Time's pages start with the key to the week before, the others with a section of a list, its margins outside its card.
          final first = switch (query) {
            'time' || 'report' => tester.getRect(find.bySemanticsLabel(w.previousWeek)).left,
            _ => tester.getRect(find.byType(GlassListSection).first).left + 20,
          };
          expect(large.left, moreOrLessEquals(first, epsilon: .5), reason: query);
          expect(large.height, greaterThan(34), reason: '$query: the large title');
        }
      });
    }

    testWidgets("${size.width} wide, a project's title is clear of the tabs along the top and of what it heads", (tester) async {
      await open(tester, 'page=project', size, hide: true);
      final tabs = tester.getRect(find.byType(GlassTabBar)), section = tester.getRect(find.byType(GlassListSection).last);
      final title = tester.getRect(find.descendant(of: bar, matching: find.text('Field guide')));
      expect(title.top, greaterThanOrEqualTo(tabs.bottom));
      for (final text in find.text('Riverside Nature Trust').evaluate()) {
        final heading = tester.getRect(find.byWidget(text.widget));
        // The same name in the list beside the page is not under this title.
        if (heading.left < section.left) continue;
        expect(heading.top, greaterThanOrEqualTo(title.bottom));
      }
    });
  }

  testWidgets("in a window wider than a page, Select mode's bar stands under the list, not at the window's edges", (tester) async {
    for (final size in sizes) {
      await open(tester, 'page=tasks', size);
      await tester.tap(find.bySemanticsLabel(w.select));
      await tester.pumpAndSettle();
      final list = tester.getRect(find.byType(GlassListSection).first), foot = find.byType(GlassToolbar);
      expect(
        tester.getRect(find.descendant(of: foot, matching: find.byType(GlassButtonGroup)).first).left,
        inInclusiveRange(list.left, list.left + 40),
        reason: '${size.width}',
      );
      expect(
        tester.getRect(find.descendant(of: foot, matching: find.byWidgetPredicate((e) => e is GlassMenu && e.items.isNotEmpty))).right,
        inInclusiveRange(list.right - 40, list.right),
        reason: '${size.width}',
      );
    }
  });

  testWidgets('right to left, the arrows back and forward turn round: the weeks of Time and the files of a task', (tester) async {
    Iterable<Icon> arrows() => tester
        .widgetList<Icon>(find.byType(Icon))
        .where((icon) => [CupertinoIcons.left_chevron, CupertinoIcons.right_chevron].any((arrow) => arrow.codePoint == icon.icon?.codePoint));
    for (final query in ['time', 'report']) {
      await open(tester, 'page=$query&lang=ar', sizes.first);
      expect(tester.getRect(find.bySemanticsLabel(ar.previousWeek)).left, greaterThan(tester.getRect(find.bySemanticsLabel(ar.nextWeek)).right));
      expect(arrows(), hasLength(2));
      expect(arrows().every((icon) => icon.icon!.matchTextDirection), isTrue, reason: query);
    }
    await open(tester, 'page=detail&lang=ar', const Size(1440, 1800));
    await tester.tap(find.text('خريطة-الاستوديو-٣.png'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(ar.previousFile), findsOneWidget);
    expect(arrows(), hasLength(2));
    expect(arrows().every((icon) => icon.icon!.matchTextDirection), isTrue);
  });
}
