// Expressive's own tests run with hit-test warnings fatal: a tap that lands
// on something other than the widget the finder named (a label or an icon
// under a pressable's ink) fails the test instead of warning, so each test
// taps the pressable itself (support/pressable.dart). The auth kit's tests
// over Expressive's rendition run in the kit's own composed project, as the
// kit wrote them, without this file.
//
// And with leak tracking, as ui_core's and Flutter's own do: a
// ChangeNotifier, a controller, a focus node or a picture a test or the
// package makes and never disposes fails the test that made it.
//
// What the test helpers make isn't told apart: that keeps a stack trace for
// every object a test makes and takes nearly half of a run's time. A test
// whose helper leaves an object behind says so itself, with
// `experimentalLeakTesting:`.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core_test/text_actions.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  if (!kIsWeb) {
    LeakTesting.enable();
    LeakTracking.warnForUnsupportedPlatforms = false;
    // A check paints a field once more on a canvas that keeps no layers: those
    // the field makes for its selection stay behind there.
    LeakTesting.settings = LeakTesting.settings.withIgnored(
      classes: ['LeaderLayer'],
    );
  }
  answerTextActions();
  await testMain();
}

/// The leak tracking a test that walks a whole gallery in one go runs
/// under, as ui_core's config has it: none of its own. Each part's own tests
/// track it. A walk passes it as its `experimentalLeakTesting:`.
LeakTesting get longWalkLeakTesting => LeakTesting.settings.withIgnoredAll();
