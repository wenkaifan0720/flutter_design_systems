@Tags(['alone'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/reader_tree.dart';

void main() {
  ReaderTreeBinding.ensureInitialized();

  // What has opened hangs from a node of the page, which goes with it or before.
  Future<void> opens(WidgetTester tester, {required bool together}) async {
    Widget page({required bool holds, required bool open}) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const Text('Page'),
          if (holds)
            Semantics(
              container: true,
              traversalParentIdentifier: 'menu',
              label: 'Open',
              child: const SizedBox(width: 40, height: 20),
            ),
          if (open)
            Semantics(
              key: const ValueKey('menu'),
              container: true,
              explicitChildNodes: true,
              traversalChildIdentifier: 'menu',
              child: const Text('In it'),
            ),
        ],
      ),
    );
    await tester.pumpWidget(page(holds: true, open: true));
    await tester.pumpWidget(page(holds: false, open: !together));
    await tester.pumpWidget(page(holds: false, open: false));
  }

  for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
    final on = TargetPlatformVariant.only(platform);

    testWidgets('finds what moves and is not sent again', (tester) async {
      await opens(tester, together: false);
      expect(
        tester.takeException(),
        isFlutterError.having(
          (error) => error.message,
          'message',
          allOf(contains('lose the page'), contains('not sent again')),
        ),
      );
    }, variant: on);

    testWidgets('lets pass what goes together', (tester) async {
      await opens(tester, together: true);
    }, variant: on);
  }

  testWidgets('asks nothing elsewhere', (tester) async {
    await opens(tester, together: false);
  }, variant: TargetPlatformVariant.mobile());
}
