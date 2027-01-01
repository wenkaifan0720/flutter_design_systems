import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

import 'support/bring.dart';

// The catalogue's swipe demo: a letter deleted with its destructive action goes out over frames, as Apple's rows do. Every row of its list
// has a key, the "Bring them back" row too; one row without a key and the list changes at once.
void main() {
  testWidgets('a deleted letter goes out over frames', (t) async {
    t.view
      ..physicalSize = const Size(1440, 900) * 2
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
    final mira = find.ancestor(
      of: find.text('Mira'),
      matching: find.byType(GlassSwipeRow),
    );
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 120 && mira.evaluate().isEmpty; i++) {
      final state = t.state<ScrollableState>(list);
      state.position.jumpTo(state.position.pixels + 400);
      await t.pump(const Duration(milliseconds: 100));
    }
    await bring(t, mira.first);
    await t.pump(const Duration(seconds: 1));
    final w = t.getSize(mira.first).width;
    await t.drag(mira.first, Offset(-w * .9, 0));
    var sawGoing = false;
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (find.text('Bring them back').evaluate().isNotEmpty) {
        sawGoing = mira.evaluate().isNotEmpty;
        break;
      }
    }
    expect(
      find.text('Bring them back'),
      findsOneWidget,
      reason: 'the delete ran',
    );
    expect(sawGoing, isTrue, reason: 'the row stays while it goes out');
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(mira, findsNothing);
  });
}
