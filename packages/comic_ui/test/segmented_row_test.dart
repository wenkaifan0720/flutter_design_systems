// A segmented choice stands in one row while its labels fit side by side whole: the room beside each label gives
// (down to 8 a side) before the segments stack. Compact / Comfortable / Standard at 390 is one row, where it
// once became a stack of three full-width rows though "Standard" is shorter than "Comfortable". Labels that don't fit even with that least room still stack, at the reader's text size.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
// ignore: implementation_imports
import 'package:comic_ui/src/comic/parts/track.dart' show ComicTrackFace;

Future<void> _settings(
  WidgetTester tester,
  List<String> labels, {
  double scale = 1,
  double width = 390,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.runAsync(comicLoadFonts);
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 900),
        textScaler: TextScaler.linear(scale),
      ),
      child: MaterialApp(
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          ComicLocalizations.delegate,
        ],
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: ComicHost(
          child: ComicScaffold(
            topBar: const ComicAppBar(title: Text('Settings')),
            maxWidth: 640,
            body: ComicColumn(
              children: [
                ComicFormField(
                  const Text('Density'),
                  child: ComicSegmentedButton<int>(
                    segments: [
                      for (final (i, label) in labels.indexed)
                        ComicButtonSegment(i, label),
                    ],
                    value: 0,
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

RenderParagraph _words(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(ComicSegmentedButton<int>),
        matching: find.text(label),
      ),
    );

Rect _cell(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.text(label), matching: find.byType(ComicTrackFace))
      .first,
);

/// Whether [label] prints on one line, whole.
bool _oneLine(WidgetTester tester, String label) {
  final words = _words(tester, label);
  final painter = TextPainter(
    text: words.text,
    textDirection: words.textDirection,
    textScaler: words.textScaler,
  )..layout();
  final whole =
      (words.size.height - painter.height).abs() < 0.5 &&
      words.size.width >= painter.width - 0.5;
  painter.dispose();
  return whole;
}

void _row(WidgetTester tester, List<String> labels) {
  final tops = {
    for (final label in labels) _cell(tester, label).top.roundToDouble(),
  };
  expect(
    tops,
    hasLength(1),
    reason: '${labels.join(' / ')} should stand in one row, not ${tops.length}',
  );
  for (final label in labels) {
    expect(_oneLine(tester, label), isTrue, reason: '"$label" wrapped or cut');
    // The face stands 2 in from the cell; its words keep at least 8 from the face's side.
    final cell = _cell(tester, label), words = tester.getRect(find.text(label));
    expect(
      words.left - cell.left,
      greaterThanOrEqualTo(2 + 8 - 0.5),
      reason: label,
    );
    expect(
      cell.right - words.right,
      greaterThanOrEqualTo(2 + 8 - 0.5),
      reason: label,
    );
  }
}

void _stack(WidgetTester tester, List<String> labels) {
  final cells = [for (final label in labels) _cell(tester, label)];
  for (final (i, cell) in cells.indexed.skip(1)) {
    expect(cell.top, greaterThan(cells[i - 1].top), reason: labels[i]);
    expect(cell.width, moreOrLessEquals(cells.first.width, epsilon: 0.5));
  }
}

void main() {
  const density = ['Compact', 'Comfortable', 'Standard'];

  testWidgets('a density row of three at 390 stands in one row', (
    tester,
  ) async {
    await _settings(tester, density);
    _row(tester, density);
  });

  testWidgets('so does it right to left', (tester) async {
    await _settings(tester, density, direction: TextDirection.rtl);
    _row(tester, density);
  });

  testWidgets('a shorter label than the widest changes nothing', (
    tester,
  ) async {
    await _settings(tester, const ['Compact', 'Comfortable', 'Roomy']);
    _row(tester, const ['Compact', 'Comfortable', 'Roomy']);
  });

  testWidgets('labels that fit one width each still take one width', (
    tester,
  ) async {
    const mode = ['System', 'Light', 'Dark'];
    await _settings(tester, mode);
    _row(tester, mode);
    final widths = {
      for (final label in mode) _cell(tester, label).width.roundToDouble(),
    };
    expect(widths, hasLength(1));
  });

  testWidgets('four labels too long for 390 even with the least room stack', (
    tester,
  ) async {
    const four = ['Auto', 'Compact', 'Comfortable', 'Standard'];
    await _settings(tester, four);
    _stack(tester, four);
  });

  testWidgets('at 200% text the density labels stack, whole', (tester) async {
    await _settings(tester, density, scale: 2);
    _stack(tester, density);
    for (final label in density) {
      expect(_oneLine(tester, label), isTrue, reason: label);
    }
  });
}
