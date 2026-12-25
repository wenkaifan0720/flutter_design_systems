import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// A Mac's pop-up button is as wide as its longest name, and has the room for that on every page, in every language and with large text.
void main() {
  setUpAll(
    () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
    }),
  );

  for (final language in StintLanguage.values) {
    for (final scale in const [1.0, 1.5, 2.0]) {
      testWidgets('${language.name} at ${(scale * 100).round()} %', (tester) async {
        final w = StintWords(language);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final (page, count) in const [('settings', 4), ('detail', 2), ('tasks', 1)]) {
          for (final size in const [Size(1440, 1200), Size(1024, 1200)]) {
            tester.view.physicalSize = size;
            final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page&lang=${language.name}&scale=$scale'));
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
            if (page == 'tasks') {
              await tester.tap(find.bySemanticsLabel(RegExp('^${RegExp.escape(w.filters)}')).first);
              await tester.pumpAndSettle();
            }
            final pickers = find.byWidgetPredicate((e) => e is GlassMenuPicker);
            expect(pickers, findsNWidgets(count), reason: '$page, $size');
            for (final e in pickers.evaluate()) {
              final picker = find.byElementPredicate((o) => o == e);
              // Every name is in it, one over the other: it is as wide as the widest.
              for (final n in find.descendant(of: picker, matching: find.byType(RichText, skipOffstage: false), skipOffstage: false).evaluate()) {
                final name = n.renderObject! as RenderParagraph;
                expect(name.didExceedMaxLines, isFalse, reason: '$page, $size: ${name.text.toPlainText()}');
              }
            }
          }
        }
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
