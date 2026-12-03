// A list put in order by hand paints no row over another: at rest, while a
// row is held over a new place, and after it is dropped; on a phone and a
// desktop, at the words' own size and at twice it.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

const _books = ['Woolf', 'Rilke', 'Morrison', 'Eliot'];

// Every row's box on screen, by its key.
List<Rect> _rows(WidgetTester tester) => [
  for (final b in _books) tester.getRect(find.byKey(ValueKey<Object>(b))),
];

void _noOverlap(List<Rect> rows, String when) {
  for (var i = 0; i < rows.length; i++) {
    for (var j = i + 1; j < rows.length; j++) {
      final both = rows[i].intersect(rows[j]);
      expect(
        both.width > 0.5 && both.height > 0.5,
        isFalse,
        reason: '$when: ${rows[i]} and ${rows[j]} overlap by $both',
      );
    }
  }
}

void main() {
  for (final width in [390.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('no row paints over another at $width wide, text x$scale', (
        tester,
      ) async {
        var items = [..._books];
        await pumpCarbon(
          tester,
          width: width,
          height: 1400,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: StatefulBuilder(
                builder: (context, set) => CarbonReorderableList<String>(
                  items: items,
                  shrinkWrap: true,
                  onReorder: (from, to) => set(() {
                    final next = [...items];
                    next.insert(to, next.removeAt(from));
                    items = next;
                  }),
                  labelOf: (s) => s,
                  itemBuilder: (context, s) => Text(s),
                ),
              ),
            ),
          ),
        );
        final rest = _rows(tester);
        expect(rest, hasLength(_books.length));
        _noOverlap(rest, 'at rest');

        // Lift the first row by its grip and carry it down the list: at each
        // step the rows left in the list stand apart while the gap opens, and
        // the lifted row is one row tall, so it fits the gap it opens.
        final first = rest.first;
        final rowHeight = first.height;
        final grip = Offset(first.left + 24, first.center.dy);
        final mouse = await tester.startGesture(
          grip,
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 9; i++) {
          await mouse.moveBy(Offset(0, rowHeight / 4 + 1));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          final lifted = tester.getRect(
            find.byKey(const ValueKey<Object>('Woolf')),
          );
          expect(lifted.height, moreOrLessEquals(rowHeight, epsilon: 0.5));
          final left = [
            for (final b in _books.skip(1))
              tester.getRect(find.byKey(ValueKey<Object>(b))),
          ];
          _noOverlap(left, 'while a row is carried, step $i');
        }

        await mouse.up();
        await tester.pumpAndSettle();
        expect(items.first, isNot('Woolf'));
        final dropped = _rows(tester);
        expect(dropped, hasLength(_books.length));
        _noOverlap(dropped, 'after the drop');
      });
    }
  }
}
