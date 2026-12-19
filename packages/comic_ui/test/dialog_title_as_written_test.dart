// A dialog's title is lettered in capitals by default; lettered: false shows
// it as written in the text face, for a name such as a file's.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TextStyle> _titleStyle(
  WidgetTester tester, {
  required bool lettered,
}) async {
  await tester.pumpWidget(
    ComicApp(
      home: ComicDialog(
        title: const Text('step-free-route.jpg'),
        lettered: lettered,
        content: const [Text('2.2 MB')],
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.widget<Text>(find.text('step-free-route.jpg')).style!;
}

void main() {
  testWidgets('lettered by default, in the display face', (tester) async {
    final style = await _titleStyle(tester, lettered: true);
    final face = ComicTheme.of(tester.element(find.byType(ComicDialog)))
        .type
        .typeface;
    expect(face.display.names(style.fontFamily!), isTrue);
  });

  testWidgets('as written in the text face, still the heading', (tester) async {
    final style = await _titleStyle(tester, lettered: false);
    final face = ComicTheme.of(tester.element(find.byType(ComicDialog)))
        .type
        .typeface;
    expect(face.display.names(style.fontFamily!), isFalse);
    expect(
      tester.getSemantics(find.text('step-free-route.jpg')),
      matchesSemantics(
        label: 'step-free-route.jpg',
        isHeader: true,
        namesRoute: true,
      ),
    );
  });
}
