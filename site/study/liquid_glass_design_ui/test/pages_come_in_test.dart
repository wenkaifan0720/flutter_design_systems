import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// How one page comes in after another: they fade, all of a page as one, each where it stands.
void main() {
  final w = StintWords(StintLanguage.en);

  // In the face the app draws in: the test's own is so wide that an iPad's tabs would come in pages.
  setUpAll(
    () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
    }),
  );

  Future<void> open(WidgetTester tester, Size size, [String query = '']) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  // How much of [words] the fades round them let through.
  double shown(WidgetTester tester, String words) =>
      tester.widgetList<FadeTransition>(find.ancestor(of: find.text(words), matching: find.byType(FadeTransition))).fold(1, (all, fade) => all * fade.opacity.value);

  for (final (name, platform, size) in const [
    ('a desktop', TargetPlatform.macOS, Size(1440, 900)),
    ('an iPad on its side', TargetPlatform.iOS, Size(1376, 1032)),
    ('an upright iPad', TargetPlatform.iOS, Size(834, 1194)),
    ('a phone', TargetPlatform.iOS, Size(402, 874)),
  ]) {
    testWidgets('on $name every page fades into every other, all of it as one and in its place', (tester) async {
      await open(tester, size);
      final desktop = platform == TargetPlatform.macOS, columns = size.width >= 1024;
      // Words only that page has, at both its sides where it has two.
      List<String> own(Place place) => switch (place) {
        Place.today => ['Good morning, Maya', 'Running timer'],
        Place.tasks => desktop ? ['Due date', 'Assignee'] : ['Field guide · Nov\u00a020'],
        Place.projects => ['Trail signs', if (columns) 'Choose a project'],
        Place.time => ['Time entries'],
        Place.settings => ['Work week', 'Theme'],
      };
      List<Rect> places(Place place) => [for (final words in own(place)) tester.getRect(find.text(words))];
      final phone = size.width < 600, tabs = find.byType(phone ? GlassTabBar : (columns ? GlassSidebar<Place> : GlassTabBar));
      // A walk with each of the twenty ways from one place to another in it once.
      const walk = [0, 1, 2, 3, 4, 0, 2, 4, 1, 3, 0, 3, 1, 4, 2, 0, 4, 3, 2, 1, 0];
      double? pace;
      for (var i = 1; i < walk.length; i++) {
        final from = Place.values[walk[i - 1]], to = Place.values[walk[i]], why = '$from to $to';
        final stood = places(from);
        await tester.tap(find.descendant(of: tabs, matching: find.text(w.place(to))).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 96));
        expect(places(from), stood, reason: '$why: what goes stays where it stood');
        final coming = places(to);
        for (final words in own(to)) {
          expect(shown(tester, words), closeTo(pace ??= shown(tester, words), .001), reason: '$why: $words');
        }
        for (final words in own(from)) {
          expect(shown(tester, words), closeTo(1 - 96 / 260, .001), reason: '$why: $words');
        }
        await tester.pumpAndSettle();
        expect(places(to), coming, reason: '$why: what comes is in its place at once');
        expect(find.text(own(from).first), findsNothing, reason: why);
      }
      expect(pace, allOf(greaterThan(.5), lessThan(.9)));
    }, variant: TargetPlatformVariant.only(platform));
  }

  for (final (platform, size) in const [(TargetPlatform.macOS, Size(1440, 900)), (TargetPlatform.iOS, Size(1376, 1032))]) {
    testWidgets('one project fades into the next beside the list, which stays, on ${platform.name}', (tester) async {
      await open(tester, size, '?page=projects');
      // In the list, which comes after the page's own title.
      Finder row(String name) => find.descendant(of: find.byType(GlassSplitPage), matching: find.text(name)).last;
      await tester.tap(row('Workshop series'));
      await tester.pumpAndSettle();
      // Chosen, its name is heavier, and so a little wider.
      final before = tester.getTopLeft(row('Trail signs'));
      await tester.tap(row('Trail signs'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 96));
      expect(tester.getTopLeft(row('Trail signs')), before);
      // Both are there, each with a budget of its own to type in.
      final fields = tester.widgetList<GlassTextField>(find.byType(GlassTextField)).toList();
      expect([for (final field in fields) field.controller!.text], ['120', '60']);
      expect(fields[0].focusNode, isNot(same(fields[1].focusNode)));
      await tester.pumpAndSettle();
      expect(tester.widget<GlassTextField>(find.byType(GlassTextField)).controller!.text, '60');
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('with the sidebar hidden, Projects has Show Sidebar once, where the other pages have it', (tester) async {
    await open(tester, defaultTargetPlatform == TargetPlatform.iOS ? const Size(1376, 1032) : const Size(1440, 900));
    await tester.tap(find.bySemanticsLabel(w.hideSidebar));
    await tester.pumpAndSettle();
    final key = find.bySemanticsLabel(w.showSidebar), there = tester.getRect(key);
    await tester.tap(key);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(GlassSidebar<Place>), matching: find.text(w.place(Place.projects))));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(w.hideSidebar));
    await tester.pumpAndSettle();
    expect(tester.getRect(key), there);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.iOS}));
}
