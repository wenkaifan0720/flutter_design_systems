@Tags(['alone'])
library;

import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'first_use.dart';
import 'scene.dart';

// The first frame of an app that has just been started. The tests of a file share its process and the shaders that have come there, so this
// one is alone in its file: it starts without any.
void main() {
  SceneBinding.instance;
  Set<GlassProgram> there() =>
      GlassProgram.values.where(GlassPrograms.has).toSet();

  testWidgets(
    'the first frame waits for the shaders it is drawn with, and for no others',
    (t) async {
      final binding = RendererBinding.instance;
      unawaited(loadGlass());
      await showApp(t);
      expect(binding.sendFramesToEngine, isFalse);
      await t.pump();
      expect(binding.sendFramesToEngine, isTrue);
      expect(there(), {GlassProgram.blur, GlassProgram.bar});
      await develop(t);
      await t.pumpAndSettle();
      expect(
        there(),
        hasLength(2),
        reason: 'nor does a page at rest ask for more',
      );
      // The bar's shader draws the buttons too. That of plain glass, which takes over later, makes the same of them.
      final before = await see(t);
      await GlassPrograms.bring([GlassProgram.still]);
      await t.pumpWidget(const SizedBox());
      await showApp(t);
      await t.pumpAndSettle();
      expect((await see(t)).changed(before, by: 2), Rect.zero);
    },
    variant: phone,
  );
}
