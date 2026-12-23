import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// From 600 to 1,024 points the tabs along the top hold every place, so there is no sidebar, nor a button for one; what the sidebar's More
// has is on the pages. In the face the app draws in: the test's own is so wide that the tabs would go to the foot.
void main() {
  final w = StintWords(StintLanguage.en);

  setUpAll(
    () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
    }),
  );

  Future<void> open(WidgetTester tester, String query, Size size) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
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

  Finder said(String label) => find.bySemanticsLabel(label);
  final platforms = const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS});

  for (final size in const [Size(744, 1133), Size(820, 1180), Size(1023, 1366)]) {
    testWidgets('at ${size.width.round()} the tabs along the top are all there is', (tester) async {
      for (final page in const ['today', 'projects', 'team', 'time', 'settings', 'tasks']) {
        await open(tester, 'page=$page', size);
        expect(find.byType(GlassTabBar), findsOneWidget, reason: page);
        expect(said(w.showSidebar), findsNothing, reason: page);
        expect(find.byType(GlassSidebar<Place>), findsNothing, reason: page);
        // In the middle of the window, beside the keys a page has.
        expect(tester.getCenter(find.byType(GlassTabBar)).dx, closeTo(size.width / 2, .5), reason: page);
        for (final p in Place.values) {
          expect(
            find.descendant(of: find.byType(GlassTabBar), matching: find.text(w.place(p))),
            findsWidgets,
            reason: page,
          );
        }
      }
      // A page pushed inside a tab starts with Back.
      for (final page in const ['detail', 'project']) {
        await open(tester, 'page=$page', size);
        expect(said(w.showSidebar), findsNothing, reason: page);
        expect(
          tester.getRect(find.ancestor(of: said(w.back), matching: find.byType(GlassButtonGroup))).left,
          10,
          reason: page,
        );
      }
    }, variant: platforms);

    testWidgets("at ${size.width.round()} what the sidebar's More has is on the pages", (tester) async {
      await open(tester, 'page=today', size);
      expect(find.text(w.stopTimer), findsOneWidget);
      expect(find.text(w.switchTask), findsOneWidget);
      await tester.tap(said(w.takeTour));
      await tester.pumpAndSettle();
      expect(find.text(w.tour.first.$1), findsOneWidget);
      await open(tester, 'page=tasks', size);
      if (said(w.newTask).evaluate().isEmpty) {
        await tester.tap(said(w.more));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.bySemanticsLabel(w.newTask).last);
      await tester.pumpAndSettle();
      expect(said(w.back), findsOneWidget);
      expect(find.byType(GlassTextField), findsWidgets);
    }, variant: platforms);
  }

  testWidgets('a window that grows past 1,024 keeps its page and gets the sidebar', (tester) async {
    await open(tester, 'page=time', const Size(1000, 1180));
    expect(find.byType(GlassSidebar<Place>), findsNothing);
    tester.view.physicalSize = const Size(1376, 1032);
    await tester.pumpAndSettle();
    expect(find.byType(GlassSidebar<Place>), findsOneWidget);
    expect(find.text(w.place(Place.time)), findsWidgets);
    tester.view.physicalSize = const Size(1000, 1180);
    await tester.pumpAndSettle();
    expect(find.byType(GlassSidebar<Place>), findsNothing);
    expect(tester.widget<GlassTabBar>(find.byType(GlassTabBar)).index, Place.time.index);
  }, variant: platforms);
}
