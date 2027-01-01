import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/photographs.dart';

// Photographs in a list of parts that scrolls as the gallery's page does.
void main() {
  testWidgets('a finger goes over photographs once Select is tapped, and '
      'scrolls them as before', (t) async {
    t.view
      ..physicalSize = const Size(402, 874) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => GlassHost(
          brightness: Brightness.light,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: const [
              PhotographsTrial(brightness: Brightness.light),
              SizedBox(height: 900),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Finder photo(int n) => find.bySemanticsLabel('Photograph $n');
    Future<void> sideways() async {
      final a = t.getCenter(photo(3)), b = t.getCenter(photo(4));
      final finger = await t.startGesture(a);
      for (var i = 1; i <= 20; i++) {
        await finger.moveTo(Offset.lerp(a, b, i / 20)!);
        await t.pump(const Duration(milliseconds: 8));
      }
      await finger.up();
      await t.pumpAndSettle();
    }

    await sideways();
    expect(find.text('40 photographs'), findsOneWidget);
    await t.tap(find.text('Select'));
    await t.pumpAndSettle();
    await sideways();
    expect(find.text('2 of 40 chosen'), findsOneWidget);
    expect(find.byType(GlassCheckCircle), findsNWidgets(2));
    expect(t.getSemantics(photo(3)), isSemantics(isSelected: true));
    final there = t.getCenter(photo(3)).dy;
    await t.drag(photo(3), const Offset(0, -80));
    await t.pumpAndSettle();
    expect(t.getCenter(photo(3)).dy, lessThan(there - 40));
    expect(find.text('2 of 40 chosen'), findsOneWidget);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('40 photographs'), findsOneWidget);
    expect(find.byType(GlassCheckCircle), findsNothing);
  });
}
