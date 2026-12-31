// The glow of a gauge's arc looks as the engine's blur does, however long it is.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/arc_glow.dart';

Future<List<int>> _drawn(void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(const Color(0xFF101418), .src);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(260, 260);
  final bytes = await image.toByteData();
  picture.dispose();
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  const color = Color(0x80FFC060);
  for (final radius in [30.0, 88.0]) {
    for (final cap in [StrokeCap.round, StrokeCap.butt]) {
      testWidgets('radius $radius, ${cap.name} ends', (tester) async {
        final ring = Rect.fromCircle(
          center: const Offset(130, 130),
          radius: radius,
        );
        for (final sweep in [.02, .1, .3, 1.0, 2.7, 4.6, -1.2, 2 * math.pi]) {
          await tester.runAsync(() async {
            final right = await _drawn(
              (canvas) => canvas.drawArc(
                ring,
                2.4,
                sweep,
                false,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 14
                  ..strokeCap = cap
                  ..color = color
                  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
              ),
            );
            final own = await _drawn(
              (canvas) => arcGlow(
                canvas,
                ring,
                14,
                color,
                start: 2.4,
                sweep: sweep,
                sigma: 4,
                isRound: cap == StrokeCap.round,
              ),
            );
            var most = 0;
            for (var i = 0; i < own.length; i++) {
              most = math.max(most, (own[i] - right[i]).abs());
            }
            // Of 255, for a colour of half its strength.
            expect(most, lessThan(9), reason: 'round by $sweep');
          });
        }
      });
    }
  }
}
