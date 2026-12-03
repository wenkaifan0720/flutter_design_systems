// The reorderable list's rows as the docs site shows them (a title and a
// subtitle each), under a pointer (one-line rows): every row takes its words' height, at a phone's width and a
// desktop's, at 100% and 200% text; none runs into the next.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

import 'drag_cursor/reorderable_list.dart' as reorderable_list;

void main() {
  for (final width in [390.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'a reorderable row grows with its words, none running into '
        'the next (${width.toInt()} wide, ${(scale * 100).toInt()}% text)',
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            const FrostedApp(
              home: Center(child: reorderable_list.OrderStops()),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final titles = [
            for (final stop in ['Park', 'Market', 'Pier'])
              tester.getRect(find.text(stop)),
          ]..sort((a, b) => a.top.compareTo(b.top));
          final subtitles = [
            for (var i = 0; i < 3; i++)
              tester.getRect(find.text('Make first').at(i)),
          ]..sort((a, b) => a.top.compareTo(b.top));
          for (var i = 0; i < 2; i++) {
            final bottom = titles[i].expandToInclude(subtitles[i]).bottom;
            expect(
              bottom,
              lessThanOrEqualTo(titles[i + 1].top + 0.5),
              reason: 'row $i runs into row ${i + 1}',
            );
          }
        },
      );
    }
  }
}
