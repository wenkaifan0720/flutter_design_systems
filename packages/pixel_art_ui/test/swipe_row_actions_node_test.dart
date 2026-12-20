// A swipe row's actions are offered on the row's own node, beside its name
// and its press, so a screen reader finds them on the row it stands on.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  testWidgets("a pressing row offers its swipe actions on its own node", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      PixelApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: PixelSwipeActions(
              endActions: [PixelSwipeAction(label: 'Delete', onPressed: () {})],
              child: PixelListTile(title: const Text('Proof'), onTap: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getSemantics(find.text('Proof')).getSemanticsData();
    expect(row.label, 'Proof');
    expect(row.hasAction(SemanticsAction.tap), isTrue);
    expect(row.hasAction(SemanticsAction.customAction), isTrue);
    semantics.dispose();
  });
}
