import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a desktop a value stands before its stepper, as a date field stands before its arrows: on the controls' edge, the arrows 4 after it,
// on one middle line with it, and in one place while the value changes.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<void> open(WidgetTester tester, String query) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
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

  for (final (code, language) in const [('en', StintLanguage.en), ('ar', StintLanguage.ar)]) {
    final w = StintWords(language), rtl = language == StintLanguage.ar;
    double startOf(Rect r) => rtl ? r.right : r.left;
    double endOf(Rect r) => rtl ? r.left : r.right;

    for (final (page, label) in [('settings', w.weekTarget), ('detail', w.estimate)]) {
      testWidgets('the value of $label stands before its stepper, $code', (tester) async {
        await open(tester, 'page=$page&lang=$code');
        final stepper = find.byWidgetPredicate((widget) => widget is GlassStepper && widget.semanticLabel == label);
        final value = find.descendant(of: find.ancestor(of: stepper, matching: find.byType(Row)).first, matching: find.byType(IndexedStack)).first;
        // The form's first pop-up button marks where its controls start.
        final edge = startOf(tester.getRect(find.byWidgetPredicate((widget) => widget is GlassMenuPicker).first));
        final before = tester.getRect(stepper), words = tester.getRect(value);
        expect(startOf(words), moreOrLessEquals(edge), reason: 'on the controls\' edge');
        expect((startOf(before) - endOf(words)).abs(), moreOrLessEquals(4), reason: 'the arrows 4 after it');
        expect(rtl ? before.right <= words.left : before.left >= words.right, isTrue, reason: 'after it');
        expect(before.center.dy, moreOrLessEquals(words.center.dy, epsilon: .5), reason: 'one middle line');

        final shown = tester.widget<Text>(find.descendant(of: value, matching: find.byType(Text)).first).data;
        await tester.tapAt(before.topCenter + const Offset(0, 6));
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(find.descendant(of: value, matching: find.byType(Text)).first).data, isNot(shown), reason: 'it stepped');
        expect(tester.getRect(stepper), before, reason: 'the arrows stay where they were');
      }, variant: mac);
    }
  }
}
