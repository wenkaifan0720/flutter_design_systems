// A row lights up whole: what it shows under a finger runs under the control at its end, to the row's own end.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

const _row = ValueKey('row'), _control = ValueKey('control');

/// The colours of a list row beside the control at its end, under it and past it, as pixels of the picture [stage].
/// The control paints nothing, so what stands there is the row's own.
Future<(int, int, int)> _ground(WidgetTester tester, GlobalKey stage) async {
  final control = tester.getRect(find.byKey(_control));
  final origin = tester.getTopLeft(find.byKey(stage));
  final row = tester.getRect(find.byKey(_row));
  final boundary =
      stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (pixels, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (data!, width);
  }))!;
  int at(double x) => pixels.getUint32(
    ((control.center.dy - origin.dy).floor() * width +
            (x - origin.dx).floor()) *
        4,
  );
  final ltr = control.center.dx > row.center.dx;
  return (
    at(ltr ? control.left - 3 : control.right + 3),
    at(control.center.dx),
    at(ltr ? row.right - 3 : row.left + 3),
  );
}

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('a held row lights up under the control at its end, '
          '${brightness.name}, ${direction.name}', (tester) async {
        final stage = GlobalKey();
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            localizationsDelegates: const [RawWidgetsLocalizations.delegate],
            builder: (context, _) => LedgerHost(
              currency: 'USD',
              brightness: brightness,
              theme: brightness == Brightness.light
                  ? LedgerThemeData.light()
                  : LedgerThemeData.dark(),
              child: Directionality(
                textDirection: direction,
                child: Center(
                  child: RepaintBoundary(
                    key: stage,
                    child: SizedBox(
                      width: 380,
                      child: LedgerRow(
                        key: _row,
                        title: const Text('Rent'),
                        onTap: () {},
                        trailing: RawButton(
                          key: _control,
                          semanticLabel: 'Menu',
                          onPressed: () {},
                          builder: (context, _, _) =>
                              const SizedBox(width: 40, height: 32),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rest = await _ground(tester, stage);
        expect((rest.$2, rest.$3), (rest.$1, rest.$1), reason: 'at rest');

        final finger = await tester.startGesture(
          tester.getCenter(find.text('Rent')),
        );
        await tester.pump(kPressTimeout);
        await tester.pump(const Duration(seconds: 1));
        final held = await _ground(tester, stage);
        expect(held.$1, isNot(rest.$1), reason: 'the row shows the press');
        expect((held.$2, held.$3), (held.$1, held.$1), reason: 'held');
        await finger.up();
        await tester.pumpAndSettle();
      });
    }
  }
}
