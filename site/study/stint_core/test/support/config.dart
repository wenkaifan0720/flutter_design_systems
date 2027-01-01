import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What every test of the site runs under: a device that answers its text
/// fields, and semantics that end with the test.
///
/// A field asks the device what other apps can do with a chosen text. In a test
/// nobody answers, and the question that waits keeps the field, and the whole
/// page it is on, to the end of the file: gigabytes, where a file opens every
/// page of every edition. A package takes this in its own
/// `test/flutter_test_config.dart`, as Flutter looks for that file no higher.
///
/// A test that fails keeps the semantics [testWidgets] switched on for it, and
/// those after it in the file find none of theirs once one of them has shown
/// another view: one fault looks like eighty.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final semantics = <SemanticsHandle>{};
  FlutterMemoryAllocations.instance.addListener((event) {
    if (event.object case final SemanticsHandle handle) {
      if (event is ObjectCreated) semantics.add(handle);
      if (event is ObjectDisposed) semantics.remove(handle);
    }
  });
  tearDown(() {
    for (final handle in semantics.toList()) {
      handle.dispose();
    }
  });
  setUp(() {
    // A test without widgets has no fields, and no device to answer them.
    if (BindingBase.debugBindingType() == null) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.processText,
          (_) async => const <String, String>{},
        );
  });
  await testMain();
}
