// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
// Copied from material_ui 1.12.0, test/clipboard_utils.dart, for the tests ported from
// its text field tests.

import 'package:flutter/services.dart';

class MockClipboard {
  MockClipboard({this.hasStringsThrows = false});

  final bool hasStringsThrows;

  dynamic clipboardData = <String, dynamic>{'text': null};

  Future<Object?> handleMethodCall(MethodCall methodCall) async {
    switch (methodCall.method) {
      case 'Clipboard.getData':
        return clipboardData;
      case 'Clipboard.hasStrings':
        if (hasStringsThrows) {
          throw Exception();
        }
        final clipboardDataMap = clipboardData as Map<String, dynamic>?;
        final text = clipboardDataMap?['text'] as String?;
        return <String, bool>{'value': text != null && text.isNotEmpty};
      case 'Clipboard.setData':
        clipboardData = methodCall.arguments;
    }
    return null;
  }
}
