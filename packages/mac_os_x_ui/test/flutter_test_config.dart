import 'dart:async';

import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core_test/text_actions.dart';

/// Every test runs with leak tracking, as Flutter's own do, and with the
/// package's letters.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (!kIsWeb) {
    LeakTesting.enable();
    LeakTracking.warnForUnsupportedPlatforms = false;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  // In a browser the files never arrive; its tests use Flutter's test font.
  if (!kIsWeb) setUpAll(macOsXLoadFonts);
  answerTextActions();
  await testMain();
}
