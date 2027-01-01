// What an app in a browser draws before it is needed, unseen, so that its first page with
// tabs comes at once.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('each piece is drawn and goes, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(const MinimalApp(home: SizedBox.expand()));
      final app = tester.widget<RawDrawAhead>(find.byType(RawDrawAhead));
      final all = app.pieces.length + app.windowPieces.length;
      expect(all, greaterThan(0));
      const here = Key('here');
      await tester.pumpWidget(
        MinimalApp(
          brightness: brightness,
          home: RawDrawAhead(
            key: here,
            enabled: true,
            pieces: app.pieces,
            windowPieces: app.windowPieces,
            child: const SizedBox.expand(),
          ),
        ),
      );
      final piece = find.descendant(
        of: find.byKey(here),
        matching: find.byType(Positioned),
      );
      final seen = <Key?>{};
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.addAll(tester.widgetList(piece).map((one) => one.key));
      }
      expect(seen, hasLength(greaterThanOrEqualTo(all)));
      expect(piece, findsNothing);
    });
  }
}
