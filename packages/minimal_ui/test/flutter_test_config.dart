// Every test here runs with leak tracking, as Flutter's own do: a
// ChangeNotifier, a controller, a focus node or a picture a test or the
// package makes and never disposes fails the test that made it.
//
// What the test helpers make isn't told apart: that keeps a stack trace for
// every object a test makes and takes nearly half of a run's time. A test
// whose helper leaves an object behind says so itself, with
// `experimentalLeakTesting:`.
//
// Minimal's walks of whole gallery pages and app screens take the long
// walk's (below): tracked, a file of them grows test by test to gigabytes
// in one process and runs more than twice as long. Each part's own tests,
// and the apps' happy path, keep tracking.
import 'dart:async';

import 'package:flutter/foundation.dart';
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
  answerTextActions();
  await testMain();
}

/// The leak tracking a test that walks a whole gallery in one go runs
/// under: none of its own. Each part's own tests track it. Pass it as the
/// walk's `experimentalLeakTesting:`, importing this file:
///
/// ```dart
/// import 'flutter_test_config.dart' show longWalkLeakTesting;
///
/// testWidgets('every page draws', (tester) async {
///   // ...
/// }, experimentalLeakTesting: longWalkLeakTesting);
/// ```
LeakTesting get longWalkLeakTesting => LeakTesting.settings.withIgnoredAll();
