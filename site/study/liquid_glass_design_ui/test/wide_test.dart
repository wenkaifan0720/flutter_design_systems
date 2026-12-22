import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The wide window, against an iPad's tab view with .sidebarAdaptable (iPadOS 27.2, iPad Pro 13-inch): a sidebar from 1024 points, the tabs
// along the top from 600, Tasks' keys in one glass with the search in the bar, folded into a key where the tabs leave too little room.
void main() {
  final w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester tester, String query, Size size) async {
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

  testWidgets('from 1024 points the tabs are a sidebar, and Hide Sidebar puts them along the top', (tester) async {
    await open(tester, 'page=today', const Size(1376, 1032));
    expect(tester.getRect(find.byType(GlassSidebar<Place>)).width, 280);
    expect(find.byType(GlassTabBar), findsNothing);
    // The page's column starts after the sidebar, its large title 20 in.
    expect(tester.getRect(find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.place(Place.today))).last).left, greaterThanOrEqualTo(280 + 16));
    await tester.tap(said('Hide Sidebar'));
    await tester.pumpAndSettle();
    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(said('Show Sidebar'), findsOneWidget);
    expect(tester.getCenter(find.byType(GlassTabBar)).dx, closeTo(1376 / 2, 1));
  });

  testWidgets("Tasks' search is in the bar where the tabs leave room for it, 240 by 44", (tester) async {
    await open(tester, 'page=tasks', const Size(1376, 1032));
    final field = tester.getRect(find.byType(GlassSearchField));
    expect(field.size, const Size(240, 44));
    expect(field.right, 1376 - 10);
    // With the sidebar hidden the keys keep clear of the tabs along the top.
    await tester.tap(said('Hide Sidebar'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GlassButtonGroup).first).left, greaterThan(tester.getRect(find.byType(GlassTabBar)).right));
  });

  testWidgets('where the tabs along the top leave too little room the search folds into a key, which opens a field of 280 in their place', (tester) async {
    // (The test's font is wider than Roboto: these are the sizes where its tabs leave the room an iPad's leave at 1032 and 700 points.)
    await open(tester, 'page=tasks', const Size(1000, 1180));
    expect(find.byType(GlassSearchField), findsNothing);
    final strip = tester.getRect(find.byType(GlassTabBar)), keys = tester.getRect(find.byType(GlassButtonGroup).first);
    expect(strip.center.dx, closeTo(500, 1));
    expect(keys.left, greaterThan(strip.right));
    await tester.tap(said(w.search));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GlassSearchField)).width, 280);
    expect(find.byType(GlassTabBar), findsNothing);
    // Left empty, it folds back as the keyboard leaves it.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.byType(GlassSearchField), findsNothing);
    expect(find.byType(GlassTabBar), findsOneWidget);
  });

  testWidgets("where the tabs along the top leave too little room, they stay in the middle and Tasks' keys go into More from the end", (tester) async {
    // (The test's font is wider than Roboto: its five tabs take 734 points, and under 1000 they go along the foot.)
    await open(tester, 'page=tasks', const Size(1000, 1180));
    final strip = tester.getRect(find.byType(GlassTabBar)), bar = find.byType(GlassNavigationBar);
    expect(strip.center.dx, moreOrLessEquals(500, epsilon: .5));
    final more = find.descendant(of: bar, matching: find.byType(GlassMenu));
    expect(more, findsOneWidget);
    expect(tester.getRect(more).left, greaterThan(strip.right));
    for (final key in find.descendant(of: bar, matching: find.byType(GlassButtonGroup)).evaluate()) {
      expect(tester.getRect(find.byWidget(key.widget)).left, greaterThan(strip.right));
    }
    // With room, the three keys and no More (the strip as wide, Show Sidebar first).
    await open(tester, 'page=tasks', const Size(1240, 1180));
    await tester.tap(said(w.hideSidebar));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.byType(GlassMenu)), findsNothing);
    expect(tester.getCenter(find.byType(GlassTabBar)).dx, moreOrLessEquals(620, epsilon: .5));
  });

  testWidgets("on a wide window Today's two buttons hug their words", (tester) async {
    await open(tester, 'page=today', const Size(820, 1180));
    final stop = tester.getRect(find.ancestor(of: find.text(w.stopTimer), matching: find.byType(GlassButton)).first);
    expect(stop.width, lessThan(200));
  });

  testWidgets('at 200% the tabs along the top never cover a key of the bar; where they and Tasks\' keys can\'t both fit, they go along the foot', (tester) async {
    final shown = <String>[];
    for (final page in ['tasks', 'today']) {
      for (final width in [600.0, 800.0, 1000.0, 1100.0, 1240.0, 1376.0]) {
        await tester.pumpWidget(const SizedBox());
        await open(tester, 'page=$page&scale=2', Size(width, 1180));
        // From 1024 points the tabs are a sidebar until Hide Sidebar puts them along the top, however little room they leave.
        if (width >= 1024) {
          await tester.tap(said(w.hideSidebar));
          await tester.pumpAndSettle();
        }
        final tabs = tester.getRect(find.byType(GlassTabBar));
        final top = tabs.top < 100;
        shown.add(top ? 'top' : 'foot');
        if (!top) continue;
        expect(tabs.left, greaterThanOrEqualTo(0), reason: '$page $width');
        expect(tabs.right, lessThanOrEqualTo(width), reason: '$page $width');
        final keys = find.descendant(of: find.byType(GlassNavigationBar), matching: find.byType(GlassButtonGroup));
        for (final key in keys.evaluate()) {
          expect(tabs.overlaps(tester.getRect(find.byWidget(key.widget))), isFalse, reason: '$page $width');
        }
      }
    }
    // Both happen, and the narrowest has its tabs along the foot.
    expect(shown, containsAll(['top', 'foot']));
    expect(shown.first, 'foot');
  });
  testWidgets("Today's Search and Help keys grow with the text as an iPad's do: Search 40, 43.5 and 46 wide, Help 36 at every size", (tester) async {
    for (final (scale, search, ink) in [(1.0, 40.0, 21.0), (19 / 17, 43.5, 23.47), (21 / 17, 46.0, 25.94), (2.0, 46.0, 25.94)]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'page=today&scale=$scale', const Size(1376, 1032));
      expect(tester.getSize(said(w.commands)).width, closeTo(search, .1), reason: '$scale');
      expect(tester.getSize(said(w.takeTour)), const Size(36, 36), reason: '$scale');
      // The magnifier as large as an iPad's: 21 points at the usual size, 26 from xxLarge.
      final glyph = find.descendant(of: said(w.commands), matching: find.byType(CustomPaint)).last;
      expect(tester.getSize(glyph).height, closeTo(ink, .01), reason: '$scale');
    }
  });

  testWidgets("on a wide window Switch task and Add entry open as an iPad's form sheet: 580 wide, in the middle of the window", (tester) async {
    for (final (query, key) in [('page=today', 'Switch task'), ('page=time', 'Add entry')]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, query, const Size(1376, 1032));
      await tester.tap(said(key));
      await tester.pumpAndSettle();
      // Its close key at its top start corner, where an iPad's is (412, 200): a card in the middle, not one on
      // the window's foot.
      final close = tester.getRect(said('Cancel').last);
      expect(close.left, closeTo(412, 12), reason: key);
      expect(close.top, closeTo(200, 16), reason: key);
    }
  });

  testWidgets("a tap on the sidebar beside Tasks' Filters closes them and chooses no place", (tester) async {
    await open(tester, 'page=tasks', const Size(1376, 1032));
    for (final at in [const Offset(140, 700), tester.getCenter(said('Time'))]) {
      await tester.tap(find.bySemanticsLabel(RegExp('^Filters')));
      await tester.pumpAndSettle();
      expect(find.text('Sort by'), findsOneWidget);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(find.text('Sort by'), findsNothing, reason: 'tapped at $at');
      expect(find.byType(GlassSearchField), findsOneWidget, reason: 'still on Tasks');
    }
  });

  // The sidebar's head as Passwords': More 12 before Hide Sidebar, both circles of glass 44 across, 8 from the top, 10 from the end.
  testWidgets("the sidebar's head holds More before Hide Sidebar, as Passwords' does, mirrored right to left and in place at 200%", (tester) async {
    await open(tester, 'page=today', const Size(1376, 1032));
    expect(tester.getRect(said(w.more)), const Rect.fromLTWH(170, 8, 44, 44));
    expect(tester.getRect(said(w.hideSidebar)), const Rect.fromLTWH(226, 8, 44, 44));
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'page=today&scale=2', const Size(1376, 1032));
    expect(tester.getRect(said(w.more)), const Rect.fromLTWH(170, 8, 44, 44));
    expect(tester.getRect(said(w.hideSidebar)), const Rect.fromLTWH(226, 8, 44, 44));
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'page=today&lang=ar', const Size(1376, 1032));
    final ar = StintWords(StintLanguage.forCode('ar'));
    expect(tester.getRect(said(ar.hideSidebar)), const Rect.fromLTWH(1376 - 280 + 10, 8, 44, 44));
    expect(tester.getRect(said(ar.more)), const Rect.fromLTWH(1376 - 280 + 66, 8, 44, 44));
  });

  testWidgets('More opens the menu of a finger, as on an iPad, and each of its rows works from any place', (tester) async {
    Future<void> choose(String query, String row) async {
      await tester.pumpWidget(const SizedBox());
      await open(tester, query, const Size(1376, 1032));
      await tester.tap(said(w.more));
      await tester.pumpAndSettle();
      for (final name in [w.newTask, w.switchTask, w.takeTour]) {
        expect(find.text(name), findsOneWidget, reason: '$name in More on $query');
      }
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.text(w.takeTour), findsNothing, reason: 'More closed');
    }

    // New task, from Time: Tasks, a new task open.
    await choose('page=time', w.newTask);
    expect(find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.newTask)), findsWidgets);
    // Switch task, from Settings: the sheet of tasks, as Today's key opens it.
    await choose('page=settings', w.switchTask);
    expect(tester.getRect(said('Cancel').last).left, closeTo(412, 12));
    // Take the tour, from Tasks: Today, at the tour's first tip.
    await choose('page=tasks', w.takeTour);
    expect(find.text(w.tour[0].$1), findsOneWidget);
    expect(find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.place(Place.today))), findsWidgets);
  });

  testWidgets('with no timer running More offers Start a timer, as Today does then', (tester) async {
    await open(tester, 'page=today', const Size(1376, 1032));
    await tester.tap(find.text(w.stopTimer));
    await tester.pumpAndSettle();
    final shown = find.text(w.startTimer).evaluate().length;
    await tester.tap(said(w.more));
    await tester.pumpAndSettle();
    expect(find.text(w.startTimer).evaluate().length, shown + 1);
    expect(find.text(w.switchTask), findsNothing);
  });
  testWidgets('a page pushed inside a tab hides the tabs along the top, Show Sidebar before Back, and they come back after it', (tester) async {
    for (final (size, hide) in [(const Size(1376, 1032), true), (const Size(1000, 1180), false)]) {
      await open(tester, 'page=tasks', size);
      if (hide) {
        await tester.tap(said('Hide Sidebar'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(GlassTabBar), findsOneWidget);
      await tester.tap(find.text('Proof the studio map').first);
      await tester.pump();
      // Gone at once, as the page comes, as an iPad's tab bar goes from a page pushed with it hidden.
      expect(find.byType(GlassTabBar), findsNothing, reason: '$size');
      await tester.pumpAndSettle();
      expect(find.byType(GlassTabBar), findsNothing, reason: '$size');
      expect(find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.details)), findsWidgets);
      // Show Sidebar, the first key of the tabs along the top, comes first, the sidebar hidden or not yet out over the page.
      expect(tester.getRect(said(w.showSidebar)).right, lessThan(tester.getRect(said(w.back)).left));
      await tester.tap(said(w.back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Not while the page under it comes back.
      expect(find.byType(GlassTabBar), findsNothing, reason: '$size');
      await tester.pumpAndSettle();
      expect(find.byType(GlassTabBar), findsOneWidget, reason: '$size');
    }
    // With the sidebar shown nothing changes: no tabs along the top, no key for the sidebar.
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'page=tasks', const Size(1376, 1032));
    await tester.tap(find.text('Proof the studio map').first);
    await tester.pumpAndSettle();
    expect(find.byType(GlassSidebar<Place>), findsOneWidget);
    expect(said(w.showSidebar), findsNothing);
  });

  testWidgets(
    'under 1024 points the tabs along the top keep Show Sidebar, which brings the sidebar over the page; a tap on the shade, Hide Sidebar or a place sends it back',
    (tester) async {
      // (The test's font is wider than Roboto: its five tabs go to the foot under 1000 points.)
      for (final size in const [Size(1000, 1180), Size(1020, 1366)]) {
        await open(tester, 'page=tasks', size);
        final strip = tester.getRect(find.byType(GlassTabBar));
        expect(find.byType(GlassSidebar<Place>), findsNothing);
        await tester.tap(said(w.showSidebar));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(GlassSidebar<Place>)), Rect.fromLTWH(0, 0, 280, size.height), reason: '$size');
        // The page stays where it was, under the shade.
        expect(tester.getRect(find.byType(GlassTabBar)), strip, reason: '$size');
        await tester.tapAt(Offset(size.width - 60, size.height / 2));
        await tester.pumpAndSettle();
        expect(find.byType(GlassSidebar<Place>), findsNothing, reason: '$size');
        await tester.tap(said(w.showSidebar));
        await tester.pumpAndSettle();
        await tester.tap(said(w.hideSidebar));
        await tester.pumpAndSettle();
        expect(find.byType(GlassSidebar<Place>), findsNothing, reason: '$size');
        await tester.tap(said(w.showSidebar));
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(of: find.byType(GlassSidebar<Place>), matching: find.text(w.place(Place.time))));
        await tester.pumpAndSettle();
        expect(find.byType(GlassSidebar<Place>), findsNothing, reason: '$size');
        expect(tester.widget<GlassTabBar>(find.byType(GlassTabBar)).index, Place.time.index, reason: '$size');
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets("Tasks' keys that go into More share its glass, and Filters there says how many are on, as its badge did in the bar", (tester) async {
    final bar = find.byType(GlassNavigationBar);
    Finder group() => find.ancestor(
      of: find.descendant(of: bar, matching: find.byType(GlassMenu)),
      matching: find.byType(GlassButtonGroup),
    );
    // Filters and More on one capsule (the test's wide font leaves an iPad's room for them here, with the sidebar hidden).
    await open(tester, 'page=tasks', const Size(1160, 1180));
    await tester.tap(said(w.hideSidebar));
    await tester.pumpAndSettle();
    // Filters' label carries its count.
    expect(find.descendant(of: group(), matching: said(w.filters)), findsNothing);
    expect(tester.widget<GlassButtonGroup>(group()).items.length, 2);
    expect(find.descendant(of: group(), matching: find.bySemanticsLabel(RegExp('^${w.filters}'))), findsOneWidget);
    // Heard as its row in More reads, the badge's count not heard again.
    final key = tester.getSemantics(find.descendant(of: group(), matching: find.bySemanticsLabel(RegExp('^${w.filters}'))).first);
    expect(key.label, '${w.filters}, ${w.filtersOn(1)}');
    expect(key.value, isEmpty);
    // More alone, Filters in its menu with the count under it: the open tasks are one filter.
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'page=tasks', const Size(1000, 1180));
    expect(tester.widget<GlassButtonGroup>(group()).items.length, 1);
    await tester.tap(said(w.more));
    await tester.pumpAndSettle();
    expect(find.text(w.filters), findsOneWidget);
    expect(find.text(w.filtersOn(1)), findsOneWidget);
    // With every task shown, nothing is on, and nothing is said.
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'page=tasks&status=all', const Size(1000, 1180));
    await tester.tap(said(w.more));
    await tester.pumpAndSettle();
    expect(find.text(w.filters), findsOneWidget);
    expect(find.text(w.filtersOn(1)), findsNothing);
  });
}
