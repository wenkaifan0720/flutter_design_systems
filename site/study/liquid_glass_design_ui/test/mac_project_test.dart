import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// A project's page on a desktop.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=project'));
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

  testWidgets('the names of the weeks are measured again when a font arrives', (tester) async {
    await open(tester);
    GlassLineChart chart() => tester.widget(find.byType(GlassLineChart));
    final before = chart();
    await tester.pump();
    expect(chart(), same(before), reason: 'nothing else builds it');
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{'type': 'fontsChange'}),
      (_) {},
    );
    await tester.pump();
    expect(chart(), isNot(same(before)));
  }, variant: mac);

  testWidgets("a task's name keeps clear of the person beside it", (tester) async {
    await open(tester);
    final task = find.text('Edit the walking route');
    final name = tester.getRect(find.ancestor(of: task, matching: find.byType(Expanded)).first);
    final person = tester.getRect(
      find.descendant(
        of: find.ancestor(of: task, matching: find.byType(Row)).first,
        matching: find.text('Sam Okafor'),
      ),
    );
    expect(person.left - name.right, 12);
  }, variant: mac);
}
