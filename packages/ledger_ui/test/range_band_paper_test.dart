import 'dart:typed_data';

import 'package:flutter/gestures.dart' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/painted.dart';

// The range picker's band was the raised paper, which is a sheet's and a
// dialog's own: opened from the date range field, the days between read as
// any other day. The band is the darker paper, the sunken one, and shows on
// the page and on the raised paper alike.

const _frame = ValueKey('frame');

Widget _app({required Brightness brightness, required bool raised}) =>
    RepaintBoundary(
      key: _frame,
      child: LedgerApp(
        currency: 'USD',
        brightness: brightness,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) {
            final t = LedgerTheme.of(context);
            return ColoredBox(
              color: raised ? t.surface : t.background,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: SizedBox(
                    width: 440,
                    child: LedgerDateRangePicker(
                      firstDate: DateTime(2026, 11),
                      lastDate: DateTime(2026, 12, 31),
                      currentDate: DateTime(2026, 11, 2),
                      value: LedgerDateRange(
                        DateTime(2026, 11, 3),
                        DateTime(2026, 11, 20),
                      ),
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

List<int> _at(Uint8List px, Offset p) {
  final i = 4 * (p.dy.round() * 800 + p.dx.round());
  return [px[i], px[i + 1], px[i + 2]];
}

int _apart(List<int> a, List<int> b) =>
    [for (var k = 0; k < 3; k++) (a[k] - b[k]).abs()]
        .reduce((x, y) => x > y ? x : y);

void main() {
  waitingTests();
  seamTests();
  for (final brightness in Brightness.values) {
    for (final raised in [false, true]) {
      final paper = raised ? 'the raised paper' : 'the page';
      testWidgets('the days between show on $paper (${brightness.name})', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(800, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(brightness: brightness, raised: raised));
        await tester.pumpAndSettle();
        final px = await paintedPixels(tester, find.byKey(_frame));
        // Between two days of the span, where no figure is written.
        final a = tester.getCenter(find.text('10'));
        final b = tester.getCenter(find.text('11'));
        final band = _at(px, Offset((a.dx + b.dx) / 2, a.dy));
        final ground = _at(px, const Offset(8, 8));
        expect(
          _apart(band, ground),
          greaterThanOrEqualTo(6),
          reason: 'band $band on $ground',
        );
      });
    }
  }
}

// With the start struck and the pointer still on it, a half band stood from
// the start's disc to the cell's edge: the preview of a span of one day. It
// draws nothing; on the next day the preview runs as before.
Widget _waiting({required Brightness brightness}) => RepaintBoundary(
  key: _frame,
  child: LedgerApp(
    currency: 'USD',
    brightness: brightness,
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) {
        final t = LedgerTheme.of(context);
        LedgerDateRange? value;
        return ColoredBox(
          color: t.surface,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: SizedBox(
                width: 440,
                child: StatefulBuilder(
                  builder: (context, setState) => LedgerDateRangePicker(
                    firstDate: DateTime(2026, 11),
                    lastDate: DateTime(2026, 12, 31),
                    currentDate: DateTime(2026, 11, 2),
                    value: value,
                    onChanged: (r) => setState(() => value = r),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  ),
);

void waitingTests() {
  for (final brightness in Brightness.values) {
    testWidgets('a pointer on the waiting start draws no band '
        '(${brightness.name})', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_waiting(brightness: brightness));
      await tester.pumpAndSettle();
      final a = tester.getCenter(find.text('10'));
      final b = tester.getCenter(find.text('11'));
      final c = tester.getCenter(find.text('12'));
      // Inside the start's cell, past its disc: where the half band stood.
      final edge = Offset(a.dx + (b.dx - a.dx) * .42, a.dy);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: a);
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      await mouse.down(a);
      await mouse.up();
      await tester.pumpAndSettle();
      var px = await paintedPixels(tester, find.byKey(_frame));
      final ground = _at(px, const Offset(8, 8));
      final onStart = _at(px, edge);
      expect(
        _apart(onStart, ground),
        lessThanOrEqualTo(2),
        reason: 'beside the start $onStart on $ground',
      );
      // On a later day the preview runs from the start to it.
      await mouse.moveTo(c);
      await tester.pumpAndSettle();
      px = await paintedPixels(tester, find.byKey(_frame));
      final onLater = _at(px, edge);
      expect(
        _apart(onLater, ground),
        greaterThanOrEqualTo(6),
        reason: 'the preview $onLater on $ground',
      );
    });
  }
}

// The band is one cell's paper after another. Drawn with soft edges, two
// cells meeting part way through a pixel each covered part of it, and a
// pale seam stood between every two days.
void seamTests() {
  for (final brightness in Brightness.values) {
    testWidgets('the band runs whole from day to day (${brightness.name})', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(brightness: brightness, raised: true));
      await tester.pumpAndSettle();
      final px = await paintedPixels(tester, find.byKey(_frame));
      final a = tester.getCenter(find.text('10'));
      final c = tester.getCenter(find.text('12'));
      // Over the figures, inside the band's height.
      final y = a.dy - 14;
      final band = _at(px, Offset(a.dx, y));
      var worst = 0;
      for (var x = a.dx.round(); x <= c.dx.round(); x++) {
        final d = _apart(_at(px, Offset(x.toDouble(), y)), band);
        if (d > worst) worst = d;
      }
      expect(worst, lessThanOrEqualTo(1), reason: 'band $band');
    });
  }
}
