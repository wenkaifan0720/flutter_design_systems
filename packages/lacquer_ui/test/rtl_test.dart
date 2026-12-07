// A section head's speed lines follow its words right to left
// as they do left to right, at a phone's width and a desktop's: brass
// stands in the room beyond the words' end, a clean step away from them,
// and none behind them.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';
import 'palettes.dart';

void main() {
  setUpAll(loadLacquerFonts);

  for (final width in const [390.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      for (final b in Brightness.values) {
        testWidgets(
          'a section head is ruled ${direction.name} at ${width.toInt()} by ${b.name}',
          (tester) async {
            window(tester, width, 200);
            final theme = lacquerPreset('noire', b);
            await tester.pumpWidget(
              host(
                theme,
                // Across the column, as a settings page lays it out.
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [LacquerSectionHeader(Text('Details'))],
                  ),
                ),
                direction: direction,
              ),
            );
            await settle(tester, 4);
            final shot = await shoot(tester);
            // Where the words' letters stand (their text box runs the width).
            final p = paragraphOf(tester, find.text('DETAILS'));
            final boxes = p.getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 7),
            );
            final origin = p.localToGlobal(Offset.zero);
            final words = Rect.fromLTRB(
              origin.dx + boxes.map((x) => x.left).reduce(math.min),
              origin.dy + boxes.first.top,
              origin.dx + boxes.map((x) => x.right).reduce(math.max),
              origin.dy + boxes.first.bottom,
            );
            final head = rectOf(tester, find.byType(LacquerSectionHeader));
            // The room after the words, in the reading direction.
            final room = direction == TextDirection.ltr
                ? Rect.fromLTRB(
                    words.right + 12,
                    words.top,
                    head.right,
                    words.bottom,
                  )
                : Rect.fromLTRB(
                    head.left,
                    words.top,
                    words.left - 12,
                    words.bottom,
                  );
            var brass = 0;
            for (var y = room.top.floor(); y < room.bottom.ceil(); y++) {
              for (var x = room.left.floor(); x < room.right.ceil(); x++) {
                if (deltaE(shot.at(x, y), theme.colors.background) > 20) {
                  brass++;
                }
              }
            }
            expect(
              brass,
              greaterThan(room.width * 1.5),
              reason: 'speed lines across the room after the words',
            );
            // A clean step where the words end: the lines start beyond it,
            // never under the words.
            final step = direction == TextDirection.ltr
                ? Rect.fromLTRB(
                    words.right + 3,
                    words.top,
                    words.right + 9,
                    words.bottom,
                  )
                : Rect.fromLTRB(
                    words.left - 9,
                    words.top,
                    words.left - 3,
                    words.bottom,
                  );
            var under = 0;
            for (var y = step.top.floor(); y < step.bottom.ceil(); y++) {
              for (var x = step.left.floor(); x < step.right.ceil(); x++) {
                if (deltaE(shot.at(x, y), theme.colors.background) > 20) {
                  under++;
                }
              }
            }
            expect(
              under,
              lessThanOrEqualTo(2),
              reason: 'a clean step between the words and their lines',
            );
          },
        );
      }
    }
  }
}
