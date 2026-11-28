// The gallery's own-corners tile shows a style's `corners` as a vertically symmetric shape: both top corners take one
// step and both bottom corners another, never a diagonal or one-corner cut.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/live_pages.dart';
import 'gallery_support.dart';

void main() {
  testWidgets('the own-corners tile is vertically symmetric', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ComicHost(
          brightness: Brightness.light,
          child: livePageBody(livePages.firstWhere((p) => p.id == 'overview')),
        ),
      ),
    );
    await settle(tester);
    final card = tester.widget<ComicCard>(
      find.byWidgetPredicate((w) => w is ComicCard && w.style?.corners != null),
    );
    final send = tester.widget<ComicButton>(
      find.byWidgetPredicate(
        (w) => w is ComicButton && w.style?.corners != null,
      ),
    );
    for (final style in [card.style!, send.style!]) {
      final corners = style.corners!.resolve(const {})!;
      expect(corners.topStart, isNotNull);
      expect(corners.bottomStart, isNotNull);
      expect(corners.topEnd, corners.topStart, reason: 'top corners alike');
      expect(
        corners.bottomEnd,
        corners.bottomStart,
        reason: 'bottom corners alike',
      );
      expect(
        corners.topStart,
        isNot(corners.bottomStart),
        reason: 'the top and the foot take different steps',
      );
    }
  });
}
