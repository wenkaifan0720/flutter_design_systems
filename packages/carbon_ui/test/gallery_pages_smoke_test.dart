// Every gallery page pumps clean, with no overflow and no exception, at a
// phone's and a desktop's width, by day and by night, at 100 % and 200 %
// text: the pages are the look's public showcase.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/gallery_pages.dart';

void main() {
  for (final page in galleryPages) {
    for (final b in Brightness.values) {
      for (final size in const [Size(390, 844), Size(1440, 900)]) {
        for (final scale in const [1.0, 2.0]) {
          testWidgets(
            '${page.id} at ${size.width.toInt()} by ${b.name}, text x$scale',
            (tester) async {
              tester.view.physicalSize = size;
              tester.view.devicePixelRatio = 1;
              tester.platformDispatcher.textScaleFactorTestValue = scale;
              addTearDown(tester.view.reset);
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              await tester.pumpWidget(page.build(b));
              // A spinner moves for ever: a fixed moment, never a settle.
              await tester.pump(const Duration(milliseconds: 600));
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
