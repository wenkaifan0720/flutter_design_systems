// Every test here runs with leak tracking, as Flutter's own do: a
// ChangeNotifier, a controller, a focus node or a picture a test or the
// package makes and never disposes fails the test that made it. What the
// test helpers make (a tester's own objects) is theirs to track.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/text_actions.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (!kIsWeb) {
    LeakTesting.enable();
    LeakTracking.warnForUnsupportedPlatforms = false;
    LeakTesting.settings = LeakTesting.settings.withIgnored(
      createdByTestHelpers: true,
    );
    // The program's one drawing off screen is over before a test begins: a short
    // first test would otherwise end while it still reads its picture. A browser
    // has none.
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await warmUpNorthernLights();
    });
  }
  answerTextActions();
  await testMain();
}
