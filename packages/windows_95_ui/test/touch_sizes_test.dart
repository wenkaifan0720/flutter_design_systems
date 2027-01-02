import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  final android = TargetPlatformVariant.only(TargetPlatform.android);

  TextStyle styleOf(WidgetTester tester, String words) => tester
      .widget<RichText>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style!;

  testWidgets('with a finger the letters are larger', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            final text = Win95Theme.of(context).textTheme;
            return Column(
              children: [
                Win95Text('Heading', style: text.heading),
                Win95Text('Title', style: text.title),
                Win95Text('Body', style: text.body),
                Win95Text('Caption', style: text.caption),
              ],
            );
          },
        ),
      ),
    );
    final heights = {
      for (final words in const ['Heading', 'Title', 'Body', 'Caption'])
        words:
            tester.getSize(find.text(words)).height /
            tester.view.devicePixelRatio,
    };
    expect(
      styleOf(tester, 'Body').fontFamily,
      win95RegisteredFamily('Win95 Sans 15'),
    );
    expect(heights, {'Heading': 22, 'Title': 19, 'Body': 19, 'Caption': 16});
  }, variant: android);

  testWidgets('and grow in small steps with the text size', (tester) async {
    final sizes = <double>[];
    for (final scale in const [0.8, 1.0, 1.2, 1.5, 1.8, 2.0, 3.0]) {
      await tester.pumpWidget(
        app(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Win95Theme(
              data: Win95ThemeData.light(),
              child: Builder(
                builder: (context) {
                  sizes.add(Win95Theme.of(context).textTheme.body.fontSize!);
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
    }
    expect(sizes, [11, 15, 18, 22, 26, 30, 45]);
  }, variant: android);
}
