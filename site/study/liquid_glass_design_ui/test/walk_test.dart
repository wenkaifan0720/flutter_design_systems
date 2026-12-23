import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Every place opened as a person opens it, by its row in the sidebar or its tab, one after another and back again. A page opened by its
// address is built afresh and hides what goes wrong when it takes another's place.
void main() {
  final w = StintWords(StintLanguage.en);
  // What only that page shows, high enough on it to be seen at once; Tasks has columns on a desktop and rows of two lines elsewhere.
  String own(Place place, {required bool desktop}) => switch (place) {
    Place.today => 'Running timer',
    Place.tasks => desktop ? 'Due date' : 'Field guide · Nov 20',
    Place.projects => 'Trail signs',
    Place.time => 'Time entries',
    Place.settings => 'Work week',
  };

  for (final (name, platform, size) in const [
    ('a desktop', TargetPlatform.macOS, Size(1440, 900)),
    ('an iPad on its side', TargetPlatform.iOS, Size(1376, 1032)),
    ('a phone', TargetPlatform.iOS, Size(402, 874)),
  ]) {
    testWidgets('on $name each place shows its own page when it is chosen', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/'));
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StintLiquidGlassDesign(
          launch: launch.sharing(settings),
          repository: StintRepository(clock: () => studyMorning),
        ),
      );
      await tester.pumpAndSettle();
      final phone = size.width < 600, places = find.byType(phone ? GlassTabBar : GlassSidebar<Place>);
      for (final place in [...Place.values, ...Place.values.reversed.skip(1)]) {
        final label = phone && place == Place.projects ? w.projectsShort : w.place(place);
        await tester.tap(find.descendant(of: places, matching: find.text(label)).first);
        await tester.pumpAndSettle();
        for (final other in Place.values) {
          expect(find.text(own(other, desktop: platform == TargetPlatform.macOS)).hitTestable(), other == place ? findsWidgets : findsNothing, reason: '$place chosen, $other');
        }
      }
    }, variant: TargetPlatformVariant.only(platform));
  }
}
