@Tags(['alone'])
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';

// Glass whose shaders fail to load. The tests of a file share its process and the shaders that have come there, so this one is alone in its
// file: it starts without them.
void main() {
  SceneBinding.instance;

  const middle = Offset(220, 240);
  Widget glass(Widget? child) => Center(
    child: Glass(
      shape: const GlassShape.rounded(20),
      child: SizedBox(width: 200, height: 100, child: child),
    ),
  );

  testWidgets(
    'shaders that fail to load are reported once, and asked for until they come',
    (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(440, 480);
      addTearDown(t.view.reset);
      GlassPrograms.folder = 'nowhere';
      GlassPrograms.awaited = true;
      final told = <FlutterErrorDetails>[], before = FlutterError.onError;
      FlutterError.onError = told.add;
      final binding = RendererBinding.instance;
      // Black under white glass, so that the fill shows.
      await t.pumpWidget(
        stage(
          glass(const DefaultGlassTextTone(tone: .secondary, child: Text('A'))),
          color: const Color(0xFF000000),
        ),
      );
      await t.pump(const Duration(milliseconds: 2900));
      expect(binding.sendFramesToEngine, isFalse);
      await t.pump(
        const Duration(milliseconds: 1100),
      ); // tried again after 1 and 2 s
      expect(
        binding.sendFramesToEngine,
        isTrue,
        reason: 'three seconds at most',
      );
      binding.scheduleFrame(); // which that does by itself outside a test
      FlutterError.onError = before;
      expect(told, hasLength(1));
      expect(told.single.library, 'liquid_glass_design_ui');
      expect(GlassPrograms.ready, isFalse);

      final plain = await see(t);
      expect(plain.at(middle), greaterThan(200), reason: 'a fill until then');
      expect(plain.at(const Offset(40, 240)), 0);
      expect(PageLayer.captures, 0, reason: 'and none of the page is captured');

      GlassPrograms.folder = 'shaders';
      await t.pump(const Duration(seconds: 8));
      expect(GlassPrograms.ready, isTrue);
      final there = await see(t);
      expect(PageLayer.captures, greaterThan(0));
      expect(there.at(middle), lessThan(plain.at(middle) - 40));
    },
  );
}
