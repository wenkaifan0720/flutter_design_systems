// Near the ends of its scale the needle of a gauge or a dial points past the
// reading under it. It stops for the words instead of running through them.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

const _format = RawChartValueFormat.custom(_written);
String _written(double value, String text, RawWidgetsLocalizations words) =>
    '100.0 °C';

final _parts = <String, Widget Function(double value)>{
  'gauge': (value) => SketchGauge(
    value: value,
    min: 10,
    max: 30,
    label: 'Thermostat',
    valueFormat: _format,
  ),
  'dial': (value) => SketchDialPicker(
    value: value,
    min: 10,
    max: 30,
    label: 'Thermostat',
    valueFormat: _format,
    onChanged: (_) {},
  ),
};

void main() {
  for (final MapEntry(key: name, value: part) in _parts.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name at $scale', (tester) async {
        final key = GlobalKey();

        /// The pixels where the reading and the label stand.
        Future<List<Uint8List>> words(double value) async {
          await tester.pumpWidget(
            SketchApp(
              home: MediaQuery.withClampedTextScaling(
                minScaleFactor: scale,
                maxScaleFactor: scale,
                child: Center(
                  child: RepaintBoundary(key: key, child: part(value)),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(key),
          );
          final origin = boundary.localToGlobal(Offset.zero);
          final image = (await tester.runAsync(boundary.toImage))!;
          final bytes = (await tester.runAsync(image.toByteData))!;
          final wide = image.width;
          image.dispose();
          return [
            for (final text in ['100.0 °C', 'Thermostat'])
              () {
                final box = tester
                    .getRect(find.text(text).first)
                    .shift(-origin)
                    .deflate(1);
                return Uint8List.fromList([
                  for (var y = box.top.ceil(); y < box.bottom.floor(); y++)
                    for (
                      var x = box.left.ceil() * 4;
                      x < box.right.floor() * 4;
                      x++
                    )
                      bytes.getUint8(y * wide * 4 + x),
                ]);
              }(),
          ];
        }

        final up = await words(20);
        expect(await words(10), up, reason: 'the needle at the lowest value');
        expect(await words(30), up, reason: 'the needle at the highest value');
      });
    }
  }
}
