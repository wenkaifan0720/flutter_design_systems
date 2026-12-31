// The week's report from the narrowest phone to a wide window, in every language:
// no figure breaks over two lines or is cut off, and none lies out of sight. In
// larger text hours and minutes may stand on two lines, each number with its unit.
// In five looks the table scrolled sideways under 680 wide, with the total out of
// sight and nothing that said so; in twelve its figures stood on two lines.
import 'dart:ui' show BoxHeightStyle;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/src/studio/report.dart';

import 'looks.dart';

/// [text] without its digits, its sign and the marks of its direction.
String _units(String text) => text.replaceAll(
  RegExp(r'[\d\u{660}-\u{669}+−\u{2066}\u{2069}]', unicode: true),
  '',
);

/// The hours and minutes on the report, "15h 45m", that have less room than they
/// need: they break or are cut off.
Iterable<String> _squeezed(
  WidgetTester tester,
  Finder report,
  StintLanguage language,
) sync* {
  final words = StintWords(language);
  final units = {
    for (final m in [75, 60, 15]) _units(words.duration(m)),
  };
  for (final box in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: report, matching: find.byType(RichText)),
  )) {
    final text = box.text.toPlainText();
    if (!units.contains(_units(text))) continue;
    if (box.getMaxIntrinsicWidth(double.infinity) > box.size.width + .5) {
      yield text;
    }
  }
}

/// "8h", "15 min": a number and its unit.
const _part = r'[\d\u{660}-\u{669}]+\u{a0}?[\p{L}\u{2060}]+';
final _number = RegExp(_part, unicode: true);
final _hoursAndMinutes = RegExp('$_part[ \u{a0}]$_part', unicode: true);

final _sentence = RegExp('$_part.+$_part.+$_part', unicode: true);

/// Whether one line of [box] has room for [piece]. Where the test's own face stands
/// in for one that isn't there, each letter a square, nothing can be said.
bool _hasRoom(RenderParagraph box, String piece) {
  final needs = TextPainter.computeWidth(
    text: TextSpan(text: piece, style: box.text.style),
    textDirection: box.textDirection,
    textScaler: box.textScaler,
  );
  final square = box.textScaler.scale(box.text.style?.fontSize ?? 14);
  return needs <= box.constraints.maxWidth &&
      needs < square * piece.length * .9;
}

/// What of the report's text matches [pieces] and stands on more than one line;
/// [withRoom] only what one line has room for.
Iterable<String> _overLines(
  WidgetTester tester,
  Finder report,
  RegExp pieces, {
  bool withRoom = false,
}) sync* {
  for (final box in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: report, matching: find.byType(RichText)),
  )) {
    final text = box.text.toPlainText();
    // "1h 45m instead of 1h 30m" is a sentence, and breaks as one.
    if (_sentence.hasMatch(text)) continue;
    for (final piece in pieces.allMatches(text)) {
      if (withRoom && !_hasRoom(box, piece[0]!)) continue;
      final lines = box.getBoxesForSelection(
        TextSelection(baseOffset: piece.start, extentOffset: piece.end),
        boxHeightStyle: BoxHeightStyle.max,
      );
      if (lines.any((line) => (line.top - lines.first.top).abs() > 4)) {
        yield '"${piece[0]}" in "$text"';
      }
    }
  }
}

void main() {
  setUpAll(loadRoboto);
  for (final look in looks) {
    testWidgets('$look: the report has its whole width in sight', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      final hidden = <String>[];
      for (final language in StintLanguage.values) {
        tester.view.physicalSize = const Size(360, 2400);
        final launch = StintLaunch(
          language: language,
          place: Place.time,
          timeView: TimeView.report,
        );
        final settings = StintSettings(launch);
        final app = await tester.runAsync(
          () => studies.openStudy(look, launch.sharing(settings)),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        // One of the languages at each width, and another at the next.
        final from = 360 + language.index * 20;
        for (
          var width = from;
          width <= 1600;
          width += width < 1040 ? 80 : 160
        ) {
          tester.view.physicalSize = Size(width.toDouble(), 2400);
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 600));
          final report = find.byType(WeekReport);
          expect(report, findsOneWidget, reason: 'at $width');
          final squeezed = _squeezed(tester, report, language);
          if (squeezed.isNotEmpty) {
            hidden.add(
              '${language.name}, $width: squeezed: ${squeezed.join(', ')}',
            );
          }
          final apart = _overLines(
            tester,
            report,
            _hoursAndMinutes,
            withRoom: true,
          );
          if (apart.isNotEmpty) {
            hidden.add('${language.name}, $width: apart: ${apart.join(', ')}');
          }
          for (final scroll in tester.stateList<ScrollableState>(
            find.descendant(of: report, matching: find.byType(Scrollable)),
          )) {
            final at = scroll.position;
            if (at.axis == Axis.horizontal && at.maxScrollExtent > .5) {
              hidden.add(
                '${language.name}, $width: '
                '${at.maxScrollExtent.toStringAsFixed(1)} out of sight',
              );
            }
          }
        }
        for (final (i, scale) in [1.25, 1.5, 2.0].indexed) {
          settings.update(() => settings.scale = scale);
          for (final (j, width) in [
            360.0,
            375.0,
            402.0,
            440.0,
            600.0,
            834.0,
          ].indexed) {
            if ((language.index + i + j).isOdd) continue;
            tester.view.physicalSize = Size(width, 2400);
            await tester.pump(const Duration(milliseconds: 600));
            await tester.pump(const Duration(milliseconds: 600));
            // This is about the report's words, not about what stands round it.
            tester.takeException();
            final broken = _overLines(tester, find.byType(WeekReport), _number);
            if (broken.isNotEmpty) {
              hidden.add(
                '${language.name}, $width, text at $scale: broken: '
                '${broken.join(', ')}',
              );
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(hidden, isEmpty, reason: hidden.join('\n'));
    });
  }
}
