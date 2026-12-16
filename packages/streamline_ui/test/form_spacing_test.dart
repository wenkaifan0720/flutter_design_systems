// The look's form spacing, read from painted ink in Jost.
import 'dart:ui' as ui show Image;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  setUpAll(streamlineLoadFonts);

  // By painted ink, as a reader sees it: from the field above to a label,
  // and from the label to its own window. Rows of ink from shots at twice
  // the size, a row counting where it differs by at least half the
  // strongest difference.
  for (final night in [false, true]) {
    testWidgets('a label is twice as far from the field above as from its '
        'own (${night ? 'night' : 'day'})', (tester) async {
      final key = GlobalKey();
      Future<ui.Image> shot({
        String label = 'Notes',
        bool above = true,
        bool own = true,
      }) async {
        await tester.pumpWidget(
          host(
            night: night,
            RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 340,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: streamlineFieldSpacing,
                    children: [
                      Opacity(
                        opacity: above ? 1 : 0,
                        child: const StreamlineTextField(label: 'Title'),
                      ),
                      Opacity(
                        opacity: own ? 1 : 0,
                        child: StreamlineTextField(label: label),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        return (await tester.runAsync(() => boundary.toImage(pixelRatio: 2)))!;
      }

      Future<List<int>> inkRows(ui.Image a, ui.Image b) async {
        final pa = (await tester.runAsync(a.toByteData))!;
        final pb = (await tester.runAsync(b.toByteData))!;
        final most = List<int>.filled(a.height, 0);
        for (var y = 0; y < a.height; y++) {
          for (var x = 0; x < a.width; x++) {
            for (var c = 0; c < 3; c++) {
              final i = (y * a.width + x) * 4 + c;
              final d = (pa.getUint8(i) - pb.getUint8(i)).abs();
              if (d > most[y]) most[y] = d;
            }
          }
        }
        final peak = most.reduce((a, b) => a > b ? a : b);
        return [
          for (var y = 0; y < a.height; y++)
            if (most[y] >= (peak + 1) ~/ 2) y,
        ];
      }

      final all = await shot();
      Future<List<int>> without(ui.Image other) async {
        final rows = await inkRows(all, other);
        other.dispose();
        return rows;
      }

      final label = await without(await shot(label: ' '));
      final above = await without(await shot(above: false));
      final own = await without(await shot(own: false));
      all.dispose();
      final top = label.first, bottom = label.last;
      final fromAbove = (top - above.lastWhere((y) => y < top) - 1) / 2;
      final toOwn = (own.firstWhere((y) => y > bottom) - bottom - 1) / 2;
      expect(fromAbove / toOwn, inInclusiveRange(1.8, 2.3));
    });
  }
}
