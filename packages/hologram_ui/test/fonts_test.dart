// loadHologramFonts registers Sora under the family the text theme names: a
// word set in the theme's type takes Sora's widths, not the test font's.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

double _width(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Hologram', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  // One test: a font loads once in a test's process.
  testWidgets('loadHologramFonts sets the theme type in Sora', (tester) async {
    final style = HologramThemeData.night().textTheme.label;
    final before = _width(style);
    await tester.runAsync(loadHologramFonts);
    expect(_width(style), isNot(before));
  });
}
