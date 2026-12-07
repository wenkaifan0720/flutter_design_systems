// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// Copied from material_ui 1.12.0, test/live_text_utils.dart, for the tests ported from
// its text field tests.
// The finder looks for ui_core's word: RawTextSelectionMenu shows Live Text
// as "Scan text" on every platform.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A mock class to control the return result of Live Text input functions.
class LiveTextInputTester {
  /// Creates a [LiveTextInputTester] and installs a mock handler on
  /// [SystemChannels.platform].
  LiveTextInputTester() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, _handler);
  }

  /// Whether the mock Live Text input is enabled.
  bool mockLiveTextInputEnabled = false;

  Future<Object?> _handler(MethodCall methodCall) async {
    // Need to set Clipboard.hasStrings method handler because when showing
    // the tool bar, the Clipboard.hasStrings will also be invoked. If this
    // isn't handled, an exception will be thrown.
    if (methodCall.method == 'Clipboard.hasStrings') {
      return <String, bool>{'value': true};
    }
    if (methodCall.method == 'LiveText.isLiveTextInputAvailable') {
      return mockLiveTextInputEnabled;
    }
    return false;
  }

  /// Removes the mock handler from [SystemChannels.platform].
  void dispose() {
    assert(
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .checkMockMessageHandler(SystemChannels.platform.name, _handler),
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  }
}

/// Finds the Live Text entry of the field's menu.
Finder findLiveTextButton() => find.text('Scan text');
