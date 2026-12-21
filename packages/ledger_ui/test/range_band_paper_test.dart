import 'dart:typed_data';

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
