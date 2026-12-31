// Every test here runs with leak tracking, as Flutter's own do: a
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
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core_test/text_actions.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (!kIsWeb) {
    LeakTesting.enable();
    LeakTracking.warnForUnsupportedPlatforms = false;
    // A check paints a field once more on a canvas that keeps no layers: those
    // the field makes for its selection stay behind there.
    LeakTesting.settings = LeakTesting.settings.withIgnored(
      classes: ['LeaderLayer'],
    );
  }
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await hyperLoadFonts();
  });
  answerTextActions();
  await testMain();
}
