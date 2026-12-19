// A dialog keeps to 440 unless asked for more, and the window still
// bounds it.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  for (final (asked, window, width) in [
    (null, 1440.0, 440.0),
    (760.0, 1440.0, 760.0),
    (760.0, 600.0, 600.0),
  ]) {
    testWidgets('asked $asked in $window: $width', (tester) async {
      tester.view.physicalSize = Size(window, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Content wider than any dialog fills it to its widest.
      const content = SizedBox(width: 2000, height: 10);
      await tester.pumpWidget(
        StreamlineApp(
          home: Center(
            child: asked == null
                ? const StreamlineDialog(content: content)
                : StreamlineDialog(maxWidth: asked, content: content),
          ),
        ),
      );
      expect(tester.getSize(find.byType(StreamlineDialog)).width, width);
    });
  }
}
