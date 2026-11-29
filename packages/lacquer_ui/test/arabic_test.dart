// Folio in Arabic, right to left: every place and scene speaks Arabic, on
// screen and to a screen reader (no Latin word left but a file's name, an
// address and a version); no words
// are tracked, so Arabic's letters stay joined; the remove dialog quotes
// the book's title in the locale's marks («» in Arabic, “” in English),
// isolated from the sentence, so a Latin title in an Arabic sentence (and
// an Arabic one in English) keeps its own order, its last mark included.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Locale? locale,
  TextDirection direction = TextDirection.rtl,
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: FolioAppearance.light,
  initialDirection: direction,
  initialLocale: locale,
);

final _places = [
  for (final p in FolioPlace.values) (p.name, p, null as FolioScene?),
  for (final s in FolioScene.values) (s.name, FolioPlace.library, s),
];

// What stays Latin in Arabic: a file's name, an address, a version.
const _latin = ['CSV', 'folio-library.csv', 'iris@folio.example', '0.1.0'];

void main() {
  setUpAll(loadLacquerFonts);

  test('dir=rtl alone opens Folio in Arabic; lang wins', () {
    expect(
      FolioPrefs(direction: TextDirection.rtl).direction,
      TextDirection.rtl,
    );
    expect(
      FolioPrefs(locale: const Locale('ar')).direction,
      TextDirection.rtl,
      reason: 'Arabic reads right to left',
    );
    expect(FolioWords.parseInt('٣٠٠'), 300, reason: "Arabic's digits parse");
    expect(FolioWords.ar.n(188), '١٨٨');
    // The counted noun agrees with its number.
    expect(FolioWords.ar.ofPages(304), 'من ٣٠٤ صفحات');
    expect(FolioWords.ar.ofPages(224), 'من ٢٢٤ صفحةً');
    expect(FolioWords.ar.ofPages(100), 'من ١٠٠ صفحة');
    expect(FolioWords.ar.toGo(7), 'بقي ٧ كتب حتى نهاية ديسمبر');
  });

  for (final (name, place, scene) in _places) {
    for (final width in const [390.0, 1440.0]) {
      testWidgets('$name at ${width.toInt()} in Arabic: no Latin word, no '
          'tracking', (tester) async {
        final semantics = tester.ensureSemantics();
        window(tester, width, 3000);
        await tester.pumpWidget(_folio(place: place, scene: scene));
        await settle(tester, 90);
        final latin = RegExp('[A-Za-z]');
        String arabic(String words) {
          for (final keep in _latin) {
            words = words.replaceAll(keep, '');
          }
          return words;
        }

        // What a screen reader says: every node's name, value, hint and
        // tooltip.
        void heard(SemanticsNode node) {
          final data = node.getSemanticsData();
          for (final words in [
            data.label,
            data.value,
            data.hint,
            data.tooltip,
          ]) {
            expect(
              latin.hasMatch(arabic(words)),
              isFalse,
              reason: 'a screen reader hears "$words" in Arabic',
            );
          }
          node.visitChildren((child) {
            heard(child);
            return true;
          });
        }

        heard(
          tester
              .renderObject(find.byType(FolioApp))
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        semantics.dispose();
        for (final p in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          expect(
            latin.hasMatch(arabic(p.text.toPlainText())),
            isFalse,
            reason: '"${p.text.toPlainText()}" is in Arabic',
          );
          p.text.visitChildren((span) {
            final spacing = span.style?.letterSpacing ?? 0;
            expect(
              spacing,
              lessThanOrEqualTo(0),
              reason:
                  '"${p.text.toPlainText()}" untracked right to left '
                  '($spacing)',
            );
            return true;
          });
        }
      });
    }
  }

  testWidgets("the remove question quotes the title in the locale's marks", (
    tester,
  ) async {
    window(tester, 390);
    await tester.pumpWidget(_folio(scene: FolioScene.delete));
    await settle(tester, 90);
    expect(find.text('إزالة «\u2068غاتسبي العظيم\u2069»؟'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _folio(scene: FolioScene.delete, direction: TextDirection.ltr),
    );
    await settle(tester, 90);
    expect(find.text('Remove “\u2068The Great Gatsby\u2069”?'), findsOneWidget);
  });

  // The boxes of [text]'s characters [from] to [to] laid out [direction].
  Rect span(String text, TextDirection direction, int from, int to) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: LacquerThemeData.preset(
          'noire',
          Brightness.light,
        ).textTheme.title,
      ),
      textDirection: direction,
    )..layout();
    final boxes = painter.getBoxesForSelection(
      TextSelection(baseOffset: from, extentOffset: to),
    );
    painter.dispose();
    return boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
  }

  test('a Latin title in the Arabic question keeps its last mark', () {
    final text = FolioWords.ar.removeTitle('Gatsby!');
    final word = text.indexOf('Gatsby');
    final bang = text.indexOf('!');
    final title = span(text, TextDirection.rtl, word, word + 6);
    final mark = span(text, TextDirection.rtl, bang, bang + 1);
    expect(
      mark.left,
      greaterThanOrEqualTo(title.right - 0.5),
      reason: '"Gatsby!" reads left to right, its "!" after the y',
    );
  });

  test('an Arabic title in the English question keeps its last mark', () {
    final text = FolioWords.en.removeTitle('غاتسبي!');
    final word = text.indexOf('غاتسبي');
    final bang = text.indexOf('!');
    final title = span(text, TextDirection.ltr, word, word + 6);
    final mark = span(text, TextDirection.ltr, bang, bang + 1);
    expect(
      mark.right,
      lessThanOrEqualTo(title.left + 0.5),
      reason: '"غاتسبي!" reads right to left, its "!" at its left',
    );
  });
}
