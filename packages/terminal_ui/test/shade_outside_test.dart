// A style's shadows fall outside the shape they are cast by: a frame of
// cells with no fill of its own shows the ground through it, not its shade.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

void main() {
  testWidgets('a shade falls outside its shape, never inside', (tester) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final path = Path()..addRect(const Rect.fromLTWH(20, 20, 60, 60));
      termPaintShadows(Canvas(recorder), path, const [
        BoxShadow(
          color: Color(0xFF000000),
          offset: Offset(0, 6),
          blurRadius: 8,
        ),
      ]);
      final picture = recorder.endRecording();
      final image = await picture.toImage(100, 100);
      final bytes = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      int alphaAt(int x, int y) => bytes.getUint8((y * 100 + x) * 4 + 3);
      // Inside the shape: nothing.
      expect(alphaAt(50, 50), 0);
      // Under it, past its edge: the shade.
      expect(alphaAt(50, 84), greaterThan(0));
    });
  });
}
