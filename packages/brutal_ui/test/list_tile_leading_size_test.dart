// A row's leading square holds a glyph at 24 and a thumbnail at the size
// the row gives it, the words moving along with it.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _row({double? size}) => BrutalApp(
  home: Center(
    child: SizedBox(
      width: 360,
      child: BrutalListGroup(
        children: [
          if (size == null)
            const BrutalListTile(
              leading: SizedBox.expand(key: Key('lead')),
              title: Text('Glyph'),
            )
          else
            BrutalListTile(
              leading: const AspectRatio(
                key: Key('lead'),
                aspectRatio: 4 / 3,
                child: SizedBox.expand(),
              ),
              leadingSize: size,
              title: const Text('Thumbnail'),
            ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('a glyph is seated in a 24 square', (tester) async {
    await tester.pumpWidget(_row());
    expect(tester.getSize(find.byKey(const Key('lead'))), const Size(24, 24));
  });

  testWidgets('a thumbnail takes the size the row gives it', (tester) async {
    await tester.pumpWidget(_row(size: 56));
    expect(tester.getSize(find.byKey(const Key('lead'))), const Size(56, 42));
    final lead = tester.getRect(find.byKey(const Key('lead')));
    final words = tester.getRect(find.text('Thumbnail'));
    expect(words.left, greaterThan(lead.right));
  });
}
