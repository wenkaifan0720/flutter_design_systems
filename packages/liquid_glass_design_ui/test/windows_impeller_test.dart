import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/programs.dart';

// Impeller on Windows ends an app that has it compile the shaders of the glass. There none of them is loaded, and glass is as with Reduce
// Transparency.
void main() {
  // First, as it is found out once.
  test('so it is on Windows with Impeller, and not with Skia', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final here = GlassPrograms.cannotCompile;
    debugDefaultTargetPlatformOverride = null;
    expect(here, ui.ImageFilter.isShaderFilterSupported);
  });

  group('there', () {
    late String folder;
    setUp(() {
      folder = GlassPrograms.folder;
      GlassPrograms.cannotCompile = true;
      // One that is asked for all the same fails, and is reported.
      GlassPrograms.folder = 'nowhere';
      // As in an app, and not as in an app's own tests.
      GlassPrograms.byItself = true;
    });
    tearDown(() {
      GlassPrograms.cannotCompile = false;
      GlassPrograms.folder = folder;
      GlassPrograms.byItself = false;
    });

    testWidgets('no shader is loaded, whatever is shown and touched', (
      t,
    ) async {
      final said = <String?>[], print = debugPrint;
      debugPrint = (message, {wrapWidth}) => said.add(message);
      final captures = PageLayer.captures;
      late bool dense;
      var tab = 0, on = false, far = .3;
      await t.runAsync(loadGlass);
      await t.pumpWidget(
        GlassApp(
          // Meant for the web alone.
          glassWithoutWasm: true,
          home: StatefulBuilder(
            builder: (context, set) {
              dense = GlassScope.reduceTransparencyOf(context);
              return Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.only(top: 120, bottom: 120),
                    children: [
                      const Glass(child: SizedBox(width: 200, height: 60)),
                      const GlassGroup(
                        child: Row(
                          spacing: 4,
                          children: [
                            Glass(child: SizedBox(width: 60, height: 60)),
                            Glass(child: SizedBox(width: 60, height: 60)),
                          ],
                        ),
                      ),
                      GlassSwitch(
                        value: on,
                        semanticLabel: 'Switch',
                        onChanged: (now) => set(() => on = now),
                      ),
                      GlassSlider(
                        value: far,
                        semanticLabel: 'Slider',
                        onChanged: (now) => set(() => far = now),
                      ),
                      GlassMenu(
                        items: [
                          GlassMenuItem(label: 'Write', onPressed: () {}),
                        ],
                        child: const Text('Menu'),
                      ),
                      const GlassTextField(semanticLabel: 'Words'),
                    ],
                  ),
                  const Align(
                    alignment: Alignment.topCenter,
                    child: GlassNavigationBar(title: Text('Books')),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: GlassTabBar(
                      index: tab,
                      onChanged: (now) => set(() => tab = now),
                      tabs: const [
                        GlassTab(label: 'One'),
                        GlassTab(label: 'Two'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
      expect(
        t.binding.sendFramesToEngine,
        isTrue,
        reason: 'nothing to wait for',
      );
      await t.pumpAndSettle();
      expect(dense, isTrue);
      await t.tap(find.byType(GlassSwitch));
      await t.pumpAndSettle();
      final slider = t.getRect(find.byType(GlassSlider));
      await t.dragFrom(
        Offset(slider.left + slider.width * .3, slider.center.dy),
        const Offset(80, 0),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Two').first, warnIfMissed: false);
      await t.pumpAndSettle();
      await t.longPress(find.byType(GlassTextField));
      await t.pumpAndSettle();
      await t.tap(find.text('Menu'));
      await t.pumpAndSettle();
      expect(find.text('Write'), findsOneWidget);
      // What an app at rest would compile ahead.
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
      await t.pumpAndSettle();
      debugPrint = print;
      expect(t.takeException(), isNull);
      expect([...GlassProgram.values.where(GlassPrograms.has)], isEmpty);
      expect(PageLayer.captures, captures);
      expect(on, isTrue);
      expect(far, greaterThan(.3));
      expect(tab, 1);
      // How to have the glass, once.
      expect(
        said.where((s) => s!.contains('set_impeller_switch')),
        hasLength(1),
      );
    });
  });
}
