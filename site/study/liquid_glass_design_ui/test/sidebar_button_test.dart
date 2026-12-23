import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// On a desktop there is one Show Sidebar on every page, and nothing of the page's bar lies under it. In the face the app draws in.
void main() {
  final w = StintWords(StintLanguage.en);

  setUpAll(
    () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
    }),
  );

  for (final page in const ['today', 'tasks', 'projects', 'team', 'time', 'settings', 'detail', 'project']) {
    testWidgets('one Show Sidebar on $page, clear of its title and keys', (tester) async {
      for (final size in const [Size(1024, 720), Size(1100, 800), Size(1280, 800), Size(1440, 900), Size(1920, 1080)]) {
        await tester.pumpWidget(const SizedBox());
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
        final settings = StintSettings(launch);
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          StintLiquidGlassDesign(
            launch: launch.sharing(settings),
            repository: StintRepository(clock: () => studyMorning),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(w.hideSidebar));
        await tester.pumpAndSettle();
        final show = find.bySemanticsLabel(w.showSidebar);
        expect(show, findsOneWidget, reason: '$size');
        final at = tester.getRect(show), bars = find.byType(GlassNavigationBar);
        for (final what in [find.byType(Text), find.byType(GlassButtonGroup), find.byType(GlassSegmentedControl<ProjectView>)]) {
          for (final e in find.descendant(of: bars, matching: what).evaluate()) {
            final box = e.renderObject! as RenderBox, there = box.localToGlobal(Offset.zero) & box.size;
            expect(there.overlaps(at), isFalse, reason: '${e.widget} at $there under $at, $size');
          }
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
