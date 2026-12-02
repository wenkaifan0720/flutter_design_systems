// ui_core 2.0 draws a label RawCapCenter was given a factor for as 1.0.1
// did: these moves were read from 1.0.1's RawCapCenter (a label in the
// platform's face, or in a family no scope or table lists), each a size, a
// factor, a family, a text scale and whether the box hugs the line or stands
// 48 high, at a fractional offset.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _moves101 = <String, double>{
  '12.0|0.5|-|1.0|false': 0.0,
  '12.0|0.5|-|1.0|true': 18.0,
  '12.0|0.5|-|1.3|false': -0.09999999999999964,
  '12.0|0.5|-|1.3|true': 15.900000000000002,
  '12.0|0.5|NoSuchFace|1.0|false': 0.0,
  '12.0|0.5|NoSuchFace|1.0|true': 18.0,
  '12.0|0.5|NoSuchFace|1.3|false': -0.09999999999999964,
  '12.0|0.5|NoSuchFace|1.3|true': 15.900000000000002,
  '12.0|0.711|-|1.0|false': 1.266,
  '12.0|0.711|-|1.0|true': 19.266,
  '12.0|0.711|-|1.3|false': 1.5457999999999998,
  '12.0|0.711|-|1.3|true': 17.5458,
  '12.0|0.711|NoSuchFace|1.0|false': 1.266,
  '12.0|0.711|NoSuchFace|1.0|true': 19.266,
  '12.0|0.711|NoSuchFace|1.3|false': 1.5457999999999998,
  '12.0|0.711|NoSuchFace|1.3|true': 17.5458,
  '12.0|0.8|-|1.0|false': 1.8000000000000007,
  '12.0|0.8|-|1.0|true': 19.8,
  '12.0|0.8|-|1.3|false': 2.240000000000002,
  '12.0|0.8|-|1.3|true': 18.240000000000002,
  '12.0|0.8|NoSuchFace|1.0|false': 1.8000000000000007,
  '12.0|0.8|NoSuchFace|1.0|true': 19.8,
  '12.0|0.8|NoSuchFace|1.3|false': 2.240000000000002,
  '12.0|0.8|NoSuchFace|1.3|true': 18.240000000000002,
  '14.0|0.5|-|1.0|false': -0.5,
  '14.0|0.5|-|1.0|true': 16.5,
  '14.0|0.5|-|1.3|false': -0.4499999999999993,
  '14.0|0.5|-|1.3|true': 14.55,
  '14.0|0.5|NoSuchFace|1.0|false': -0.5,
  '14.0|0.5|NoSuchFace|1.0|true': 16.5,
  '14.0|0.5|NoSuchFace|1.3|false': -0.4499999999999993,
  '14.0|0.5|NoSuchFace|1.3|true': 14.55,
  '14.0|0.711|-|1.0|false': 0.9770000000000003,
  '14.0|0.711|-|1.0|true': 17.977,
  '14.0|0.711|-|1.3|false': 1.4700999999999986,
  '14.0|0.711|-|1.3|true': 16.4701,
  '14.0|0.711|NoSuchFace|1.0|false': 0.9770000000000003,
  '14.0|0.711|NoSuchFace|1.0|true': 17.977,
  '14.0|0.711|NoSuchFace|1.3|false': 1.4700999999999986,
  '14.0|0.711|NoSuchFace|1.3|true': 16.4701,
  '14.0|0.8|-|1.0|false': 1.6000000000000014,
  '14.0|0.8|-|1.0|true': 18.6,
  '14.0|0.8|-|1.3|false': 2.280000000000001,
  '14.0|0.8|-|1.3|true': 17.28,
  '14.0|0.8|NoSuchFace|1.0|false': 1.6000000000000014,
  '14.0|0.8|NoSuchFace|1.0|true': 18.6,
  '14.0|0.8|NoSuchFace|1.3|false': 2.280000000000001,
  '14.0|0.8|NoSuchFace|1.3|true': 17.28,
  '17.0|0.5|-|1.0|false': -0.25,
  '17.0|0.5|-|1.0|true': 15.25,
  '17.0|0.5|-|1.3|false': -0.47499999999999964,
  '17.0|0.5|-|1.3|true': 12.525000000000002,
  '17.0|0.5|NoSuchFace|1.0|false': -0.25,
  '17.0|0.5|NoSuchFace|1.0|true': 15.25,
  '17.0|0.5|NoSuchFace|1.3|false': -0.47499999999999964,
  '17.0|0.5|NoSuchFace|1.3|true': 12.525000000000002,
  '17.0|0.711|-|1.0|false': 1.5434999999999999,
  '17.0|0.711|-|1.0|true': 17.0435,
  '17.0|0.711|-|1.3|false': 1.8565500000000004,
  '17.0|0.711|-|1.3|true': 14.856550000000002,
  '17.0|0.711|NoSuchFace|1.0|false': 1.5434999999999999,
  '17.0|0.711|NoSuchFace|1.0|true': 17.0435,
  '17.0|0.711|NoSuchFace|1.3|false': 1.8565500000000004,
  '17.0|0.711|NoSuchFace|1.3|true': 14.856550000000002,
  '17.0|0.8|-|1.0|false': 2.3000000000000007,
  '17.0|0.8|-|1.0|true': 17.8,
  '17.0|0.8|-|1.3|false': 2.8400000000000016,
  '17.0|0.8|-|1.3|true': 15.84,
  '17.0|0.8|NoSuchFace|1.0|false': 2.3000000000000007,
  '17.0|0.8|NoSuchFace|1.0|true': 17.8,
  '17.0|0.8|NoSuchFace|1.3|false': 2.8400000000000016,
  '17.0|0.8|NoSuchFace|1.3|true': 15.84,
  '20.5|0.5|-|1.0|false': 0.625,
  '20.5|0.5|-|1.0|true': 14.125,
  '20.5|0.5|-|1.3|false': 0.16250000000000142,
  '20.5|0.5|-|1.3|true': 10.662500000000001,
  '20.5|0.5|NoSuchFace|1.0|false': 0.625,
  '20.5|0.5|NoSuchFace|1.0|true': 14.125,
  '20.5|0.5|NoSuchFace|1.3|false': 0.16250000000000142,
  '20.5|0.5|NoSuchFace|1.3|true': 10.662500000000001,
  '20.5|0.711|-|1.0|false': 2.787749999999999,
  '20.5|0.711|-|1.0|true': 16.28775,
  '20.5|0.711|-|1.3|false': 2.974075000000001,
  '20.5|0.711|-|1.3|true': 13.474075000000003,
  '20.5|0.711|NoSuchFace|1.0|false': 2.787749999999999,
  '20.5|0.711|NoSuchFace|1.0|true': 16.28775,
  '20.5|0.711|NoSuchFace|1.3|false': 2.974075000000001,
  '20.5|0.711|NoSuchFace|1.3|true': 13.474075000000003,
  '20.5|0.8|-|1.0|false': 3.700000000000001,
  '20.5|0.8|-|1.0|true': 17.200000000000003,
  '20.5|0.8|-|1.3|false': 4.160000000000002,
  '20.5|0.8|-|1.3|true': 14.66,
  '20.5|0.8|NoSuchFace|1.0|false': 3.700000000000001,
  '20.5|0.8|NoSuchFace|1.0|true': 17.200000000000003,
  '20.5|0.8|NoSuchFace|1.3|false': 4.160000000000002,
  '20.5|0.8|NoSuchFace|1.3|true': 14.66,
};

void main() {
  testWidgets('a label with a factor moves as in 1.0.1', (tester) async {
    for (final MapEntry(key: key, value: move) in _moves101.entries) {
      final [size, factor, family, scale, tall] = key.split('|');
      final label = Text(
        'Hg',
        textScaler: TextScaler.linear(double.parse(scale)),
        style: TextStyle(
          fontSize: double.parse(size),
          fontFamily: family == '-' ? null : family,
        ),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 10.3, left: 3.7),
              child: RawCapCenter(
                capHeightFactor: double.parse(factor),
                child: tall == 'true'
                    ? SizedBox(height: 48, child: label)
                    : label,
              ),
            ),
          ),
        ),
      );
      final moved =
          tester.getTopLeft(find.text('Hg')).dy -
          tester.getTopLeft(find.byType(RawCapCenter)).dy;
      expect(moved, move, reason: key);
    }
  });
}
