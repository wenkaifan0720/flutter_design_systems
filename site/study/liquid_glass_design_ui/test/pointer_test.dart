import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// Stint presents as an iPad wherever it runs, never as a Mac: a mouse resting on a tab, a segment, a bar button, a sidebar row or a menu row
// draws a frame identical to the one at rest, at once and after a while. Only a press shows.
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

  Future<void> open(WidgetTester tester, String query, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    // As after a click: a mouse user's highlights, not a finger's.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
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

  // The frame on the screen after [frames] more of them.
  Future<Uint8List> frame(WidgetTester tester, {int frames = 20}) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 17));
    }
    final view = tester.binding.renderViews.single, layer = view.debugLayer! as OffsetLayer;
    return (await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & view.size);
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
  }

  // How many points of [a] look other than in [b].
  int apart(Uint8List a, Uint8List b) {
    var n = 0;
    for (var i = 0; i < a.length; i += 4) {
      if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) n++;
    }
    return n;
  }

  // Where [e] is on the screen.
  Rect box(Element e) {
    final r = e.renderObject! as RenderBox;
    return r.localToGlobal(Offset.zero) & r.size;
  }

  // The words on the screen that a pointer reaches, with where each is.
  Set<String> shown() => {for (final e in find.byType(Text).hitTestable().evaluate()) '${(e.widget as Text).data}@${box(e)}'};

  // Rests a mouse on the middle of each of [parts] in turn, from a place where nothing is: every frame is the one at rest.
  Future<void> restOn(WidgetTester tester, String what, List<Finder> parts) async {
    expect(parts, isNotEmpty, reason: what);
    final size = tester.view.physicalSize, away = Offset(size.width / 2, size.height - 2);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: away);
    final rest = await frame(tester);
    for (final part in parts) {
      await mouse.moveTo(tester.getCenter(part));
      expect(apart(await frame(tester, frames: 1), rest), 0, reason: '$what, at once: $part');
      expect(apart(await frame(tester), rest), 0, reason: '$what, resting: $part');
    }
    await mouse.moveTo(away);
    await mouse.removePointer();
  }

  Finder within(Finder of, Type type) => find.descendant(of: of, matching: find.byType(type));
  final bar = find.byType(GlassNavigationBar), tabs = find.byType(GlassTabBar);
  List<Finder> each(Finder all) => [for (var i = 0; i < all.evaluate().length; i++) all.at(i)];
  List<Finder> placesIn(Finder of) => [for (final p in Place.values) find.descendant(of: of, matching: find.text(w.place(p))).first];
  final segments = find.byWidgetPredicate((widget) => widget is GlassSegmentedControl);

  // Opens the menu of [opener] with a click and rests on each of its rows.
  Future<void> menuRows(WidgetTester tester, String what, Finder opener) async {
    final before = shown(), mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(opener));
    await mouse.down(tester.getCenter(opener));
    await mouse.up();
    await mouse.removePointer();
    await tester.pumpAndSettle();
    final rows = [
      for (final e in find.byType(Text).hitTestable().evaluate())
        if (!before.contains('${(e.widget as Text).data}@${box(e)}')) find.byElementPredicate((x) => identical(x, e)),
    ];
    await restOn(tester, what, rows);
  }

  for (final size in [const Size(782, 1180), const Size(1440, 900)]) {
    final wide = size.width >= 1024;
    testWidgets('at ${size.width.round()} points a mouse resting on a ${wide ? 'sidebar row' : 'tab'}, a bar button or a menu row of Tasks draws nothing', (tester) async {
      await open(tester, 'page=tasks', size);
      if (wide) {
        await restOn(tester, 'sidebar rows', placesIn(find.byType(GlassSidebar<Place>)));
      } else {
        await restOn(tester, 'tabs', placesIn(tabs));
      }
      await restOn(tester, 'bar buttons', [...each(within(bar, Icon))]);
      final more = within(bar, GlassMenu);
      await menuRows(tester, 'menu rows', more.evaluate().isNotEmpty ? more.first : find.bySemanticsLabel(w.more).first);
    });

    testWidgets('at ${size.width.round()} points a mouse resting on the segments of Time and of a task draws nothing', (tester) async {
      await open(tester, 'page=time', size);
      await restOn(tester, "Time's segments", each(find.descendant(of: segments, matching: find.byType(Text))));
      await open(tester, 'page=detail', size);
      await restOn(tester, "a task's segments", each(find.descendant(of: segments, matching: find.byType(Text))));
      await restOn(tester, "a task's bar buttons", each(within(bar, Icon)));
    });
  }

  testWidgets('at 1440 points with the sidebar hidden a mouse resting on a tab along the top draws nothing', (tester) async {
    await open(tester, 'page=tasks', const Size(1440, 900));
    await tester.tap(find.bySemanticsLabel('Hide Sidebar'));
    await tester.pumpAndSettle();
    await restOn(tester, 'tabs', placesIn(tabs));
  });
}
