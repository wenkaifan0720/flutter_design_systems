// The family's floor on toasts: a toast stays long enough to read (4 s)
// and, with an action, to reach (10 s), whatever duration it is given; and
// Cyberdeck's press and toggle motion stays within 150 ms.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Shelf extends StatelessWidget {
  const _Shelf(this.duration, {this.action = false});

  final Duration duration;
  final bool action;

  @override
  Widget build(BuildContext context) => Center(
    child: CyberdeckButton(
      onPressed: () => showCyberdeckToast(
        context,
        'Book deleted',
        actionLabel: action ? 'Undo' : null,
        onAction: action ? () {} : null,
        duration: duration,
      ),
      child: const Text('Delete'),
    ),
  );
}

void main() {
  test('a press and a toggle move within 150 ms', () {
    expect(CyberdeckMotion.state.inMilliseconds, lessThanOrEqualTo(150));
    expect(CyberdeckMotion.toggle.inMilliseconds, lessThanOrEqualTo(150));
  });

  for (final action in [false, true]) {
    final least = Duration(seconds: action ? 10 : 4);
    testWidgets(
      'a toast${action ? ' with an action' : ''} given 1 s stays ${least.inSeconds} s',
      (tester) async {
        await tester.pumpWidget(
          CyberdeckApp(
            home: _Shelf(const Duration(seconds: 1), action: action),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CyberdeckButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          find.textContaining(RegExp('book deleted', caseSensitive: false)),
          findsOneWidget,
        );
        await tester.pump(least - const Duration(milliseconds: 800));
        expect(
          find.textContaining(RegExp('book deleted', caseSensitive: false)),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(RegExp('book deleted', caseSensitive: false)),
          findsNothing,
        );
      },
    );
  }
}
