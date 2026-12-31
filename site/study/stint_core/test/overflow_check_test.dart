import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/overflow.dart';

// The tour passes over what nobody sees, and over nothing else.
void main() {
  /// Whether an overflow of each of [by], a row's and a column's, is seen.
  Future<List<bool>> seen(
    WidgetTester tester,
    List<(double, double)> by,
  ) async {
    final report = FlutterError.onError;
    final all = <bool>[];
    try {
      FlutterError.onError = (error) => all.add(isSeen(error));
      for (final (i, (wide, high)) in by.indexed) {
        await tester.pumpWidget(
          Center(
            key: ValueKey(i),
            child: SizedBox(
              width: 100,
              height: 100,
              child: Flex(
                direction: wide > 0 ? Axis.horizontal : Axis.vertical,
                textDirection: TextDirection.ltr,
                children: [SizedBox(width: 100 + wide, height: 100 + high)],
              ),
            ),
          ),
        );
      }
    } finally {
      FlutterError.onError = report;
    }
    return all;
  }

  testWidgets('a whole pixel is seen, a rounding is not', (tester) async {
    expect(await seen(tester, [(1, 0), (0, 1), (.2, 0)]), [true, true, true]);
    expect(await seen(tester, [(.00047, 0), (0, .00047), (.0000002, 0)]), [
      false,
      false,
      false,
    ]);
  });

  test('any other error is seen', () {
    expect(isSeen(FlutterErrorDetails(exception: StateError('gone'))), isTrue);
  });
}
