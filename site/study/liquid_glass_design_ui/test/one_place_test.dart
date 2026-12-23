import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A control that changes the page keeps its place, whichever is chosen, and what a chart says over itself on a desktop keeps to its own card.
void main() {
  final w = StintWords(StintLanguage.en), mac = TargetPlatformVariant.only(TargetPlatform.macOS);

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

  const windows = [Size(1024, 720), Size(1440, 900), Size(1920, 1080), Size(2560, 1300)];
  // An iPad's, upright and on its side, all wide enough for a list beside the page.
  const pads = [Size(1024, 1366), Size(1366, 1024), Size(1032, 1376), Size(1376, 1032)];

  void stays<T extends Object>(String query, List<(T, String)> views, {bool pad = false}) => testWidgets('the control of $query stays where it is', (tester) async {
    for (final size in pad ? pads : windows) {
      for (final shown in [true, false]) {
        await tester.pumpWidget(const SizedBox());
        await open(tester, query, size);
        if (!shown) {
          await tester.tap(find.bySemanticsLabel(w.hideSidebar));
          await tester.pumpAndSettle();
        }
        final control = find.byType(GlassSegmentedControl<T>), before = tester.getRect(control);
        for (final (view, name) in views) {
          // Its words are there twice, once in bold.
          await tester.tap(find.descendant(of: control, matching: find.textContaining(name)).first, warnIfMissed: false);
          // Also while one page fades into the other.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 60));
          for (var i = 0; i < tester.widgetList(control).length; i++) {
            expect(tester.getRect(control.at(i)), before, reason: '$name on the way, $size, sidebar $shown');
            // On the page that fades out its lens stays where it was let go, too.
            expect(tester.widget<GlassSegmentedControl<T>>(control.at(i)).value, view, reason: '$name on the way, $size, sidebar $shown');
          }
          await tester.pumpAndSettle();
          expect(tester.widget<GlassSegmentedControl<T>>(control).value, view);
          expect(tester.getRect(control), before, reason: '$name, $size, sidebar $shown');
        }
      }
    }
  }, variant: pad ? TargetPlatformVariant.only(TargetPlatform.iOS) : mac);

  for (final pad in [false, true]) {
    stays<ProjectView>('page=projects', [(ProjectView.team, w.team), (ProjectView.projects, w.projects)], pad: pad);
    stays<TimeView>('page=time', [for (final v in TimeView.values.reversed) (v, w.timeView(v))], pad: pad);
  }
  stays<TaskView>('page=detail', [(TaskView.comments, w.comments), (TaskView.details, w.details)]);

  // The list is 340 wide, beside a sidebar of 220 on a desktop and of 280 on an iPad.
  for (final (query, view) in const [('page=projects', ProjectView.projects), ('page=team', ProjectView.team)]) {
    testWidgets("on a desktop Projects' control ends where the list's bar does, over $query", (tester) async {
      await open(tester, query, const Size(1440, 900));
      final control = find.byType(GlassSegmentedControl<ProjectView>);
      expect(tester.widget<GlassSegmentedControl<ProjectView>>(control).value, view);
      expect(tester.getRect(control).right, 220 + 340 - 10);
      await tester.tap(find.bySemanticsLabel(w.hideSidebar));
      await tester.pumpAndSettle();
      expect(tester.getRect(control).right, 340 - 10);
    }, variant: mac);

    testWidgets('on an iPad it is in the middle of the list, over $query', (tester) async {
      await open(tester, query, const Size(1194, 834));
      expect(tester.getCenter(find.byType(GlassSegmentedControl<ProjectView>)).dx, 280 + 340 / 2);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets("the team's card starts under the title however wide the window is", (tester) async {
    for (final size in const [Size(1440, 900), Size(2560, 1300)]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, 'page=team', size);
      final title = find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.place(Place.projects))).first;
      final card = tester.getRect(find.byWidgetPredicate((x) => '${x.runtimeType}' == '_MacRows'));
      expect(card.left, tester.getRect(title).left, reason: '$size');
      expect(card.width, lessThanOrEqualTo(1200));
    }
  }, variant: mac);

  testWidgets("a chart's words lie over its own heading, never over the card above", (tester) async {
    final cards = find.byWidgetPredicate((x) => const {'_MacCard', '_MacRows'}.contains('${x.runtimeType}'));
    for (final (query, charts) in const [
      ('page=project', [GlassLineChart]),
      ('page=time', [GlassBarChart]),
      ('page=report', [GlassHeatmap, GlassScatterChart]),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, query, const Size(1440, 900));
      for (final chart in charts) {
        await tester.ensureVisible(find.byType(chart));
        await tester.pumpAndSettle();
        final at = tester.getRect(find.byType(chart));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: at.center);
        await tester.pump();
        await mouse.moveTo(at.center + const Offset(3, 0));
        await tester.pumpAndSettle();
        final says = tester.getRect(find.byType(GlassChartCallout));
        final own = tester.getRect(find.ancestor(of: find.byType(chart), matching: cards).first);
        for (final (i, _) in tester.widgetList(cards).indexed) {
          final other = tester.getRect(cards.at(i));
          if (other.bottom <= own.top) expect(says.overlaps(other), isFalse, reason: '$chart: $says, $other');
        }
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    }
  }, variant: mac);
}
