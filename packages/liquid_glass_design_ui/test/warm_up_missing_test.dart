@Tags(['alone'])
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

// One test: the shaders it loads stay.
void main() {
  testWidgets(
    'shaders that can\'t be loaded keep nothing else from being drawn '
    'ahead',
    (t) async {
      final report = FlutterError.onError;
      addTearDown(() => FlutterError.onError = report);
      addTearDown(() => WarmUp.web = false);
      FlutterError.onError = (_) {};
      final folder = GlassPrograms.folder;
      await t.runAsync(
        () => GlassPrograms.bring(
          GlassProgram.values.where((p) => p != .lens && p != .glass),
        ),
      );
      GlassPrograms.folder = 'nowhere';
      WarmUp.web = true;
      await t.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: GlassHost(child: SizedBox.expand()),
        ),
      );
      // The last drawings on the page come after both.
      var done = false, last = 0;
      void see() => last = GlassPrograms.trial.value == null ? last : last + 1;
      GlassPrograms.trial.addListener(see);
      addTearDown(() => GlassPrograms.trial.removeListener(see));
      unawaited(GlassPrograms.warm().then((_) => done = true));
      for (var i = 0; i < 3000 && !done; i++) {
        await t.pump(const Duration(milliseconds: 20));
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
      }
      FlutterError.onError = report;
      expect(done, isTrue);
      expect(last, greaterThan(5));
      expect(GlassPrograms.has(.lens) || GlassPrograms.has(.glass), isFalse);

      // They are asked for again.
      GlassPrograms.folder = folder;
      await t.pump(const Duration(seconds: 31));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      expect(GlassPrograms.complete, isTrue);
    },
  );
}
