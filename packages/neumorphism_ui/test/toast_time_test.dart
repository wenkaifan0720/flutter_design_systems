// Toasts stay long enough to read and to reach (family 1.0, call 15): a plain one at least 4 s, one with an action at
// least 10 s, a shorter duration raised to that, in the host's toaster and standing alone in the overlay. Printed
// (TOAST) for the READY: how long each stays on screen, in 100 ms steps.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final alone in [false, true]) {
    for (final action in [false, true]) {
      for (final asked in [null, const Duration(seconds: 1)]) {
        final where = alone ? 'alone' : 'toaster';
        final kind = action ? 'with an action' : 'plain';
        final least = action ? 10000 : 4000;
        testWidgets(
          '$where, $kind, duration ${asked?.inMilliseconds}: stays $least ms',
          (tester) async {
            late BuildContext context;
            await tester.pumpWidget(
              NeumorphicApp(
                home: Builder(
                  builder: (c) {
                    context = c;
                    return const SizedBox.expand();
                  },
                ),
              ),
            );
            await tester.pumpAndSettle();
            showNeumorphicSnackBar(
              context,
              message: 'Saved',
              actionLabel: action ? 'Undo' : null,
              onAction: action ? () {} : null,
              duration: asked,
              dismissLabel: alone ? 'Close' : null,
            );
            await tester.pump();
            expect(find.text('Saved'), findsOneWidget);
            var shown = 0;
            while (shown < 20000) {
              await tester.pump(const Duration(milliseconds: 100));
              if (find.text('Saved').evaluate().isEmpty) break;
              shown += 100;
            }
            debugPrint(
              'TOAST $where $kind (duration ${asked?.inMilliseconds}): on screen $shown ms',
            );
            expect(shown, greaterThanOrEqualTo(least));
            expect(shown, lessThan(least + 1000));
            await tester.pumpAndSettle();
          },
        );
      }
    }
  }
}
