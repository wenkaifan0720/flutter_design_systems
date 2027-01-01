@Tags(['alone'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';

// Each shader is a file of its own, and any of them may be late or lost.
void main() {
  SceneBinding.instance;

  testWidgets('a menu opens and closes while only the blur has not come', (
    t,
  ) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(440, 480);
    addTearDown(t.view.reset);
    final folder = GlassPrograms.folder;
    addTearDown(() => GlassPrograms.folder = folder);
    GlassPrograms.folder = 'shaders';
    await t.runAsync(
      () => GlassPrograms.bring([
        for (final p in GlassProgram.values)
          if (p != .blur) p,
      ]),
    );
    GlassPrograms.folder = 'nowhere';
    await t.pumpWidget(
      GlassApp(
        home: ColoredBox(
          color: const Color(0xFF9CC4F0),
          child: Align(
            alignment: const Alignment(.8, -.9),
            child: GlassMenu(
              items: [GlassMenuItem(label: 'Rename', onPressed: () {})],
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );
    // The host waits for the shaders for three seconds at most.
    await pass(t, const Duration(seconds: 4));
    await pass(t);
    // That it is lost has been told, once.
    expect(t.takeException(), isNotNull);
    expect(GlassPrograms.has(.words), isTrue);
    expect(GlassPrograms.has(.blur), isFalse);

    Future<void> all(String what) async {
      for (var i = 0; i < 60; i++) {
        await pass(t);
        expect(t.takeException(), isNull, reason: '$what, frame $i');
      }
    }

    await t.tap(find.text('More'));
    await all('opening');
    expect(find.text('Rename'), findsOneWidget);
    await t.tapAt(const Offset(20, 460));
    await all('closing');
    expect(find.text('Rename'), findsNothing);

    // It is asked for again until it comes.
    GlassPrograms.folder = 'shaders';
    await t.pump(const Duration(seconds: 31));
    await t.runAsync(() => GlassPrograms.bring([.blur]));
    expect(GlassPrograms.ready, isTrue);
    await t.pumpAndSettle();
  });
}
