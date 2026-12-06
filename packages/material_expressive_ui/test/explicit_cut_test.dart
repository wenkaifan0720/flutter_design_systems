// A theme's own corner steps keep the look's law, and an app's shapes draw
// as given. Under an inward corner style (notch, step, concave) a theme's
// steps stop their cuts at a third of the side, so a part keeps a body, and
// its full step stays round. A shape an app passes to a part draws its cuts
// as given, up to half the side, even where they meet and split the part:
// here a switch thumb cut at half its side (goldens/explicit_cut).
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart' show loadExpressiveFonts, settle;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

ExpressiveThemeData _notched(Brightness brightness) {
  final t = ExpressiveThemeData.baseline(brightness);
  final c = t.shapeScheme.corners;
  return t.copyWith(
    shapeScheme: t.shapeScheme.copyWith(
      corners: RawCornerScale(
        style: RawCornerStyle.notch,
        extraSmall: c.extraSmall,
        small: c.small,
        medium: c.medium,
        large: c.large,
        extraLarge: c.extraLarge,
      ),
    ),
  );
}

// Half the side at every corner, notched: the cuts meet.
const _halfCut = ExpressiveCornerBorder.all(
  ExpressiveCornerSize.fraction(.5),
  style: RawCornerStyle.notch,
);

void main() {
  setUpAll(loadExpressiveFonts);

  test("a theme's steps keep a body; an app's border cuts as given", () {
    final t = _notched(Brightness.light);
    const box = Rect.fromLTWH(0, 0, 24, 24);
    // The extra-large step (28) on a 24 dp square: a third of the side.
    expect(t.shapes.extraLarge.keepsBody, isTrue);
    expect(t.shapes.extraLarge.radiiOn(box).topLeft.x, closeTo(8, 1e-9));
    // The full step stays round under an inward style.
    expect(t.shapes.full.style, RawCornerStyle.round);
    // An app's border: half the side.
    expect(_halfCut.keepsBody, isFalse);
    expect(_halfCut.radiiOn(box).topLeft.x, 12);
    // A step an app sets on the scale is its own shape too.
    final own = t.shapes.copyWith(extraLarge: _halfCut);
    expect(own.extraLarge.radiiOn(box).topLeft.x, 12);
  });

  testWidgets(
    'an explicit half-side cut on a switch thumb draws as given',
    (tester) async {
      tester.view.physicalSize = const Size(160, 64) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final theme = _notched(Brightness.light);
      await tester.pumpWidget(
        ExpressiveApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: Center(
            child: ExpressiveSwitch(
              value: true,
              onChanged: (_) {},
              style: const ExpressiveComponentThemeData(
                shape: WidgetStatePropertyAll(_halfCut),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      // The thumb: the decorated box inside the track's.
      final boxes = find.descendant(
        of: find.byType(ExpressiveSwitch),
        matching: find.byType(DecoratedBox),
      );
      final thumb = tester
          .widgetList<DecoratedBox>(boxes)
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .map((decoration) => decoration.shape)
          .whereType<ExpressiveCornerBorder>()
          .where((shape) => shape.side == BorderSide.none)
          .toList();
      expect(thumb, isNotEmpty);
      final size = tester.getSize(boxes.last);
      final radii = thumb.last.radiiOn(Offset.zero & size);
      expect(radii.topLeft.x, size.shortestSide / 2);
      expect(radii.bottomRight.x, size.shortestSide / 2);
      await expectLater(
        find.byType(ExpressiveSwitch),
        matchesGoldenFile('goldens/explicit_cut/switch_thumb_half_notch.png'),
      );
    },
    tags: const ['goldens'],
    skip: !_recorded,
  );
}
