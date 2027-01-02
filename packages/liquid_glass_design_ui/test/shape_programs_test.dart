import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';
import 'shape_scene.dart';

void main() {
  SceneBinding.instance;

  // Once loaded, the shaders stay for the rest of the file.
  testWidgets(
    'the first frame waits for shape shaders only where it needs them',
    (t) async {
      await t.runAsync(loadGlass);
      await t.pumpWidget(
        stage(const Glass(child: SizedBox.square(dimension: 80))),
      );
      await t.pumpAndSettle();
      expect(t.binding.sendFramesToEngine, isTrue);
      expect(ShapePrograms.isComing, isFalse);
      expect(ShapePrograms.glass, isNull);
      expect(ShapePrograms.join, isNull);

      // Start a page with all the other shaders it needs already there.
      await t.pumpWidget(const SizedBox());
      expect(GlassPrograms.ready, isTrue);
      t.binding.resetFirstFrameSent();
      await firstShape(t, const GlassText('9:41'));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
