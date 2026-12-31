// A toast is as wide as its words and its action need, and a short one stands on
// one line.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => ComicApp(home: home),
    show: (context, message, action) => showComicSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showComicSnackBar,
  );

  for (final window in const [402.0, 1200.0]) {
    testWidgets('a short toast stands on one line, in a window '
        '${window.round()} wide', (tester) async {
      tester.view
        ..physicalSize = Size(window, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const page = ValueKey('page');
      await tester.pumpWidget(const ComicApp(home: SizedBox(key: page)));
      showComicSnackBar(
        tester.element(find.byKey(page)),
        'Kept',
        actionLabel: 'Undo',
        onAction: () {},
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      // Its lettering is in capitals.
      double sizeOf(Finder words) => tester
          .widget<RichText>(
            find.descendant(of: words, matching: find.byType(RichText)).last,
          )
          .text
          .style!
          .fontSize!;
      expect(sizeOf(find.text('UNDO')), sizeOf(find.text('Kept')));
      expect(
        tester.getCenter(find.text('Kept')).dy,
        closeTo(tester.getCenter(find.byType(ComicButton)).dy, 4),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
