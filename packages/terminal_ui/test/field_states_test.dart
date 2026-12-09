// A select's and a date field's states (state audit round 2): under the
// keyboard's cursor in error the value line alone goes under the block, none
// of it on the label in the top line or the error in the bottom one (F10);
// held under a finger the field shows at once the frame it opens with (F22).
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];

// Where [words] are drawn: their glyphs' boxes, not the line they are laid
// on.
Rect _glyphs(WidgetTester tester, String words) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(words));
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: words.length),
  );
  var rect = boxes.first.toRect();
  for (final box in boxes) {
    rect = rect.expandToInclude(box.toRect());
  }
  // Less the pixels it shares with the frame's line, which resumes where
  // the words end.
  final drawn = inPartFrame(
    tester,
    MatrixUtils.transformRect(paragraph.getTransformTo(null), rect),
  );
  return Rect.fromLTRB(
    drawn.left + 4,
    drawn.top + 1,
    drawn.right - 4,
    drawn.bottom - 1,
  );
}

Widget _select({String? errorText}) => TermSelect<int>(
  labelText: 'Paper size',
  items: const [
    TermSelectItem(value: 1, label: 'A4'),
    TermSelectItem(value: 2, label: 'Letter'),
  ],
  value: 1,
  onChanged: (_) {},
  errorText: errorText,
);

Widget _date({String? errorText}) => TermDatePicker(
  labelText: 'Due date',
  value: DateTime(2026, 11, 12),
  onChanged: (_) {},
  firstDate: DateTime(2020),
  lastDate: DateTime(2030),
  errorText: errorText,
);

// The percentage of the pixels in [box] of [frame] within 8 levels of
// [color].
double _shareIn((Uint8List, int) frame, Rect box, Color color) {
  final (pixels, width) = frame;
  final want = [
    (color.r * 255).round(),
    (color.g * 255).round(),
    (color.b * 255).round(),
  ];
  var near = 0;
  var all = 0;
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      final i = (y * width + x) * 4;
      all++;
      if ([0, 1, 2].every((k) => (pixels[i + k] - want[k]).abs() <= 8)) near++;
    }
  }
  return all == 0 ? 0 : 100 * near / all;
}

void main() {
  final fields = <String, (Widget Function({String? errorText}), String)>{
    'select': (_select, 'Paper size'),
    'date field': (_date, 'Due date'),
  };
  for (final MapEntry(key: name, value: (field, label)) in fields.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        final how = '(${brightness.name}, ${direction.name})';
        testWidgets('a $name in error keeps its label and its error drawn '
            'under the cursor $how', (tester) async {
          await showPart(
            tester,
            field(errorText: 'Enter a valid value.'),
            brightness: brightness,
            direction: direction,
          );
          final rest = await partPixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await settleParts(tester);
          final now = await partPixels(tester);
          final block = TermTheme.of(tester.element(find.text(label)))
              .cursorColor;
          for (final words in [label, 'Enter a valid value.']) {
            expect(
              _shareIn(now, _glyphs(tester, words), block),
              lessThan(1),
              reason: words,
            );
          }
          // The value line does go under the cursor.
          expect(
            ringChange(
              rest.$1,
              now.$1,
              rest.$2,
              _glyphs(tester, name == 'select' ? 'A4' : '2026-11-12'),
            ),
            readsAtAGlance,
          );
        });

        for (final error in [null, 'Enter a valid value.']) {
          testWidgets('a $name${error == null ? '' : ' in error'} shows a '
              'finger held on it $how', (tester) async {
            await showPart(
              tester,
              field(errorText: error),
              brightness: brightness,
              direction: direction,
            );
            final rest = await partPixels(tester);
            final finger = await tester.startGesture(
              tester.getCenter(
                find.text(name == 'select' ? 'A4' : '2026-11-12'),
              ),
              kind: PointerDeviceKind.touch,
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            expect(
              ringChange(
                rest.$1,
                (await partPixels(tester)).$1,
                rest.$2,
                Offset.zero & tester.getSize(find.byKey(partFrame)),
              ),
              readsAtAGlance,
            );
            await finger.cancel();
            await tester.pumpAndSettle();
          });
        }
      }
    }
  }
}
