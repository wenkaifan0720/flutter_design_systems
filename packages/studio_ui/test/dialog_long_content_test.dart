// A dialog whose words outrun the window scrolls them between its title and
// its keys, which stay in view, and shows one scroll bar on a desktop.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('a long dialog scrolls its words, its keys in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext context;
    await tester.pumpWidget(
      StudioApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const StudioScreen(body: SizedBox());
          },
        ),
      ),
    );
    unawaited(
      showStudioDialog<void>(
        context: context,
        builder: (context) => StudioDialog(
          title: const Text('Session log'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (var i = 0; i < 60; i++) Text('Line $i of the log')],
          ),
          actions: [StudioButton(const Text('Close'), onPressed: () {})],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final window = tester.getRect(find.byType(StudioDialog));
    expect(window.height, lessThanOrEqualTo(500));
    final close = tester.getRect(find.text('Close'));
    expect(close.bottom, lessThanOrEqualTo(window.bottom));
    expect(close.top, greaterThanOrEqualTo(0));
    expect(tester.getRect(find.text('Session log')).top, greaterThan(0));
    // The words scroll: the last line comes into view under the wheel.
    final words = find.descendant(
      of: find.byType(StudioDialog),
      matching: find.byType(Scrollable),
    );
    expect(words, findsOneWidget);
    await tester.drag(find.text('Line 5 of the log'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final last = tester.getRect(find.text('Line 59 of the log'));
    expect(last.bottom, lessThanOrEqualTo(close.top));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a short dialog sets its words as before, no room added', (
    tester,
  ) async {
    await tester.pumpWidget(
      StudioApp(
        home: Center(
          child: StudioDialog(
            title: const Text('Discard this take?'),
            content: const Text('The 4 minutes you recorded will be gone.'),
            actions: [StudioButton(const Text('Keep'), onPressed: () {})],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final words = tester.getRect(
      find.text('The 4 minutes you recorded will be gone.'),
    );
    final key = tester.getRect(find.text('Keep'));
    // The words, then the large gap, then the key: nothing stretched.
    expect(key.top - words.bottom, lessThan(StudioSpacing.large + 24));
  });
}
