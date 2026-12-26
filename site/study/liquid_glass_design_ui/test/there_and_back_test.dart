import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassSidebar, GlassTabBar;
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

import '../../../../packages/liquid_glass_design_ui/test/roboto.dart';

// What a row opens, and the way back. By keyboard one goes on at the back key, and then at the row; the list is where it was, for a finger and a
// mouse too, which see no ring.
void main() {
  final w = StintWords(StintLanguage.en);
  const desktop = (TargetPlatform.macOS, Size(1440, 700)), phone = (TargetPlatform.iOS, Size(402, 700));
  const upright = (TargetPlatform.iOS, Size(834, 700)), across = (TargetPlatform.iOS, Size(1194, 700));

  Future<void> open(WidgetTester t, String query, Size size) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() => loadRoboto('Roboto'));
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await t.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder row(String title) => find.text(title).hitTestable().last;

  // What has the keyboard, where it shows.
  Rect? ring() {
    final shown = RawFocusShown((_) {})..onFocusChange(true), it = shown.value ? FocusManager.instance.primaryFocus!.rect : null;
    shown.dispose();
    return it;
  }

  Finder back() => find.bySemanticsLabel(w.back);

  Future<void> press(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  // Gives the keyboard to the row that [words] stand in.
  Future<void> focus(WidgetTester t, Finder words) async {
    final around = Focus.of(t.element(words));
    [around, ...around.ancestors].firstWhere((n) => n.canRequestFocus && !n.skipTraversal).requestFocus();
    await t.pumpAndSettle();
  }

  for (final (name, query, (platform, size), title, down) in [
    ('Tasks on a desktop', 'page=tasks', desktop, 'Reserve the drying racks', 250.0),
    ('Tasks on a phone', 'page=tasks', phone, 'Reserve the drying racks', 1300.0),
    ('Tasks on an iPad', 'page=tasks', upright, 'Reserve the drying racks', 1300.0),
    ('Tasks on an iPad on its side', 'page=tasks', across, 'Reserve the drying racks', 1000.0),
    ('Projects on a phone', 'page=projects', phone, 'Workshop series', 60.0),
    ('Projects on an iPad', 'page=projects', upright, 'Workshop series', 0.0),
  ]) {
    for (final keys in [true, false]) {
      testWidgets('$name: there and back by ${keys ? 'keyboard' : (platform == TargetPlatform.macOS ? 'mouse' : 'finger')}', (t) async {
        await open(t, query, size);
        final kind = platform == TargetPlatform.macOS ? PointerDeviceKind.mouse : PointerDeviceKind.touch;
        final middle = Offset(size.width * .7, size.height * .6);
        if (down > 0) {
          await t.dragFrom(middle, Offset(0, -down), kind: platform == TargetPlatform.macOS ? PointerDeviceKind.trackpad : kind);
          await t.pumpAndSettle();
        }
        final was = t.getRect(row(title));
        if (keys) {
          await press(t, LogicalKeyboardKey.shiftLeft);
          await focus(t, row(title));
          await press(t, LogicalKeyboardKey.enter);
          expect(back(), findsOneWidget);
          expect(ring()!.center, offsetMoreOrLessEquals(t.getCenter(back()), epsilon: 2));
          await press(t, LogicalKeyboardKey.enter);
        } else {
          await t.tap(row(title), kind: kind);
          await t.pumpAndSettle();
          expect((back().evaluate().length, ring()), (1, null));
          await t.tap(back(), kind: kind);
          await t.pumpAndSettle();
        }
        expect(back(), findsNothing);
        expect(t.getRect(row(title)), rectMoreOrLessEquals(was, epsilon: .5));
        final at = ring();
        keys ? expect((at!.contains(was.center), at.width > was.width), (true, true)) : expect(at, isNull);
      }, variant: TargetPlatformVariant.only(platform));
    }
  }

  for (final save in [true, false]) {
    testWidgets('a task opened from Today goes back to its row in Today, also after the question about what was changed: ${save ? 'saved' : 'discarded'}', (t) async {
      await open(t, 'page=today', const Size(1440, 1300));
      await press(t, LogicalKeyboardKey.shiftLeft);
      const title = 'Hang the courtyard signs';
      await focus(t, row(title));
      await press(t, LogicalKeyboardKey.enter);
      expect(ring()!.center, offsetMoreOrLessEquals(t.getCenter(back()), epsilon: 2));

      // By Tab to what lies at [it].
      Future<void> tabTo(Finder it) async {
        bool there() => ring()!.width < 400 && ring()!.contains(t.getCenter(it));
        for (var i = 0; i < 40 && !there(); i++) {
          await press(t, LogicalKeyboardKey.tab);
        }
        expect(there(), isTrue);
      }

      await t.enterText(find.byType(EditableText).first, 'Hang the signs');
      await t.pumpAndSettle();
      await tabTo(back());
      await press(t, LogicalKeyboardKey.enter);
      await tabTo(find.text(save ? w.save : w.discard).last);
      await press(t, LogicalKeyboardKey.enter);
      expect(back(), findsNothing);
      expect(ring()!.height, lessThan(60));
      // Its row in Today's plan, the first that names it.
      expect(ring()!.contains(t.getCenter(find.text(save ? 'Hang the signs' : title).hitTestable().first)), isTrue);

      // What was discarded is gone from the field too.
      await press(t, LogicalKeyboardKey.enter);
      expect(t.widget<EditableText>(find.byType(EditableText).first).controller.text, save ? 'Hang the signs' : title);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  // The place chosen in the sidebar or the tabs.
  Place? chosen(WidgetTester t) {
    final side = find.byType(GlassSidebar<Place>);
    if (side.evaluate().isNotEmpty) return t.widget<GlassSidebar<Place>>(side.first).value;
    return Place.values[t.widget<GlassTabBar>(find.byType(GlassTabBar).first).index];
  }

  final inGuide = w.text(seedTasks().firstWhere((task) => task.project == 'guide' && !task.done).title);
  for (final (name, query, (platform, size), title, place) in [
    ('Today on a desktop', 'page=today', (TargetPlatform.macOS, const Size(1440, 1300)), 'Hang the courtyard signs', Place.today),
    ('Today on a phone', 'page=today', (TargetPlatform.iOS, const Size(402, 874)), 'Hang the courtyard signs', Place.today),
    ("a project's page on a desktop", 'page=project', (TargetPlatform.macOS, const Size(1440, 1300)), inGuide, Place.projects),
  ]) {
    testWidgets('a task opened from $name goes back there, its place chosen all the while', (t) async {
      await open(t, query, size);
      final kind = platform == TargetPlatform.macOS ? PointerDeviceKind.mouse : PointerDeviceKind.touch;
      await t.ensureVisible(find.text(title).first);
      await t.pumpAndSettle();
      final was = t.getRect(row(title));
      await t.tap(row(title), kind: kind);
      await t.pumpAndSettle();
      expect(back(), findsOneWidget);
      if (platform == TargetPlatform.macOS) expect(chosen(t), place);
      await t.tap(back(), kind: kind);
      await t.pumpAndSettle();
      expect(back(), findsNothing);
      expect(chosen(t), place);
      expect(t.getRect(row(title)), rectMoreOrLessEquals(was, epsilon: .5));
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('a new task that was discarded leaves no words for the next', (t) async {
    await open(t, 'page=tasks', desktop.$2);
    for (final typed in ['Never mind', '']) {
      await t.tap(find.bySemanticsLabel(w.newTask).first, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(t.widget<EditableText>(find.byType(EditableText).first).controller.text, isEmpty);
      if (typed.isEmpty) return;
      await t.enterText(find.byType(EditableText).first, typed);
      await t.pumpAndSettle();
      await t.tap(back(), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      await t.tap(find.text(w.discard), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(back(), findsNothing);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
