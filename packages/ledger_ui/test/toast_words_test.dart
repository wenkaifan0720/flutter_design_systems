// A toast is as wide as its words and its action need, and stands in the middle.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    show: (context, message, action) => LedgerToast.show(
      context,
      message,
      actionLabel: action,
      onActionPressed: () {},
    ),
    showWithoutAction: LedgerToast.show,
  );

  for (final width in [834.0, 1440.0]) {
    testWidgets('a toast stands in the middle, its action as large as its '
        'words, at ${width.round()}', (tester) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      LedgerToast.show(
        page,
        'Moved',
        actionLabel: 'Undo',
        onActionPressed: () {},
      );
      await tester.pumpAndSettle();
      final toast = tester.getRect(find.byType(LedgerToastCard));
      expect(toast.center.dx, closeTo(width / 2, .6));
      expect(toast.width, lessThan(260));
      double sizeOf(String words) => tester
          .renderObject<RenderParagraph>(find.text(words))
          .text
          .style!
          .fontSize!;
      expect(sizeOf('Undo'), sizeOf('Moved'));
      await tester.pumpAndSettle(const Duration(seconds: 11));
    });
  }
}
