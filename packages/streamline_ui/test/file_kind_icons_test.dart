// A picture and a document each have a glyph of their own, apart from a
// bare file's.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  test('image and document stand apart from file', () {
    expect(StreamlineIcons.image, isNot(StreamlineIcons.file));
    expect(StreamlineIcons.document, isNot(StreamlineIcons.file));
    expect(StreamlineIcons.image, isNot(StreamlineIcons.document));
  });

  testWidgets('both draw', (tester) async {
    await tester.pumpWidget(
      const StreamlineApp(
        home: Row(
          children: [
            StreamlineIcon(StreamlineIcons.image),
            StreamlineIcon(StreamlineIcons.document),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(StreamlineIcon), findsNWidgets(2));
  });
}
