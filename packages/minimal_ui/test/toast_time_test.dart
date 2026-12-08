// Toasts stay long enough to read and to reach (family 1.0, call 15): a plain
// one at least 4 s, one with an action at least 10 s, in the host's toaster and
// in the root overlay's (a page with no MinimalHost above it). Printed (TOAST)
// for the READY: how long each stays on screen, in 100 ms steps.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import 'support/plain_page.dart';

void main() {
  for (final alone in [false, true]) {
    for (final action in [false, true]) {
      final where = alone ? 'the root overlay' : 'the host';
      final kind = action ? 'with an action' : 'plain';
      final least = action ? 10000 : 4000;
      testWidgets(
        '$where, $kind: stays $least ms',
        (tester) async {
          late BuildContext context;
          final page = Builder(
            builder: (c) {
              context = c;
              return const SizedBox.expand();
            },
          );
          final theme = MinimalThemeData.standard(Brightness.light);
          await tester.pumpWidget(
            alone
                ? WidgetsApp(
                    color: const Color(0xFF000000),
                    pageRouteBuilder: minimalPages,
                    builder: (_, app) => MinimalTheme(data: theme, child: app!),
                    home: page,
                  )
                : MinimalApp(home: page),
          );
          await tester.pumpAndSettle();
          showMinimalSnackBar(
            context,
            'Saved',
            actionLabel: action ? 'Undo' : null,
            onAction: action ? () {} : null,
          );
          await tester.pump();
          await tester.pump();
          expect(find.text('Saved'), findsOneWidget);
          var shown = 0;
          while (shown < 20000) {
            await tester.pump(const Duration(milliseconds: 100));
            if (find.text('Saved').evaluate().isEmpty) break;
            shown += 100;
          }
          debugPrint('TOAST $where $kind: on screen $shown ms');
          expect(shown, greaterThanOrEqualTo(least));
          expect(shown, lessThan(least + 1000));
          await tester.pumpAndSettle();
        },
        // The root overlay's toaster stands for the overlay's life, one an
        // app; the test's end tears the overlay down without it.
        experimentalLeakTesting: alone
            ? LeakTesting.settings.withIgnored(
                notDisposed: const {
                  'OverlayEntry': null,
                  'ValueNotifier<_OverlayEntryWidgetState?>': null,
                },
              )
            : null,
      );
    }
  }
}
