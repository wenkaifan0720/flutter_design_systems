import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Stint at twice the usual size of text on a phone, against Swift Charts and SF Symbols, which grow with the words beside them.
void main() {
  Future<void> open(WidgetTester tester, String page, {double text = 2, Size size = const Size(402, 874)}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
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

  testWidgets("the week's bars are named in full where the names fit, and by letters that differ where they would be cut", (tester) async {
    List<String> days() => tester.widget<GlassBarChart>(find.byType(GlassBarChart).first).categories;
    await open(tester, 'time', text: 1);
    expect(days(), ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    await open(tester, 'time');
    expect(days(), ['M', 'Tu', 'W', 'Th', 'F', 'Sa', 'Su']);
    await open(tester, 'time', size: const Size(1376, 1032));
    expect(days().first, 'Mon');
  });

  testWidgets("a high priority's mark grows with the task's name", (tester) async {
    double mark() => tester.getSize(find.byIcon(CupertinoIcons.exclamationmark).first).height;
    await open(tester, 'tasks', text: 1);
    final usual = mark();
    await open(tester, 'tasks');
    expect(mark(), closeTo(2 * usual, .5));
  });
}
