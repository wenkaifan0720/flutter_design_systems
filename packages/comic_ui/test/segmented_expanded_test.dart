// A segmented choice hugs its segments, or with expandedInsets (Material's SegmentedButton's name) fills its row less
// those insets: the Appearance and Density choices of one settings column end on one edge, where Appearance hugged its
// three short labels and Density filled the column.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
// ignore: implementation_imports
import 'package:comic_ui/src/comic/parts/track.dart'
    show ComicTrack, ComicTrackFace;

const _mode = ['System', 'Light', 'Dark'];
const _density = ['Compact', 'Comfortable', 'Standard'];

Widget _choice(String label, List<String> labels, EdgeInsetsGeometry? insets) =>
    ComicFormField(
      Text(label),
      child: ComicSegmentedButton<int>(
        expandedInsets: insets,
        segments: [
          for (final (i, word) in labels.indexed) ComicButtonSegment(i, word),
        ],
        value: 0,
        onChanged: (_) {},
      ),
    );

Future<void> _settings(
  WidgetTester tester, {
  EdgeInsetsGeometry? insets = EdgeInsets.zero,
  double width = 390,
  double scale = 1,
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
                _choice('Appearance', _mode, insets),
                _choice('Density', _density, insets),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _field(WidgetTester tester, int i) =>
    tester.getRect(find.byType(ComicFormField).at(i));

Rect _trough(WidgetTester tester, int i) => tester.getRect(
  find.descendant(
    of: find.byType(ComicFormField).at(i),
    matching: find.byType(ComicTrack),
  ),
);

Rect _cell(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.text(label), matching: find.byType(ComicTrackFace))
      .first,
);

void main() {
  for (final width in const [390.0, 1440.0]) {
    testWidgets(
      'at $width two filled choices in one column end on one edge, the column\'s',
      (tester) async {
        await _settings(tester, width: width);
        for (final i in [0, 1]) {
          expect(
            _trough(tester, i).left,
            moreOrLessEquals(_field(tester, i).left, epsilon: .5),
            reason: 'choice $i',
          );
          expect(
            _trough(tester, i).right,
            moreOrLessEquals(_field(tester, i).right, epsilon: .5),
            reason: 'choice $i',
          );
        }
        // Both stand in one row each. Segments share the width alike while the widest label fits (both at 1440,
        // System / Light / Dark at 390); past that each takes its own label's width and the room left is shared.
        for (final labels in [_mode, _density]) {
          final cells = [for (final label in labels) _cell(tester, label)];
          expect(
            {for (final c in cells) c.top.round()},
            hasLength(1),
            reason: labels.join(' / '),
          );
          if (width > 390 || labels == _mode) {
            expect(
              {for (final c in cells) c.width.round()},
              hasLength(1),
              reason: labels.join(' / '),
            );
          }
        }
      },
    );
  }

  testWidgets('without expandedInsets a choice still hugs its segments', (
    tester,
  ) async {
    await _settings(tester, insets: null);
    expect(
      _trough(tester, 0).width,
      lessThan(_field(tester, 0).width - 40),
      reason: 'System / Light / Dark hugs',
    );
    expect(
      _trough(tester, 0).left,
      moreOrLessEquals(_field(tester, 0).left, epsilon: .5),
    );
  });

  testWidgets('the insets are kept clear each side', (tester) async {
    await _settings(
      tester,
      insets: const EdgeInsetsDirectional.only(start: 12, end: 24),
    );
    for (final i in [0, 1]) {
      expect(
        _trough(tester, i).left - _field(tester, i).left,
        moreOrLessEquals(12, epsilon: .5),
      );
      expect(
        _field(tester, i).right - _trough(tester, i).right,
        moreOrLessEquals(24, epsilon: .5),
      );
    }
  });

  testWidgets('right to left too, the start inset at the right', (
    tester,
  ) async {
    await _settings(
      tester,
      insets: const EdgeInsetsDirectional.only(start: 12),
      direction: TextDirection.rtl,
    );
    for (final i in [0, 1]) {
      expect(
        _field(tester, i).right - _trough(tester, i).right,
        moreOrLessEquals(12, epsilon: .5),
      );
      expect(
        _trough(tester, i).left,
        moreOrLessEquals(_field(tester, i).left, epsilon: .5),
      );
    }
  });

  testWidgets(
    'at 200% text the filled density choice stacks at the full width',
    (tester) async {
      await _settings(tester, scale: 2);
      final cells = [for (final label in _density) _cell(tester, label)];
      for (final (i, cell) in cells.indexed.skip(1)) {
        expect(cell.top, greaterThan(cells[i - 1].top));
        expect(cell.width, moreOrLessEquals(cells.first.width, epsilon: .5));
      }
      expect(
        _trough(tester, 1).right,
        moreOrLessEquals(_field(tester, 1).right, epsilon: .5),
      );
    },
  );

  testWidgets('in an unbounded row it hugs', (tester) async {
    await tester.runAsync(comicLoadFonts);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          ComicLocalizations.delegate,
        ],
        home: ComicHost(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ComicSegmentedButton<int>(
              semanticLabel: 'Appearance',
              expandedInsets: EdgeInsets.zero,
              segments: [
                for (final (i, word) in _mode.indexed)
                  ComicButtonSegment(i, word),
              ],
              value: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ComicTrack)).width, lessThan(400));
  });

  test('its diagnostics name the insets', () {
    const button = ComicSegmentedButton<int>(
      expandedInsets: EdgeInsets.zero,
      segments: [ComicButtonSegment(0, 'One')],
    );
    expect(
      button.toDiagnosticsNode().toStringDeep(),
      contains('expandedInsets'),
    );
  });
}
