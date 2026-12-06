import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets(
    'a resize inside one window class rebuilds no part that reads the theme',
    (tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      var builds = 0;
      late ComicThemeData seen;
      final reader = Builder(
        builder: (context) {
          builds++;
          seen = ComicTheme.of(context);
          return const SizedBox();
        },
      );
      Future<void> at(double width) async {
        tester.view.physicalSize = Size(width, 800);
        await tester.pump();
      }

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ComicTheme(data: ComicThemeData.offset(), child: reader),
        ),
      );
      expect((builds, seen.width), (1, 400));

      await at(560);
      expect(builds, 1, reason: 'still compact: no reader rebuilds');

      await at(700);
      expect(
        (builds, seen.width, seen.window),
        (2, 700, RawWindowSizeClass.medium),
      );

      await at(1100);
      expect((builds, seen.desk), (3, true));

      await at(1150);
      expect(builds, 3);
      // A lookup now reads the window's width as it is.
      expect(ComicTheme.of(tester.element(find.byWidget(reader))).width, 1150);
    },
  );
}
