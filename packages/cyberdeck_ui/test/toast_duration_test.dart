// A toast stays as long as the app says: the duration given is the one kept,
// with or without an action; unless given, 4 s, or 10 s with an action, as
// on 1.0; persist keeps it. Cyberdeck's press and toggle motion stays within
// 150 ms.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Shelf extends StatelessWidget {
  const _Shelf(this.duration, {this.action = false, this.persist = false});

  final Duration? duration;
  final bool action;
  final bool persist;

  @override
  Widget build(BuildContext context) => Center(
    child: CyberdeckButton(
      onPressed: () => showCyberdeckToast(
        context,
        const Text('Book deleted'),
        actionLabel: action ? const Text('Undo') : null,
        onAction: action ? () {} : null,
        duration: duration,
        persist: persist,
      ),
      child: const Text('Delete'),
    ),
  );
}

void main() {
  test('a press and a toggle move within 150 ms', () {
    expect(
      RawMotion.durationOf(CyberdeckMotion.standard.state).inMilliseconds,
      lessThanOrEqualTo(150),
    );
    expect(
      RawMotion.durationOf(CyberdeckMotion.standard.toggle).inMilliseconds,
      lessThanOrEqualTo(150),
    );
  });

  Future<bool> shownAfter(
    WidgetTester tester,
    Duration wait, {
    Duration? duration,
    bool action = false,
    bool persist = false,
  }) async {
    await tester.pumpWidget(
      CyberdeckApp(
        home: _Shelf(duration, action: action, persist: persist),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CyberdeckButton));
    await tester.pump();
    await tester.pump(wait);
    await tester.pump(const Duration(milliseconds: 600));
    return find
        .textContaining(RegExp('book deleted', caseSensitive: false))
        .evaluate()
        .isNotEmpty;
  }

  testWidgets('unless given, a toast stays 4 s, and 10 s with an action', (
    tester,
  ) async {
    expect(
      await shownAfter(tester, const Duration(milliseconds: 3400)),
      isTrue,
    );
    expect(await shownAfter(tester, const Duration(seconds: 4)), isFalse);
    expect(
      await shownAfter(
        tester,
        const Duration(milliseconds: 9400),
        action: true,
      ),
      isTrue,
    );
    expect(
      await shownAfter(tester, const Duration(seconds: 10), action: true),
      isFalse,
    );
    expect(
      await shownAfter(tester, const Duration(seconds: 30), persist: true),
      isTrue,
    );
  });

  for (final action in [false, true]) {
    testWidgets(
      'a toast${action ? ' with an action' : ''} given 2 s leaves after 2 s',
      (tester) async {
        await tester.pumpWidget(
          CyberdeckApp(
            home: _Shelf(const Duration(seconds: 2), action: action),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CyberdeckButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1500));
        expect(
          find.textContaining(RegExp('book deleted', caseSensitive: false)),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(RegExp('book deleted', caseSensitive: false)),
          findsNothing,
        );
      },
    );
  }
}
