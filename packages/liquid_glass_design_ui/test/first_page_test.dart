import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'first_use.dart';
import 'scene.dart';

// An app that has just been started. The tests share the shaders of this file's process, so the order matters: the first starts without any,
// and each of the others uses one that isn't there yet.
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

  sameOnFirstUse('tab', GlassProgram.lens);

  testWidgets(
    'a press asks for no shader; one that began without its light ends without it',
    (t) async {
      Future<List<Seen>> press({bool midway = false}) async {
        final finger = await t.startGesture(t.getCenter(find.text('Add')));
        final seen = await film(t, 6);
        if (midway) await GlassPrograms.bring([GlassProgram.glass]);
        seen.addAll(await film(t, 6));
        await finger.up();
        seen.addAll(await film(t, 6));
        await t.pumpAndSettle();
        return seen;
      }

      await showApp(t);
      await develop(t);
      await t.pumpAndSettle();
      final rest = await see(t), without = await press();
      expect(GlassPrograms.has(GlassProgram.glass), isFalse);
      expect(
        without[4].changed(rest, by: 12).width,
        greaterThan(40),
        reason: 'it grows at once',
      );
      for (final (i, frame) in (await press(midway: true)).indexed) {
        expect(frame.changed(without[i], by: 2), Rect.zero, reason: 'frame $i');
      }
      final lit = await press();
      expect(lit[8].changed(without[8], by: 12).width, greaterThan(40));
    },
    variant: phone,
  );

  sameOnFirstUse('popover', GlassProgram.tail);
  sameOnFirstUse('group', GlassProgram.group);
}
