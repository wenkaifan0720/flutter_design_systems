import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // A narrow row wraps its words in the room its leading leaves: an avatar
  // is four cells wide (` AL `), not the one of a glyph.
  testWidgets('a narrow row wraps its words beside an avatar', (tester) async {
    await tester.runAsync(termLoadFonts);
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: TermListTile(
              leading: TermAvatar(name: 'Maya Reed'),
              title: Text('Maya Reed'),
              subtitle: Text(
                'Studio lead and the keeper of the studio map this week',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(TermListTile));
    final lines = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(TermListTile),
            matching: find.byType(Text),
          ),
        )
        .where((t) => t.data != null && t.data != 'MR' && t.data != 'Maya Reed')
        .toList();
    expect(lines.length, greaterThan(1));
    for (final line in lines) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byWidget(line),
      );
      final words = paragraph.getMaxIntrinsicWidth(double.infinity);
      final box = paragraph.localToGlobal(Offset.zero);
      expect(
        box.dx + words,
        lessThanOrEqualTo(row.right + 0.5),
        reason: '"${line.data}" runs past the row',
      );
      expect(
        paragraph.size.width + 0.5,
        greaterThanOrEqualTo(words),
        reason: '"${line.data}" is cut',
      );
    }
  });
}
