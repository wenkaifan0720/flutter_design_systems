import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a Mac the hours typed as a project's budget stand on one line with their name and their unit, and large words have one column for two.
void main() {
  for (final scale in const [1.0, 1.35, 2.0]) {
    testWidgets("a project's budget stands on its name's line, words at $scale", variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(2560, 1800);
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&page=project&scale=$scale'));
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StintLiquidGlassDesign(
          launch: launch.sharing(settings),
          repository: StintRepository(clock: () => studyMorning),
        ),
      );
      await tester.pumpAndSettle();
      final w = StintWords(StintLanguage.en);
      // How far down the window the words of [box] stand.
      double within(RenderBox box) => box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
      double line(RenderBox box) => box.localToGlobal(Offset(0, within(box))).dy;
      final label = tester.renderObject<RenderParagraph>(find.text(w.budget).last),
          field = find.byWidgetPredicate((widget) => widget is GlassTextField && widget.semanticLabel == w.budgetInHours),
          hours = tester.state<EditableTextState>(find.descendant(of: field, matching: find.byType(EditableText))).renderEditable;
      final name = line(label), typed = line(hours), unit = line(tester.renderObject<RenderParagraph>(find.text(w.hoursUnit).last));
      // Each is drawn on a whole point of its own box: they stay together only where both boxes hold it as far down.
      expect(within(hours), moreOrLessEquals(within(label), epsilon: .001), reason: 'the hours in their box');
      expect(typed, moreOrLessEquals(name, epsilon: .05), reason: 'the hours');
      expect(unit, moreOrLessEquals(name, epsilon: .3), reason: 'their unit');
      // Larger words have the whole width: the card is under the stage, not beside it.
      final stage = tester.getTopLeft(find.text(w.stage)), card = tester.getTopLeft(find.text(w.budget).first);
      expect((card.dx > stage.dx, card.dy > stage.dy), scale == 1 ? (true, false) : (false, true));
    });
  }
}
