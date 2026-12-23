import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/choice.dart' show GlassChoice;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A segmented control that changes what is under it is one control before, during and after the change: its pill slides, and it keeps the
// keyboard.
void main() {
  Future<StintWords> open(WidgetTester tester, String query, Size size, {bool arabic = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query${arabic ? '&lang=ar' : ''}'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    return StintWords(arabic ? StintLanguage.ar : StintLanguage.en);
  }

  // The pill of [control], on the page.
  Rect pill(WidgetTester tester, Finder control) {
    final lens = find.descendant(of: control, matching: find.byType(LensPane));
    return tester.widget<LensPane>(lens).motion.rect.shift(tester.getTopLeft(lens));
  }

  // Taps each of [names] in turn, and watches the pill go there; what [over] finds, the title over it, stays where it is, or glides from over the list to over the first card, 4 points on an iPad.
  Future<void> slides<T extends Object>(WidgetTester tester, List<String> names, String why, {Finder? over}) async {
    final control = find.byType(GlassSegmentedControl<T>), choice = find.descendant(of: control, matching: find.byType(GlassChoice));
    final element = tester.element(control), state = tester.state(choice), place = tester.getRect(control);
    for (final name in names) {
      final from = pill(tester, control).left;
      // Its words are there twice, once in bold.
      await tester.tap(find.descendant(of: control, matching: find.textContaining(name)).first, warnIfMissed: false);
      Offset start(Finder title) => Directionality.of(tester.element(title)) == TextDirection.rtl ? tester.getTopRight(title) : tester.getTopLeft(title);
      final way = <double>[from], title = [if (over != null) start(over)];
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 24));
        expect(control, findsOneWidget, reason: '$why: $name, frame $i');
        expect(
          find.descendant(of: control, matching: find.byType(LensPane)),
          findsOneWidget,
          reason: '$why: $name, frame $i',
        );
        expect(tester.getRect(control), place, reason: '$why: $name, frame $i');
        way.add(pill(tester, control).left);
        if (over != null) title.add(start(over));
      }
      await tester.pumpAndSettle();
      final to = pill(tester, control).left, all = (to - from).abs();
      expect(all, greaterThan(20), reason: '$why: $name has the pill');
      expect(way.where((x) => (x - from).abs() > 2 && (x - to).abs() > 2 && (x - from).abs() < all).length, greaterThan(3), reason: '$why: $name, on the way: $way');
      for (var i = 1; i < way.length; i++) {
        expect((way[i] - way[i - 1]).abs(), lessThan(all / 2), reason: '$why: $name, no leap: $way');
      }
      for (var i = 1; i < title.length; i++) {
        expect((title[i] - title[i - 1]).distance, lessThan(1.5), reason: '$why: $name, the title: $title');
      }
      expect((title.lastOrNull ?? Offset.zero) - (title.firstOrNull ?? Offset.zero), within(distance: 4.01, from: Offset.zero), reason: '$why: $name, the title: $title');
      expect(tester.element(control), same(element), reason: '$why: $name');
      expect(tester.state(choice), same(state), reason: '$why: $name');
    }
  }

  for (final (device, platform, size) in const [
    ('a phone', TargetPlatform.iOS, Size(402, 874)),
    ('an upright iPad', TargetPlatform.iOS, Size(820, 1180)),
    ('an iPad on its side', TargetPlatform.iOS, Size(1194, 834)),
    ('a desktop', TargetPlatform.macOS, Size(1440, 900)),
  ]) {
    for (final arabic in [false, true]) {
      final only = TargetPlatformVariant.only(platform), where = 'on $device${arabic ? ' in Arabic' : ''}';

      testWidgets('$where the pill slides between Projects and Team', (tester) async {
        final w = await open(tester, 'page=projects', size, arabic: arabic);
        final title = find.descendant(of: find.byType(GlassNavigationBar), matching: find.text(w.place(Place.projects))).first;
        await slides<ProjectView>(tester, [w.team, w.projects], 'projects', over: title);
      }, variant: only);

      // On its side it has the upright one's pages.
      if (size.width == 1194) continue;

      testWidgets('$where the pill slides between Timesheet and Report', (tester) async {
        final w = await open(tester, 'page=time', size, arabic: arabic);
        await slides<TimeView>(tester, [w.timeView(TimeView.report), w.timeView(TimeView.timesheet)], 'time');
      }, variant: only);

      testWidgets('$where the pill slides between Details and Comments', (tester) async {
        final w = await open(tester, 'page=detail', size, arabic: arabic);
        await slides<TaskView>(tester, [w.comments, w.details], 'detail');
      }, variant: only);

      testWidgets("$where the pill slides between a task's states in the filters", (tester) async {
        final w = await open(tester, 'page=tasks', size, arabic: arabic);
        final filters = find.bySemanticsLabel(RegExp('^${RegExp.escape(w.filters)}'));
        // Where the tabs leave the keys no room, it is in More.
        if (filters.evaluate().isEmpty) {
          await tester.tap(find.bySemanticsLabel(w.more).last);
          await tester.pumpAndSettle();
        }
        await tester.tap(filters.first);
        await tester.pumpAndSettle();
        await slides<TaskStatus>(tester, [w.statusName(TaskStatus.done), w.statusName(TaskStatus.open)], 'tasks');
      }, variant: only);
    }

    testWidgets('on $device the arrow keys go on changing Projects and Team', (tester) async {
      await open(tester, 'page=projects', size);
      final control = find.byType(GlassSegmentedControl<ProjectView>);
      ProjectView now() => tester.widget<GlassSegmentedControl<ProjectView>>(control).value;
      bool there() => FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<GlassSegmentedControl<ProjectView>>() != null;
      for (var i = 0; i < 40 && !there(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(there(), isTrue);
      for (final (key, view) in [
        (LogicalKeyboardKey.arrowRight, ProjectView.team),
        (LogicalKeyboardKey.arrowLeft, ProjectView.projects),
        (LogicalKeyboardKey.arrowRight, ProjectView.team),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(now(), view);
        expect(there(), isTrue, reason: '$view');
      }
      // Next comes what is under it.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(there(), isFalse);
      final next = FocusManager.instance.primaryFocus!.rect, own = tester.getRect(control);
      expect(next.top, greaterThan(own.top));
      expect(next.top, lessThan(own.bottom + 80), reason: 'the first thing under it: $next');
    }, variant: TargetPlatformVariant.only(platform));
  }

  // A window too low for either view.
  for (final (device, size) in const [('a phone', Size(402, 560)), ('an iPad', Size(1194, 560))]) {
    testWidgets('on $device the control over Projects goes with the page, and moves it', (tester) async {
      final w = await open(tester, 'page=projects', size);
      final control = find.byType(GlassSegmentedControl<ProjectView>), first = find.text('Northgate Arts Centre');
      final at = tester.getRect(control).topLeft, row = tester.getTopLeft(first);
      Offset gone() => tester.getRect(control).topLeft - at;
      await tester.drag(control, const Offset(0, -60), warnIfMissed: false);
      await tester.pumpAndSettle();
      final by = gone().dy;
      expect(by, lessThan(-20), reason: 'a finger on it scrolls the page');
      expect(tester.getTopLeft(first) - row, gone(), reason: 'with what is under it');
      expect(tester.widget<GlassSegmentedControl<ProjectView>>(control).value, ProjectView.projects);
      // The other view starts there, so nothing over it moves.
      await tester.tap(find.descendant(of: control, matching: find.text(w.team)).first, warnIfMissed: false);
      await tester.pump();
      expect(gone().dy, by);
      final card = find.text('Maya Reed'), under = tester.getTopLeft(card) - tester.getRect(control).topLeft;
      await tester.pumpAndSettle();
      expect(gone().dy, by);
      final page = tester.widget<SingleChildScrollView>(find.ancestor(of: card, matching: find.byType(SingleChildScrollView)).last);
      expect(tester.widget<GlassNavigationBar>(find.byType(GlassNavigationBar).last).controller, same(page.controller), reason: 'the bar goes with the page that shows');
      expect(tester.widget<GlassSegmentedControl<ProjectView>>(control).value, ProjectView.team, reason: 'a tap finds it where it has gone');
      await tester.sendEventToBinding(PointerScrollEvent(position: tester.getCenter(control), scrollDelta: const Offset(0, -400)));
      await tester.pumpAndSettle();
      expect(gone(), Offset.zero, reason: 'a wheel on it scrolls the page');
      expect(tester.getTopLeft(card) - at, under, reason: 'the team came as far down as the control was');
      // Under the bar, it comes back with the keyboard.
      await tester.sendEventToBinding(PointerScrollEvent(position: tester.getCenter(control), scrollDelta: const Offset(0, 400)));
      await tester.pumpAndSettle();
      expect(gone().dy, lessThan(-70));
      bool there() => FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<GlassSegmentedControl<ProjectView>>() != null;
      for (var i = 0; i < 40 && !there(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(gone().dy, greaterThan(-70), reason: 'the keyboard brings it back out');
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
