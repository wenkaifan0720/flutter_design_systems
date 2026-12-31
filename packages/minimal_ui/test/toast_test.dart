import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget _app(void Function(BuildContext context) onPress) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: Brightness.light,
  home: MinimalScaffold(
    body: Builder(
      builder: (context) => MinimalButton(
        onPressed: () => onPress(context),
        child: const Text('Go'),
      ),
    ),
  ),
);

void main() {
  testWidgets('a toast shows, then clears itself', (tester) async {
    await tester.pumpWidget(
      _app((context) => showMinimalSnackBar(context, 'Habit archived')),
    );
    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(find.text('Habit archived'), findsOneWidget);
    await tester.pump(MinimalChromeMetrics.toast);
    await tester.pumpAndSettle();
    expect(find.text('Habit archived'), findsNothing);
  });

  testWidgets('its one action runs and clears it at once', (tester) async {
    var undone = 0;
    await tester.pumpWidget(
      _app(
        (context) => showMinimalSnackBar(
          context,
          'Habit archived',
          actionLabel: 'Undo',
          onAction: () => undone += 1,
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(undone, 1);
    await tester.pumpAndSettle();
    expect(find.text('Habit archived'), findsNothing);
    // The timer that would have cleared it finds it already gone.
    await tester.pump(MinimalChromeMetrics.toastWithAction);
  });

  testWidgets('what it returns closes the toast', (tester) async {
    await tester.pumpWidget(_app((_) {}));
    final toast = showMinimalSnackBar(
      tester.element(find.text('Go')),
      'Saved',
    )!;
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
