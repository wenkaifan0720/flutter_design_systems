import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassTabBar;
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'support/stint.dart';

/// What a phone opens comes in over the page it was opened from, and goes off it again: neither is there at once.
void main() {
  setUpAll(loadFaces);
  const w = StintWords();

  /// Where [page] stands, frame by frame, until it stands still.
  Future<List<double>> ways(WidgetTester tester, Finder page) async {
    final ways = <double>[];
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (page.evaluate().isEmpty) continue;
      ways.add(tester.getTopLeft(page.first).dx);
    }
    return ways;
  }

  int between(List<double> ways) => ways.where((x) => x > 4 && x < 398).toSet().length;

  for (final (from, press, page) in [
    ('today', (StudioHost host) => host.go(Place.settings), SettingsPage),
    ('time', (StudioHost host) => host.go(Place.settings), SettingsPage),
    ('tasks', (StudioHost host) => host.open(host.c.data.tasks.first), TaskPage),
    ('today', (StudioHost host) => host.open(host.c.data.tasks.first), TaskPage),
    ('today', (StudioHost host) => host.openRoom('guide'), RoomPage),
    ('today', (StudioHost host) => host.openTalk('quill'), ChatPage),
    ('projects', (StudioHost host) => host.openRoom('guide'), RoomPage),
  ]) {
    testWidgets('$page comes in over $from and goes off it', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$from'));
      await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      final host = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!;
      final place = host.c.place, opened = find.byType(page);
      expect(opened, findsNothing);

      press(host);
      await tester.pump();
      expect(between(await ways(tester, opened)), greaterThan(8));
      expect(tester.getTopLeft(opened.first).dx, moreOrLessEquals(0, epsilon: .5));

      await tester.tap(find.bySemanticsLabel(w.back).last);
      await tester.pump();
      expect(between(await ways(tester, opened)), greaterThan(8));
      expect(opened, findsNothing);
      expect(host.c.place, place);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets("an iPad's places stay at Today as a talk opened there hides them and they come back", (tester) async {
    tester.view
      ..physicalSize = const Size(834, 1194)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=today'));
    await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    final host = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!;
    Future<void> stays() async {
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.widget<GlassTabBar>(find.byType(GlassTabBar)).index, Place.tabs.indexOf(Place.today));
      }
    }

    await host.openRoom('guide');
    await stays();
    expect(host.c.place, Place.projects);
    await tester.tap(find.bySemanticsLabel(w.back).last);
    await stays();
    expect(host.c.place, Place.today);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
