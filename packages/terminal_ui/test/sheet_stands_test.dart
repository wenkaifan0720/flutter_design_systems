// A sheet fades in where it stands, as a dialog does: at the foot of a narrow
// window and in the middle of a wide one.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  for (final (place, window) in [
    ('the foot of a narrow window', const Size(400, 800)),
    ('the middle of a wide one', const Size(1200, 800)),
  ]) {
    testWidgets('a sheet stands still at $place', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const TermApp(home: SizedBox.expand()));
      showTermSheet<void>(
        context: tester.element(find.byType(SizedBox).last),
        builder: (context) => const TermSheet(
          title: Text('Delivery note'),
          child: Text('Leave the parcel at the side door.'),
        ),
      ).ignore();
      final tops = <double>{};
      for (var ms = 0; ms < 1000; ms += 20) {
        await tester.pump(const Duration(milliseconds: 20));
        final opacity = tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.byType(TermSheet),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;
        if (opacity == 0) continue;
        tops.add(tester.getTopLeft(find.byType(TermSheet)).dy);
      }
      expect(tops, hasLength(1));
    });
  }
}
