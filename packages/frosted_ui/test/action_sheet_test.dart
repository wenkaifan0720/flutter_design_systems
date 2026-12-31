// An action sheet with more actions than fit keeps clear of a phone's bars and scrolls. On a phone it comes and goes by
// its own height, so that its movement can be seen.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/action_sheet.dart';

void main() {
  testActionSheet(
    app: (home) => FrostedApp(home: home),
    open: (context, rows) => showFrostedActionSheet<String>(
      context,
      builder: (_) => FrostedActionSheet<String>(
        title: const Text('Move to'),
        actions: [
          for (final row in rows)
            FrostedActionSheetAction(Text(row), value: row),
        ],
      ),
    ),
  );

  testWidgets('on a phone it is in sight early on its way in and late on its '
      'way out', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FrostedApp(
        home: Center(
          child: Builder(
            builder: (context) => FrostedButton(
              onPressed: () => showFrostedActionSheet<String>(
                context,
                builder: (_) => const FrostedActionSheet<String>(
                  title: Text('Move to'),
                  actions: [
                    FrostedActionSheetAction(Text('Inbox'), value: 'inbox'),
                  ],
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    double inSight() =>
        844 - tester.getTopLeft(find.byType(FrostedActionSheet<String>)).dy;

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 64));
    final coming = inSight();
    await tester.pumpAndSettle();
    final whole = inSight();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 64));
    final going = inSight();
    expect(coming, inExclusiveRange(whole * .25, whole));
    expect(going, inExclusiveRange(whole * .25, whole));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsNothing);
  });
}
