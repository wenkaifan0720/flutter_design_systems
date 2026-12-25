import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

// A screen reader hears every group of the page of every part, also those painted before the little app with a navigator of its own.
void main() {
  testWidgets('the parts above the app shell are heard', (t) async {
    final semantics = t.ensureSemantics();
    t.view
      ..physicalSize = const Size(1280, 4000) * 2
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
    // The app shell is on the screen, and so are the parts before it.
    expect(find.text('Meadow above the pass'), findsOneWidget);
    for (final label in ['Wi-Fi', 'Volume', 'Period', 'Sections']) {
      expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
    }
    semantics.dispose();
  });
}
