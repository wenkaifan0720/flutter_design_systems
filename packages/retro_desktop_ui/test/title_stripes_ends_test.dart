import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// A front window that closes but neither zooms nor folds: its title's
// stripes end as far from the bar's end as the close box starts from its
// start. They stopped 6 short, an empty slot where no box stands.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('stripes end where the close box starts (${direction.name})', (
      t,
    ) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        RetroDesktopApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: RetroDesktopWindowScope(
                active: true,
                compact: true,
                child: RetroDesktopWindow(
                  title: const Text('Task details'),
                  onClose: () {},
                  child: const SizedBox(height: 100),
                ),
              ),
            ),
          ),
        ),
      );
      final window = t.getRect(find.byType(RetroDesktopWindow));
      final paints = [
        for (final e
            in find
                .descendant(
                  of: find.byType(RetroDesktopWindow),
                  matching: find.byType(RetroDesktopPixelPaint),
                )
                .evaluate())
          t.getRect(find.byWidget(e.widget)),
      ].where((r) => r.top < window.top + 40).toList();
      final closeBox = paints.firstWhere((r) => r.height == 13);
      final stripes = paints.where((r) => r.height == 12).toList();
      final ltr = direction == TextDirection.ltr;
      final boxInset = ltr
          ? closeBox.left - window.left
          : window.right - closeBox.right;
      final far = ltr
          ? stripes.map((r) => r.right).reduce((a, b) => a > b ? a : b)
          : stripes.map((r) => r.left).reduce((a, b) => a < b ? a : b);
      final stripeInset = ltr ? window.right - far : far - window.left;
      expect(stripeInset, boxInset);
    });
  }
}
