// A masthead's title breaks no word. A record's page beside a list (a book
// opened beside its list on a 1024 window) has a narrow head: its title
// wraps between its words, a word wider than the room sets the title
// smaller, to three quarters of its size at the least, and a word wider
// still stands on one line, cut with an ellipsis. Flutter alone breaks such
// a word between two letters ("Middlemarc" over "h").
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

/// [title] in a desktop masthead [room] wide; its words as laid out.
Future<RenderParagraph> _title(
  WidgetTester t,
  String title,
  double room,
) async {
  t.view.physicalSize = const Size(1024, 768);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    WidgetsApp(
      key: UniqueKey(),
      color: const Color(0xFF000000),
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      builder: (context, _) => LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        child: Navigator(
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: room,
                child: LedgerTopBar(title: Text(title)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return t.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byType(LedgerTopBar),
      matching: find.text(title, findRichText: true),
    ),
  );
}

/// The size [words] are set at: Text.rich's span's, else the style it wraps
/// that span in.
double _size(RenderParagraph words) {
  final outer = words.text as TextSpan;
  final inner = outer.children!.single as TextSpan;
  return inner.style?.fontSize ?? outer.style!.fontSize!;
}

/// [words] laid out again as the paragraph lays them, for its lines.
TextPainter _lines(RenderParagraph words) => TextPainter(
  text: words.text,
  textDirection: words.textDirection,
  textScaler: words.textScaler,
  maxLines: words.maxLines,
  ellipsis: words.overflow == TextOverflow.ellipsis ? '…' : null,
  locale: words.locale,
  strutStyle: words.strutStyle,
  textWidthBasis: words.textWidthBasis,
  textHeightBehavior: words.textHeightBehavior,
)..layout(maxWidth: words.constraints.maxWidth);

/// How many lines [words] stand on.
int _lineCount(RenderParagraph words) {
  final painter = _lines(words);
  final count = painter.computeLineMetrics().length;
  painter.dispose();
  return count;
}

/// Each line of [words] starts and ends between two words.
void _expectWholeWords(RenderParagraph words) {
  final painter = _lines(words);
  addTearDown(painter.dispose);
  final text = words.text.toPlainText();
  var at = 0;
  while (at < text.length) {
    final line = painter.getLineBoundary(TextPosition(offset: at));
    expect(
      line.end == text.length ||
          text[line.end] == ' ' ||
          text[line.end - 1] == ' ',
      isTrue,
      reason:
          'a line ends inside a word: "${text.substring(line.start, line.end)}"',
    );
    at = line.end;
    while (at < text.length && text[at] == ' ') {
      at += 1;
    }
  }
}

void main() {
  setUpAll(ledgerLoadFonts);

  testWidgets('a title with room keeps its 40 and its words', (t) async {
    final words = await _title(t, 'Goals', 900);
    expect(_size(words), 40);
    expect(_lineCount(words), 1);
  });

  testWidgets('a word wider than the room sets the title smaller, whole', (
    t,
  ) async {
    const title = 'Middlemarch';
    final word = (await _title(
      t,
      title,
      900,
    )).getMinIntrinsicWidth(double.infinity);
    final room = (word * .9).floorToDouble();
    final words = await _title(t, title, room);
    expect(_lineCount(words), 1);
    expect(words.didExceedMaxLines, isFalse);
    expect(_size(words), lessThan(40));
    expect(_size(words), greaterThanOrEqualTo(30));
    expect(words.size.width, lessThanOrEqualTo(room));
  });

  testWidgets('a long title wraps between its words, set smaller', (t) async {
    const title = 'Middlemarch: A Study of Provincial Life';
    final word = (await _title(
      t,
      'Middlemarch:',
      900,
    )).getMinIntrinsicWidth(double.infinity);
    final words = await _title(t, title, (word * .9).floorToDouble());
    expect(_lineCount(words), greaterThan(1));
    expect(_size(words), lessThan(40));
    _expectWholeWords(words);
  });

  testWidgets('a word wider than the room at 30 is cut with an ellipsis', (
    t,
  ) async {
    const title = 'Supercalifragilisticexpialidocious';
    final words = await _title(t, title, 200);
    expect(_lineCount(words), 1);
    expect(words.didExceedMaxLines, isTrue);
    expect(_size(words), 30);
  });
}
