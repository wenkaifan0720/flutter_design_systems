import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The sheets of a desktop's window.
void main() {
  Future<void> open(WidgetTester tester, String scale) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=time&scale=$scale'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.add).first);
    await tester.pumpAndSettle();
  }

  for (final (scale, size) in const [('1', Size(400, 288)), ('2', Size(580, 576))]) {
    testWidgets('Add entry is as large as its fields, and its title is whole, at text ${scale}00 %', (tester) async {
      await open(tester, scale);
      final sheet = tester.widgetList<GlassSheet>(find.byType(GlassSheet)).singleWhere((s) => s.open);
      expect(sheet.card, size);
      final bar = tester.getRect(find.byType(NavigationToolbar).last), title = find.descendant(of: find.byType(NavigationToolbar), matching: find.text('Add entry'));
      expect(tester.renderObject<RenderBox>(title).size.height, lessThanOrEqualTo(bar.height));
      expect(tester.renderObject<RenderParagraph>(title).getMaxIntrinsicHeight(400), lessThanOrEqualTo(bar.height));
      final fields = tester.state<ScrollableState>(find.ancestor(of: find.text('Starts'), matching: find.byType(Scrollable)).first).position;
      expect(fields.maxScrollExtent, 0, reason: 'all of them are seen');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
