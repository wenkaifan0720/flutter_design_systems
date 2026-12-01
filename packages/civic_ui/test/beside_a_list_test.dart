// A record opened beside its list on a desktop (a book beside the reading
// list on a 1024 window, as the README's example shows it) stands in narrow
// columns. Its page heading keeps every word whole: it wraps between its
// words, a word wider than the column sets the heading smaller, down to
// three quarters of its size, and a word wider still stands on one line cut
// with an ellipsis; Flutter alone broke "Middlemarch" between two letters.
// The list's rows keep their status beside the title on a desktop, however
// narrow the column, the words wrapping beside it; a row narrower than 440
// stood every status under its title. On a phone every row of a list still
// stands its status under the title alike.

import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/fit_words.dart' show CivicFitWords;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screens_matrix.dart';
import 'words_whole.dart';

/// [child] at the top start of a window [window] wide, [room] wide.
Future<void> _show(
  WidgetTester tester,
  Widget child, {
  required double room,
  double window = 1024,
}) => showScreen(
  tester,
  MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    builder: (context, child) => CivicHost(child: child!),
    home: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(width: room, child: child),
    ),
  ),
  width: window,
  height: 768,
);

RenderParagraph _words(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

double _scale(RenderParagraph words) => words.textScaler.scale(100) / 100;

int _lineCount(RenderParagraph words) => words
    .getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: words.text.toPlainText().length,
      ),
    )
    .map((b) => b.top.round())
    .toSet()
    .length;

Widget _list(List<(String, String)> rows) => CivicListGroup(
  children: [
    for (final (title, status) in rows)
      CivicListRow(
        title: Text(title),
        subtitle: const Text('George Eliot'),
        trailing: CivicTag(label: Text(status)),
        onTap: () {},
      ),
  ],
);

/// Whether [status] stands beside [title] (on its first line, at the end)
/// rather than under it.
bool _beside(WidgetTester tester, String title, String status) {
  final words = tester.getRect(find.text(title));
  final tag = tester.getRect(find.text(status));
  return tag.top < words.top + 8 && tag.left > words.right;
}

void main() {
  setUpAll(loadScreenFonts);

  group('a page heading in a narrow column', () {
    testWidgets('keeps its size and its words with room', (tester) async {
      await _show(
        tester,
        const CivicPageHeading(Text('Middlemarch')),
        room: 600,
      );
      final words = _words(tester, 'Middlemarch');
      expect(_scale(words), 1);
      expect(_lineCount(words), 1);
    });

    testWidgets('sets smaller for a word wider than the column, whole', (
      tester,
    ) async {
      await _show(
        tester,
        const CivicPageHeading(Text('Middlemarch')),
        room: 900,
      );
      final word = _words(
        tester,
        'Middlemarch',
      ).getMinIntrinsicWidth(double.infinity);
      // The README's book page: a column narrower than its title's word.
      final room = (word * .9).floorToDouble();
      await _show(
        tester,
        const CivicPageHeading(Text('Middlemarch')),
        room: room,
      );
      final words = _words(tester, 'Middlemarch');
      expect(_lineCount(words), 1);
      expect(words.didExceedMaxLines, isFalse);
      expect(_scale(words), lessThan(1));
      expect(_scale(words), greaterThanOrEqualTo(CivicFitWords.least));
      expect(words.size.width, lessThanOrEqualTo(room));
      expect(brokenWords(tester), isEmpty);
    });

    testWidgets('wraps a long title between its words', (tester) async {
      const title = 'Middlemarch: A Study of Provincial Life';
      await _show(
        tester,
        const CivicPageHeading(Text('Middlemarch:')),
        room: 900,
      );
      final word = _words(
        tester,
        'Middlemarch:',
      ).getMinIntrinsicWidth(double.infinity);
      await _show(
        tester,
        const CivicPageHeading(Text(title)),
        room: (word * .9).floorToDouble(),
      );
      expect(_lineCount(_words(tester, title)), greaterThan(1));
      expect(brokenWords(tester), isEmpty);
    });

    testWidgets('cuts a word wider still with an ellipsis, on one line', (
      tester,
    ) async {
      await _show(
        tester,
        const CivicPageHeading(Text('Middlemarch')),
        room: 120,
      );
      final words = _words(tester, 'Middlemarch');
      expect(words.maxLines, 1);
      expect(words.overflow, TextOverflow.ellipsis);
      expect(_scale(words), CivicFitWords.least);
      expect(words.size.width, lessThanOrEqualTo(120));
    });
  });

  group("a list row's status", () {
    const rows = [
      ('Middlemarch', 'Reading'),
      ('The Left Hand of Darkness', 'Done'),
    ];

    testWidgets('stands beside the title in a desktop list 360 wide', (
      tester,
    ) async {
      await _show(tester, _list(rows), room: 360);
      for (final (title, status) in rows) {
        expect(_beside(tester, title, status), isTrue, reason: title);
      }
      expect(brokenWords(tester), isEmpty);
    });

    testWidgets('stands under the title on a phone, every row alike', (
      tester,
    ) async {
      await _show(tester, _list(rows), room: 358, window: 390);
      for (final (title, status) in rows) {
        expect(_beside(tester, title, status), isFalse, reason: title);
      }
    });

    testWidgets('stands under a word too wide to stand beside it', (
      tester,
    ) async {
      const word = 'Antidisestablishmentarianism';
      await _show(tester, _list(const [(word, 'Reading')]), room: 360);
      expect(_beside(tester, word, 'Reading'), isFalse);
    });
  });
}
