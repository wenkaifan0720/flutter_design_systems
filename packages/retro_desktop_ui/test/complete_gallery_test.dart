// ignore_for_file: avoid_relative_lib_imports — the example app's pages are what this test checks; example/ is not a dependency of the package.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import '../example/lib/kit_gallery/demos/raised.dart';
import '../example/lib/kit_gallery/demos/entries.dart';
import '../example/lib/kit_gallery/demos/complete.dart';

import 'support.dart';

void main() {
  setUpAll(loadRetroDesktopFonts);
  final demos = <String, Widget Function(Brightness)>{
    'raised': kitRaisedDemo,
    'entries': kitEntriesDemo,
    'complete': kitCompleteDemo,
  };
  for (final entry in demos.entries) {
    // A light phone and a dark desk: a mode changes no layout.
    for (final (width, brightness) in const [
      (390.0, Brightness.light),
      (1440.0, Brightness.dark),
    ]) {
      for (final scale in [1.0, 2.0]) {
        // Every day the phone at 1x and the desk at 2x; the other two in the sweep.
        final everyday = (width == 390) == (scale == 1);
        testWidgets(
          '${entry.key} at $width $brightness text $scale',
          tags: sweepUnless(everyday),
          (tester) async {
            tester.view.physicalSize = Size(width, 1400);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await tester.pumpWidget(entry.value(brightness));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
