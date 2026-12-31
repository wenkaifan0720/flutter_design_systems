// A text field asks the device what other apps can do with a chosen text. As
// long as nobody answers, the question keeps the field and its page.
import 'dart:developer' show reachabilityBarrier;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/text_actions.dart';

void main() {
  answerTextActions();

  // Whether a field that has left is let go before the collector has been round
  // [rounds] times. How many it takes differs from run to run.
  Future<bool> letGo(WidgetTester tester, {required int rounds}) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TextField())),
    );
    final field = WeakReference(tester.state(find.byType(EditableText)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    // In one go: between two, the device's own answer would come.
    await tester.runAsync(() async {
      for (var i = 0; i < rounds && field.target != null; i++) {
        await _collect();
      }
    });
    return field.target == null;
  }

  testWidgets('a field that has left is let go', (tester) async {
    expect(await letGo(tester, rounds: 100), isTrue);
  });

  testWidgets('it is kept while its question waits', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.processText,
      null,
    );
    expect(await letGo(tester, rounds: 10), isFalse);
  });
}

// Fills the memory until the collector has been round once more.
Future<void> _collect() async {
  final now = reachabilityBarrier;
  var filled = <List<int>>[];
  while (reachabilityBarrier == now) {
    await Future<void>.delayed(Duration.zero);
    filled.add(List.generate(30000, (i) => i));
    if (filled.length > 100) filled = [];
  }
}
