import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

// The catalogue's panes that flow together: a finger takes the drop or the pane at once, in any direction, and the page under them stays
// where it was.
void main() {
  testWidgets('a finger drags the drop up and the pane down; the page stays', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(390, 844) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const Catalogue(),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final group = find.ancestor(
      of: find.text('Drag me'),
      matching: find.byType(GlassGroup),
    );
    final glass = find.descendant(of: group, matching: find.byType(Glass));
    expect(glass, findsNWidgets(2));
    final page = t.state<ScrollableState>(find.byType(Scrollable).first);
    Future<void> drag(Finder part, Offset by) async {
      // In the middle of the screen, clear of the bar over its top, whatever lies above it on the page.
      await Scrollable.ensureVisible(t.element(part), alignment: .5);
      await t.pump();
      final at = t.getTopLeft(part), scrolled = page.position.pixels;
      final finger = await t.startGesture(
        t.getCenter(part),
        kind: PointerDeviceKind.touch,
      );
      await t.pump();
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(by / 10);
        await t.pump();
      }
      await finger.up();
      await t.pump(const Duration(milliseconds: 500));
      expect(t.getTopLeft(part), at + by);
      expect(page.position.pixels, scrolled);
    }

    await drag(glass.at(1), const Offset(0, -60));
    await drag(glass.at(0), const Offset(0, 40));
  });
}
