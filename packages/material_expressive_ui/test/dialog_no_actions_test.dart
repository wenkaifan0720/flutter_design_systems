// A dialog without actions ends its content on its own 24 padding, not
// on the 24 gap that would stand above actions.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

Future<double> _gapUnder(WidgetTester tester, {required bool actions}) async {
  const content = ValueKey('content');
  await tester.pumpWidget(
    ExpressiveApp(
      home: Center(
        child: ExpressiveDialog(
          title: const Text('File'),
          content: const SizedBox(key: content, width: 200, height: 80),
          actions: actions
              ? [ExpressiveDialogAction(const Text('Close'), onPressed: () {})]
              : const <ExpressiveDialogAction>[],
        ),
      ),
    ),
  );
  final dialog = tester.getRect(
    find
        .descendant(
          of: find.byType(ExpressiveDialog),
          matching: find.byType(ExpressiveSurface),
        )
        .first,
  );
  return dialog.bottom - tester.getRect(find.byKey(content)).bottom;
}

void main() {
  testWidgets('no actions: the content ends on the padding', (tester) async {
    expect(await _gapUnder(tester, actions: false), 24);
  });

  testWidgets('actions keep their gap above them', (tester) async {
    expect(
      await _gapUnder(tester, actions: true),
      // The padding, the 24 above the actions and the actions.
      greaterThan(48),
    );
  });
}
