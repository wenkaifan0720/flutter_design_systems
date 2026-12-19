// Side by side, a term in caption type stands on its details' baseline,
// not above it.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

double _baseline(WidgetTester tester, String words) {
  final box = tester.renderObject<RenderBox>(find.text(words));
  // Read outside layout, as the intrinsics checks do.
  RenderObject.debugCheckingIntrinsics = true;
  try {
    final down = box.getDistanceToBaseline(TextBaseline.alphabetic)!;
    return box.localToGlobal(Offset(0, down)).dy;
  } finally {
    RenderObject.debugCheckingIntrinsics = false;
  }
}

void main() {
  testWidgets('a term shares its details\' baseline', (tester) async {
    await tester.pumpWidget(
      const PixelApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: PixelDescriptionList(
              items: [
                PixelDescription('Created', Text('Nov 17, 09:00')),
                PixelDescription('Time tracked', Text('1h 42m')),
              ],
            ),
          ),
        ),
      ),
    );
    for (final (term, details) in [
      ('Created', 'Nov 17, 09:00'),
      ('Time tracked', '1h 42m'),
    ]) {
      expect(_baseline(tester, term), closeTo(_baseline(tester, details), .5));
    }
  });
}
