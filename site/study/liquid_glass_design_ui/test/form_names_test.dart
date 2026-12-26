import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a Mac the names of a form's lines are in the page's ink, as a Mac's own forms have them; what stands under a row's name stays grey.
void main() {
  for (final theme in const ['light', 'dark']) {
    testWidgets('the names of a form are in the ink on a Mac, $theme', variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      final ink = theme == 'dark' ? const Color(0xD8FFFFFF) : const Color(0xD8000000);
      Color? of(String words) => tester.renderObject<RenderParagraph>(find.text(words).first).text.style!.color;

      Future<void> open(String page) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(1280, 900);
        addTearDown(tester.view.reset);
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&theme=$theme&page=$page'));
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

      final w = StintWords(StintLanguage.en);
      await open('detail');
      for (final name in [w.project, w.assignee, w.due, w.estimate, w.priority, w.labels]) {
        expect(of(name), ink, reason: name);
      }
      await open('settings');
      for (final name in [w.appearance, w.textSize, w.languageLabel, w.density, w.weekTarget]) {
        expect(of(name), ink, reason: name);
      }
      expect(of(w.aboutDetail), isNot(ink));
    });
  }
}
