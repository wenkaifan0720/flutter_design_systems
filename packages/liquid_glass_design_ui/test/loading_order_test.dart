import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

import 'scene.dart';

// One test: the shaders it loads stay.
void main() {
  testWidgets('on iPhone and Mac the shaders a page did without follow one at a time, while nobody does anything, the lens first; while something '
      'moves only those that a touch needs', (t) async {
    unawaited(loadGlass());
    final spinner = AnimationController(
      vsync: t,
      duration: const Duration(seconds: 1),
    );
    addTearDown(spinner.dispose);
    await t.pumpWidget(
      stage(
        Row(
          children: [
            const Glass(child: SizedBox.square(dimension: 80)),
            RotationTransition(
              turns: spinner,
              child: const SizedBox.square(dimension: 20),
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    List<GlassProgram> there() =>
        GlassProgram.values.where(GlassPrograms.has).toList();
    expect(there(), [GlassProgram.still, GlassProgram.blur]);

    final came = <GlassProgram>[], when = <int>[];
    var done = false, now = 0;
    unawaited(GlassPrograms.warm().then((_) => done = true));
    Future<void> wait(int steps) async {
      for (var i = 0; i < steps && !done; i++) {
        final before = there();
        await t.pump(const Duration(milliseconds: 20));
        // What it draws with them is drawn for real.
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
        now += 20;
        final more = there().where((p) => !before.contains(p));
        expect(more.length, lessThan(2), reason: 'one at a time');
        came.addAll(more);
        when.addAll(more.map((_) => now));
      }
    }

    final finger = await t.startGesture(const Offset(10, 10));
    await wait(100);
    expect(came, isEmpty, reason: 'two seconds under a finger');
    unawaited(spinner.repeat());
    await finger.up();
    await wait(500);
    expect(came, [GlassProgram.lens, GlassProgram.glass]);
    expect(when.first, greaterThan(2000 + 2900));
    expect(when.last - when.first, greaterThanOrEqualTo(1000));
    spinner.stop();
    await wait(1000);
    expect(done, isTrue);
    expect(came, [
      GlassProgram.lens,
      GlassProgram.glass,
      GlassProgram.tail,
      GlassProgram.group,
      GlassProgram.words,
      GlassProgram.tinted,
      GlassProgram.bar,
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
