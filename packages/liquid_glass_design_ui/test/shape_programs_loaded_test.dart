import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';
import 'shape_scene.dart';

void main() {
  SceneBinding.instance;

  // A fresh start here too. On this page all the usual shaders have come.
  testWidgets('a page still waits for its shape after loadGlass', (t) async {
    await t.runAsync(loadGlass);
    expect(GlassPrograms.complete, isTrue);
    expect(ShapePrograms.has, isFalse);
    await firstShape(
      t,
      const GlassSilhouette(
        child: SizedBox.square(
          dimension: 48,
          child: ColoredBox(color: Color(0xFF123456)),
        ),
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
