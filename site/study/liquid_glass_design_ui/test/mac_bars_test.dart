import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a desktop the bar of every page has one height, one middle line and one rhythm, and its edges are the content's.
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
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The panes of glass in what [bar] finds, from left to right.
  List<Rect> panes(WidgetTester tester, Finder bar) {
    final each = find.descendant(
      of: bar,
      matching: find.byWidgetPredicate((e) => e is GlassButtonGroup || e is GlassSegmentedControl || e is GlassSearchField || e is GlassMenuPicker || e is GlassTextField),
    );
    return [
      for (final e in each.evaluate())
        if (e.size!.width > 0) tester.getRect(find.byElementPredicate((other) => other == e)),
    ]..sort((a, b) => a.left.compareTo(b.left));
  }

  Finder key(String name) => find.bySemanticsLabel(RegExp('^${RegExp.escape(name)}'));
  Finder filters() => key(w.filters);
  Finder chip() => find.text(w.labelName(Label.review)).first;
  // Every page, how to get to it, how many panes its bar has and how wide its content is at the most.
  final pages = <String, (String, List<Finder Function()>, int, double)>{
    'Today': ('page=today', [], 1, 1200),
    'Tasks': ('page=tasks', [], 2, 1200),
    'Tasks, selecting': ('page=tasks', [() => key(w.select)], 3, 1200),
    'a task': ('page=detail', [], 2, 760),
    'a task, changed': ('page=detail', [chip], 3, 760),
    'a task, comments': ('page=comments', [], 2, 760),
    'a new task': ('page=tasks', [() => key(w.newTask)], 1, 760),
    'Time': ('page=time', [], 3, 1200),
    'Report': ('page=report', [], 3, 1200),
    'Settings': ('page=settings', [], 0, 760),
  };
  for (final size in const [Size(1440, 900), Size(2560, 1440)]) {
    for (final MapEntry(key: name, value: (query, taps, count, most)) in pages.entries) {
      testWidgets('the bar of $name at ${size.width.round()}', (tester) async {
        await open(tester, query, size);
        for (final tap in taps) {
          await tester.tap(tap().first, warnIfMissed: false);
          await tester.pumpAndSettle();
        }
        final bar = find.byType(GlassNavigationBar);
        expect(bar, findsOneWidget);
        final all = panes(tester, bar), split = tester.getRect(find.byType(GlassSidebar<Place>)).right;
        expect(all, hasLength(count));
        final room = size.width - split - 40, wide = room < most ? room : most, left = split + (size.width - split - wide) / 2;
        for (final pane in all) {
          expect(pane.height, 36, reason: '$pane');
          expect(pane.center.dy, 32, reason: '$pane');
        }
        for (var i = 1; i < all.length; i++) {
          final gap = all[i].left - all[i - 1].right;
          // Beside each other, or a title 12 from the keys at the start, or at different ends of the bar.
          expect(gap == 8 || gap >= 12, isTrue, reason: '$gap between ${all[i - 1]} and ${all[i]}');
        }
        // The first and the last of what stands in the bar are at the content's edges.
        final words = tester.getRect(find.descendant(of: bar, matching: find.byWidgetPredicate((e) => e is Text && e.style?.fontSize == 15)).first);
        final starts = [words, ...all].map((r) => r.left).reduce((a, b) => a < b ? a : b);
        expect(starts, closeTo(left, .01));
        if (all.isNotEmpty && all.last.right > left + wide / 2 + 200) expect(all.last.right, closeTo(left + wide, .01));
        // The title's two lines have their middle on the panes'.
        final titles = tester.getRect(
          find
              .ancestor(
                of: find.descendant(of: bar, matching: find.byWidgetPredicate((e) => e is Text && e.style?.fontSize == 15)).first,
                matching: find.byType(Column),
              )
              .first,
        );
        expect(titles.center.dy, closeTo(32, .51));
      }, variant: mac);
    }

    testWidgets("the sidebar's keys at ${size.width.round()} stand as the bar's", (tester) async {
      await open(tester, 'page=today', size);
      final keys = [
        for (final e in find.descendant(of: find.byType(GlassSidebar<Place>), matching: find.byType(GlassButton)).evaluate())
          tester.getRect(find.byElementPredicate((other) => other == e)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      for (final key in keys) {
        expect(key.size, const Size(36, 36));
        expect(key.center.dy, 32);
      }
      for (var i = 1; i < keys.length; i++) {
        expect(keys[i].left - keys[i - 1].right, 8);
      }
    }, variant: mac);

    testWidgets('the bar over Projects at ${size.width.round()}', (tester) async {
      await open(tester, 'page=projects', size);
      final all = panes(tester, find.byType(GlassNavigationBar));
      expect(all, hasLength(1));
      expect((all.single.height, all.single.center.dy), (36, 32));
    }, variant: mac);

    testWidgets('the two bars of a file at ${size.width.round()}', (tester) async {
      await open(tester, 'page=detail', size);
      final file = find.text('studio-map-v3.png');
      await tester.ensureVisible(file);
      await tester.tap(file);
      await tester.pumpAndSettle();
      final top = panes(tester, find.byType(GlassNavigationBar).last), foot = panes(tester, find.byType(GlassToolbar));
      expect(top.single, const Rect.fromLTWH(10, 14, 36, 36));
      expect(foot, hasLength(2));
      for (final pane in foot) {
        expect((pane.height, pane.bottom), (36, size.height - 14));
      }
      expect((foot.first.left, foot.last.right), (10, size.width - 10));
    }, variant: mac);
  }

  testWidgets('a filter that is on shows on its key, with no number over it, and is heard', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, 'page=tasks', const Size(1440, 900));
    final filter = find.byWidgetPredicate((e) => e is GlassButtonGroup && e.items.any((i) => i.selected));
    // What is seen: the count's room is there without it.
    Finder count() => find.text(w.filtersOn(1)).hitTestable();
    // The open tasks the page opens with are no filter.
    bool resets() => tester.widget<GlassButton>(find.widgetWithText(GlassButton, w.reset)).onPressed != null;
    expect(filter, findsNothing);
    expect(tester.getSemantics(filters()), isSemantics(label: w.filters, isButton: true));
    await tester.tap(filters());
    await tester.pumpAndSettle();
    expect(count(), findsNothing);
    expect(resets(), isFalse);
    for (final change in [w.statusName(TaskStatus.done), w.labelName(Label.review)]) {
      await tester.tap(find.text(change).last, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(count(), findsOneWidget, reason: change);
      expect(filter, findsOneWidget, reason: change);
      expect(find.descendant(of: find.byType(GlassNavigationBar), matching: find.byType(GlassBadge)), findsNothing);
      // Under the keys, not over them.
      expect(tester.getRect(find.text(w.filters)).top, greaterThan(tester.getRect(filter).bottom + 8));
      // Back to the open tasks.
      await tester.tap(find.text(w.reset));
      await tester.pumpAndSettle();
      expect(count(), findsNothing);
      expect(filter, findsNothing);
      expect(resets(), isFalse);
      expect(tester.widget<GlassSegmentedControl<TaskStatus>>(find.byType(GlassSegmentedControl<TaskStatus>)).value, TaskStatus.open);
    }
    await tester.tap(find.text(w.labelName(Label.review)).last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(500, 700));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(filters()), isSemantics(label: '${w.filters}, ${w.filtersOn(1)}', isButton: true, isSelected: true));
    handle.dispose();
  }, variant: mac);

  testWidgets('Save is there once something has changed, then says it is saved and goes', (tester) async {
    await open(tester, 'page=detail', const Size(1440, 900));
    expect(find.text(w.save), findsNothing);
    await tester.tap(chip(), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text(w.save));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(w.save), findsNothing);
    expect(find.text(w.saved), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text(w.saved), findsNothing);
  }, variant: mac);

  testWidgets('a comment is written 20 over the window\'s foot, its key on the field\'s last line', (tester) async {
    await open(tester, 'page=comments', const Size(1440, 900));
    final field = find.byType(GlassTextField), send = find.widgetWithIcon(GlassButton, CupertinoIcons.arrow_up);
    expect((tester.getRect(field).height, tester.getRect(field).bottom), (36, 880));
    expect(tester.getSize(send), const Size(28, 28));
    expect(tester.getCenter(send).dy, tester.getCenter(field).dy);
    await tester.enterText(field, 'One\ntwo\nthree');
    await tester.pumpAndSettle();
    expect(tester.getRect(field).bottom, 880);
    expect(tester.getCenter(send).dy, 862);
  }, variant: mac);
}
