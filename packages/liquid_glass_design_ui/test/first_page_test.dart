@Tags(['alone'])
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'first_use.dart';
import 'scene.dart';

// An app that has just been started; its first frame is in first_frame_test, a tab in first_tab_test. The tests share the shaders of this
// file's process: each uses one that no other of them does.
void main() {
  SceneBinding.instance;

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
