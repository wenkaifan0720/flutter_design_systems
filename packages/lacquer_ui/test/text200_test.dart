// Twice the text at a phone's width holds. No segment, button,
// field or readout is cut short ("N…", "Pass…", "SAVE B…", "27 Nov…",
// "UPDATE PROGRE…": a button's words wrap to a second line instead, the
// button growing round them with room above and below):
// segments wrap at their own width, the form's actions and its Pages and
// Started fields stack when their words need the width, "200%" stays on
// one line; the app bar's title clears its band; the current place's mark
// clears the bar's top line; a rail too short for its places scrolls; a
// chart's axis words grow with the text and keep inside the chart; no word
// is broken inside. Segments that don't fit side by side wrap onto
// balanced rows (two and two, not three and one), each row the control's
// whole width. A chart's x labels thin at a regular step (Mon, Wed, Fri,
// Sun), never an uneven one.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';
import 'palettes.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Brightness b = Brightness.light,
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: b == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: TextDirection.ltr,
  textScale: 2,
);

void _whole(WidgetTester tester, String words) {
  final found = find.text(words, findRichText: true);
  expect(found, findsWidgets, reason: '"$words" is shown');
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: found,
      matching: find.byType(RichText),
      matchRoot: true,
    ),
  )) {
    expect(p.didExceedMaxLines, isFalse, reason: '"$words" is whole');
    final box = p.getMaxIntrinsicWidth(double.infinity);
    expect(
      p.size.width + 0.5,
      greaterThanOrEqualTo(box),
      reason: '"$words" has the width its letters need',
    );
  }
}

void main() {
  setUpAll(loadLacquerFonts);

  for (final b in Brightness.values) {
    testWidgets(
      'Settings at 200% and 390 by ${b.name}: segments and readout whole',
      (tester) async {
        window(tester, 390);
        await tester.pumpWidget(_folio(place: FolioPlace.settings, b: b));
        await settle(tester);
        for (final w in ['Day', 'Night', 'System']) {
          _whole(tester, w);
        }
        _whole(tester, '200%');
        final readout = paragraphOf(tester, find.text('200%'));
        expect(
          readout.getMinIntrinsicHeight(readout.size.width),
          lessThan(readout.text.style!.fontSize! * 2 * 1.8),
          reason: '"200%" on one line',
        );
      },
    );

    testWidgets('Notes at 200% and 390 by ${b.name}: segments whole', (
      tester,
    ) async {
      window(tester, 390);
      await tester.pumpWidget(_folio(place: FolioPlace.notes, b: b));
      await settle(tester);
      for (final w in ['All', 'Passages', 'Thoughts']) {
        _whole(tester, w);
      }
    });

    testWidgets(
      'Add a book at 200% and 390 by ${b.name}: actions and date whole',
      (tester) async {
        window(tester, 390);
        await tester.pumpWidget(_folio(scene: FolioScene.add, b: b));
        await settle(tester, 90);
        _whole(tester, 'SAVE BOOK');
        _whole(tester, 'CANCEL');
        _whole(tester, '27 November');
      },
    );

    testWidgets(
      'Library at 200% and 390 by ${b.name}: a long button wraps, never cut short',
      (tester) async {
        window(tester, 390);
        await tester.pumpWidget(_folio(b: b));
        await settle(tester);
        final words = paragraphOf(tester, find.text('UPDATE PROGRESS'));
        expect(words.didExceedMaxLines, isFalse, reason: 'its words whole');
        final button = tester.getRect(
          find.ancestor(
            of: find.text('UPDATE PROGRESS'),
            matching: find.byType(LacquerButton),
          ),
        );
        final box = words.localToGlobal(Offset.zero) & words.size;
        expect(
          box.left >= button.left && box.right <= button.right,
          isTrue,
          reason: 'its words within the button, side to side',
        );
        expect(
          box.top - button.top,
          greaterThanOrEqualTo(4),
          reason: 'the button grows round both lines, with room above',
        );
        expect(
          button.bottom - box.bottom,
          greaterThanOrEqualTo(4),
          reason: 'and room below',
        );
      },
    );

    testWidgets(
      'Library at 200% and 390 by ${b.name}: title clear of the band, the mark clear of the bar',
      (tester) async {
        window(tester, 390);
        await tester.pumpWidget(_folio(b: b));
        await settle(tester);
        final title = paragraphOf(
          tester,
          find.descendant(
            of: find.byType(LacquerAppBar),
            matching: find.text('Library'),
          ),
        );
        final titleBox = title.localToGlobal(Offset.zero) & title.size;
        final band = rectOf(tester, find.byType(LacquerFrameBand));
        // The title's lowest ink: its box less the half-leading under its
        // last line, plus its descent.
        final painter = TextPainter(
          text: title.text,
          textDirection: title.textDirection,
          textScaler: title.textScaler,
          maxLines: title.maxLines,
          strutStyle: title.strutStyle,
          textHeightBehavior: title.textHeightBehavior,
        )..layout(maxWidth: title.size.width);
        final lines = painter.computeLineMetrics();
        painter.dispose();
        final last = lines.last;
        final inkBottom = titleBox.top + last.baseline + last.descent;
        expect(
          band.top - inkBottom,
          greaterThanOrEqualTo(2),
          reason: 'the title clears the band',
        );
        // The current place's glyph and the room above it for its mark.
        final shot = await shoot(tester);
        final theme = lacquerPreset('noire', b);
        final bar = tester.getRect(find.byType(LacquerScaffold)).bottom;
        final glyph = rectOf(tester, find.byIcon(LucideIcons.libraryBig));
        // The bar's top line: the first row above the glyph that is the line.
        var top = glyph.top.floor() - 1;
        while (top > bar - 120 &&
            deltaE(
                  shot.at(glyph.center.dx.floor() + 40, top),
                  theme.colors.line,
                ) >
                6) {
          top--;
        }
        expect(
          glyph.top - top,
          greaterThanOrEqualTo(10),
          reason: 'room for the mark between the bar\'s line and the glyph',
        );
        // Nothing of the mark touches the line's row or the row under it.
        for (
          var x = glyph.left.floor() - 20;
          x < glyph.right.ceil() + 20;
          x++
        ) {
          expect(
            deltaE(shot.at(x, top + 1), theme.colors.background),
            lessThan(6),
            reason: 'the row under the bar\'s line is clear at x $x',
          );
        }
      },
    );
  }

  // A landscape phone at twice the text: five places outgrow the rail, which
  // scrolls to the last one instead of overflowing (the gallery's rail at
  // 720 by 220 overflowed by 41 px).
  testWidgets('a rail too short for its places at 200% scrolls to the last', (
    tester,
  ) async {
    window(tester, 720, 360);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      host(
        lacquerPreset('noire', Brightness.dark),
        LacquerScaffold(
          destinations: const [
            LacquerDestination(
              icon: Icon(LucideIcons.libraryBig),
              label: Text('Library'),
            ),
            LacquerDestination(
              icon: Icon(LucideIcons.notebookPen),
              label: Text('Notes'),
            ),
            LacquerDestination(
              icon: Icon(LucideIcons.bookmark),
              label: Text('Saved'),
            ),
            LacquerDestination(
              icon: Icon(LucideIcons.settings),
              label: Text('Settings'),
            ),
            LacquerDestination(
              icon: Icon(LucideIcons.info),
              label: Text('About'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(),
        ),
      ),
    );
    await settle(tester);
    expect(
      tester.takeException(),
      isNull,
      reason: 'the rail does not overflow',
    );
    final last = find.text('About').first;
    expect(
      rectOf(tester, last).bottom,
      greaterThan(360),
      reason: 'the last place starts out of the window',
    );
    await tester.ensureVisible(last);
    await settle(tester);
    expect(
      rectOf(tester, last).bottom,
      lessThanOrEqualTo(360),
      reason: 'the rail scrolls to it',
    );
  });
  testWidgets("a chart's axis words grow with the text and keep inside it", (
    tester,
  ) async {
    window(tester, 390, 400);
    final theme = lacquerPreset('noire', Brightness.light);
    // At a text scale: the lowest row the chart inks, the height of the run
    // of rows above it (the x labels), the chart's foot, and whether
    // anything inks before the chart's start (a y label pushed out).
    Future<(int, int, double, bool)> words(double scale) async {
      await tester.pumpWidget(
        host(
          theme,
          MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 400),
              textScaler: TextScaler.linear(scale),
            ),
            child: const Center(
              child: SizedBox(
                width: 270,
                child: LacquerLineChart(
                  semanticLabel: 'Pages a day',
                  categories: ['Mon', 'Tue', 'Wed'],
                  xAxis: LacquerChartXAxis.band,
                  series: [
                    LacquerChartSeries(
                      label: 'Pages',
                      points: [
                        LacquerChartPoint(0, 12),
                        LacquerChartPoint(1, 1200),
                        LacquerChartPoint(2, 18),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      final shot = await shoot(tester);
      final chart = rectOf(tester, find.byType(LacquerLineChart));
      final ground = shot.at(2, 398);
      bool inked(int y, int from, int to) {
        for (var x = from; x < to; x++) {
          if (deltaE(shot.at(x, y), ground) > 6) return true;
        }
        return false;
      }

      final left = chart.left.ceil(), right = chart.right.floor();
      var y = 399;
      while (y > chart.top && !inked(y, left, right)) {
        y--;
      }
      final lowest = y;
      while (y > chart.top && inked(y, left, right)) {
        y--;
      }
      var before = false;
      for (var r = chart.top.floor(); r < 400 && !before; r++) {
        before = inked(r, 0, left);
      }
      return (lowest, lowest - y, chart.bottom, before);
    }

    final one = await words(1);
    final two = await words(2);
    expect(
      two.$2,
      greaterThanOrEqualTo(one.$2 * 1.7),
      reason:
          'the x labels at 200% stand near twice as tall '
          '(${one.$2} rows, then ${two.$2})',
    );
    expect(
      two.$1,
      lessThan(two.$3),
      reason: 'the x labels stand inside the chart, over its foot',
    );
    expect(two.$4, isFalse, reason: 'the y labels stand inside the chart');
  });

  // Segments: on one row while they fit; else on as few rows as hold them,
  // their counts even (longer rows first), each row the control's whole
  // width. Every segmented control on Settings and Notes, in English and in
  // Arabic, at 200% on a phone, a tablet and a desk, and at 1x on a phone.
  for (final place in const [FolioPlace.settings, FolioPlace.notes]) {
    for (final (scale, width) in const [
      (2.0, 390.0),
      (2.0, 768.0),
      (2.0, 1440.0),
      (1.0, 390.0),
    ]) {
      for (final arabic in const [false, true]) {
        final name =
            '${place.name} at ${(scale * 100).round()}% and ${width.toInt()}'
            '${arabic ? ' in Arabic' : ''}';
        testWidgets('$name: segments in balanced rows, each the whole width', (
          tester,
        ) async {
          window(tester, width, 4000);
          await tester.pumpWidget(
            FolioApp(
              initialPlace: place,
              initialAppearance: FolioAppearance.light,
              initialDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
              textScale: scale,
            ),
          );
          await settle(tester);
          final controls = find.byWidgetPredicate(
            (w) => w is LacquerSegmentedButton,
          );
          expect(controls, findsWidgets);
          final wrapped = _segmentRows(tester, controls, oneRow: scale == 1);
          if (place == FolioPlace.settings &&
              scale == 2 &&
              width == 390 &&
              !arabic) {
            expect(wrapped, greaterThan(0), reason: 'Frame wraps at 200%');
          }
        });
      }
    }
  }

  // Wrapped, a control fills its row whether it was asked to or not: four
  // segments too wide for 300 at 200% stand two and two, each row 300 wide.
  for (final expand in const [false, true]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'four segments in 300 at 200%, ${expand ? 'expanded' : 'hugging'}, '
        '${direction.name}: two rows of two, each the whole width',
        (tester) async {
          window(tester, 390);
          await tester.pumpWidget(
            host(
              lacquerPreset('noire', Brightness.light),
              direction: direction,
              MediaQuery(
                data: const MediaQueryData(
                  size: Size(390, 844),
                  textScaler: TextScaler.linear(2),
                ),
                child: Center(
                  child: SizedBox(
                    width: 300,
                    child: LacquerSegmentedButton<int>(
                      semanticLabel: 'Frame',
                      expand: expand,
                      segments: [
                        for (final (i, w) in const [
                          'Ribbed',
                          'Chevron',
                          'Pearl',
                          'Plain',
                        ].indexed)
                          LacquerSegment(value: i, label: Text(w)),
                      ],
                      value: 0,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await settle(tester);
          final controls = find.byWidgetPredicate(
            (w) => w is LacquerSegmentedButton,
          );
          expect(_segmentRows(tester, controls), 1, reason: 'it wraps');
        },
      );
    }
  }

  // A chart's x labels at a regular step from the first: every one, or
  // every second (Mon, Wed, Fri, Sun), never Mon, Wed, Fri, Sat. The
  // progress page's charts at 200% and 1x on a phone, in English and Arabic.
  for (final (scale, arabic) in const [
    (2.0, false),
    (2.0, true),
    (1.0, false),
    (1.0, true),
  ]) {
    testWidgets('Your reading at ${(scale * 100).round()}% and 390'
        '${arabic ? ' in Arabic' : ''}: x labels at a regular step', (
      tester,
    ) async {
      window(tester, 390, 3000);
      await tester.pumpWidget(
        FolioApp(
          initialScene: FolioScene.progress,
          initialAppearance: FolioAppearance.light,
          initialDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          textScale: scale,
        ),
      );
      await settle(tester, 90);
      var thinned = false;
      for (final (chart, days) in [
        (find.byType(LacquerAreaChart), true),
        (find.byType(LacquerBarChart), false),
      ]) {
        expect(chart, findsOneWidget);
        final labels = <(double, double)>[];
        for (final paint in tester.renderObjectList<RenderCustomPaint>(
          find.descendant(of: chart, matching: find.byType(CustomPaint)),
        )) {
          final canvas = _Words();
          paint.painter?.paint(canvas, paint.size);
          labels.addAll(canvas.words);
        }
        // The x labels: the lowest row of words.
        final foot = labels.map((l) => l.$1).reduce(math.max);
        final xs = [
          for (final l in labels)
            if ((l.$1 - foot).abs() < 0.5) l.$2,
        ]..sort();
        expect(xs.length, greaterThanOrEqualTo(2), reason: 'labels: $xs');
        final gaps = [for (var i = 1; i < xs.length; i++) xs[i] - xs[i - 1]];
        for (final g in gaps) {
          expect(g, closeTo(gaps.first, 1), reason: 'one step: $gaps');
        }
        if (days && xs.length < 7) thinned = true;
      }
      if (scale == 2 && !arabic) {
        expect(thinned, isTrue, reason: 'the weekdays thin at 200%');
      }
    });
  }

  // No word is broken inside: every paragraph on every place and scene at
  // 200% and 390 is at least as wide as its widest word. A paragraph cut
  // short on purpose (a title's ellipsis) is the other laws' business.
  for (final (name, place, scene) in [
    for (final p in FolioPlace.values) (p.name, p, null),
    for (final s in FolioScene.values) (s.name, FolioPlace.library, s),
  ]) {
    testWidgets('$name at 200% and 390: no word broken inside', (tester) async {
      window(tester, 390);
      await tester.pumpWidget(_folio(place: place, scene: scene));
      await settle(tester, 90);
      for (final p in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        if (p.didExceedMaxLines) continue;
        // The platform's plain face (About's plain tile) is the test's square
        // font here, not a face a reader sees: its words are not measured.
        if (p.text.style?.fontFamily == null) continue;
        final word = p.getMinIntrinsicWidth(double.infinity);
        expect(
          p.size.width + 0.5,
          greaterThanOrEqualTo(word),
          reason: '"${p.text.toPlainText()}" has room for its widest word',
        );
      }
    });
  }
}

// A canvas that keeps each paragraph's row and the middle of its ink.
class _Words extends TestRecordingCanvas {
  final words = <(double, double)>[];

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    final ink = paragraph.getBoxesForRange(0, 1 << 20);
    if (ink.isEmpty) return;
    final left = ink.map((b) => b.left).reduce(math.min);
    final right = ink.map((b) => b.right).reduce(math.max);
    words.add((offset.dy, offset.dx + (left + right) / 2));
  }
}

// Checks every segmented control under [controls]: on one row when
// [oneRow]; else, wrapped, on rows whose counts are even (longer rows
// first), each row the control's whole width, the control its row's. Gives
// how many wrapped.
int _segmentRows(WidgetTester tester, Finder controls, {bool oneRow = false}) {
  var wrapped = 0;
  for (final runs in tester.renderObjectList<RenderBox>(
    find.descendant(
      of: controls,
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_SegmentRuns',
      ),
    ),
  )) {
    final rows = <double, List<Rect>>{};
    runs.visitChildren((child) {
      final box = child as RenderBox;
      final at = (box.parentData! as BoxParentData).offset;
      rows.putIfAbsent(at.dy.roundToDouble(), () => []).add(at & box.size);
    });
    final counts = [for (final r in rows.values) r.length];
    if (oneRow) {
      expect(counts, hasLength(1), reason: 'on one row: $counts');
    }
    if (counts.length < 2) continue;
    wrapped++;
    expect(
      counts.reduce(math.max) - counts.reduce(math.min),
      lessThanOrEqualTo(1),
      reason: 'rows balanced: $counts',
    );
    for (var i = 1; i < counts.length; i++) {
      expect(
        counts[i],
        lessThanOrEqualTo(counts[i - 1]),
        reason: 'longer rows first: $counts',
      );
    }
    expect(
      runs.size.width,
      closeTo(runs.constraints.maxWidth, 1),
      reason: 'wrapped, the control takes its row',
    );
    for (final row in rows.values) {
      expect(
        row.map((r) => r.left).reduce(math.min),
        closeTo(0, 1),
        reason: 'each row from the control\'s start',
      );
      expect(
        row.map((r) => r.right).reduce(math.max),
        closeTo(runs.size.width, 1),
        reason: 'each row to the control\'s end',
      );
    }
  }
  return wrapped;
}
