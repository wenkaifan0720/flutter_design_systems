import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Stint's sidebar has the sizes of the other apps' on the device it runs on: a Mac's on a computer, an iPad's on an iPad.
void main() {
  final w = StintWords(StintLanguage.en);

  // How far apart two places are, and how far the chosen one keeps from the sidebar's side.
  Future<(double, double, double)> rows(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=tasks'));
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
    final places = find.byType(GlassSidebar<Place>);
    Rect at(Place p) => tester.getRect(find.descendant(of: places, matching: find.text(w.place(p))));
    final chosen = find.ancestor(
      of: find.descendant(of: places, matching: find.text(w.place(Place.tasks))),
      matching: find.byWidgetPredicate((e) => e is DecoratedBox && e.decoration is ShapeDecoration),
    );
    return (at(Place.projects).top - at(Place.tasks).top, tester.getRect(chosen.first).left - tester.getRect(places).left, tester.getSize(places).width);
  }

  testWidgets("the places of the sidebar are a Mac's on macOS and an iPad's on an iPad", (tester) async {
    for (final (platform, tall, inset, wide) in [(TargetPlatform.macOS, 32.0, 10.0, 220.0), (TargetPlatform.windows, 32.0, 10.0, 220.0), (TargetPlatform.iOS, 44.0, 20.0, 280.0)]) {
      debugDefaultTargetPlatformOverride = platform;
      final (apart, from, width) = await rows(tester, const Size(1440, 900));
      expect(apart, moreOrLessEquals(tall, epsilon: .01), reason: '$platform');
      expect(from, inset, reason: '$platform');
      expect(width, wide, reason: '$platform');
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
