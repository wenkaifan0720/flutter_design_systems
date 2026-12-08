/// Under Reduce Motion every spring below ExpressiveHost lands at once, as
/// Compose cuts when the platform turns animations off: a menu, a dialog
/// and a bottom sheet open and close within a frame, each route finalized
/// once.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: ExpressiveHost(
        theme: ExpressiveThemeData.baseline(Brightness.light),
        brightness: Brightness.light,
        child: Center(child: child),
      ),
    ),
  ),
);

/// Opens with a tap on [open], expects [shown] at the next frame, closes
/// with [close] and expects it gone at the next frame, twice over.
Future<void> _cycle(
  WidgetTester tester, {
  required String open,
  required String shown,
  required Future<void> Function() close,
}) async {
  for (var round = 0; round < 2; round++) {
    await tester.tap(find.text(open));
    await tester.pump();
    expect(find.text(shown), findsOneWidget, reason: 'round $round: open');
    await close();
    await tester.pump();
    expect(find.text(shown), findsNothing, reason: 'round $round: closed');
    expect(tester.takeException(), isNull);
  }
}

void main() {
  testWidgets('a menu opens and closes within a frame', (tester) async {
    await tester.pumpWidget(
      _app(
        ExpressiveMenu(
          entries: [
            ExpressiveMenuItem(const Text('Archive'), onPressed: () {}),
          ],
          child: const Text('Trip'),
        ),
      ),
    );
    await _cycle(
      tester,
      open: 'Trip',
      shown: 'Archive',
      close: () => tester.tapAt(const Offset(1, 1)),
    );
  });

  testWidgets('a dialog opens and closes within a frame', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => GestureDetector(
            onTap: () => showExpressiveDialog<void>(
              context: context,
              builder: (_) => const Text('Hello'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await _cycle(
      tester,
      open: 'Open',
      shown: 'Hello',
      close: () async => Navigator.of(tester.element(find.text('Hello'))).pop(),
    );
  });

  testWidgets('a bottom sheet opens and closes within a frame', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => GestureDetector(
            onTap: () => showExpressiveBottomSheet<void>(
              context,
              builder: (_) => const SizedBox(height: 200, child: Text('Sheet')),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await _cycle(
      tester,
      open: 'Open',
      shown: 'Sheet',
      close: () async => Navigator.of(tester.element(find.text('Sheet'))).pop(),
    );
  });
}
