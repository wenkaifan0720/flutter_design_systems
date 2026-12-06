import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:frosted_ui/frosted_ui.dart';

// The theme's corner style (shapeScheme.corners.style) cuts every glass face
// it draws: a card's corners bevelled under a bevel. A part round to half
// its height (the ink pill) keeps its round form.
FrostedThemeData _bevelled() => FrostedThemeData.opal().copyWith(
  shapeScheme: FrostedThemeData.defaultShapeScheme.copyWith(
    corners: FrostedThemeData.defaultShapeScheme.corners.copyWith(
      style: RawCornerStyle.bevel,
    ),
  ),
);

Future<void> _pump(WidgetTester t, FrostedThemeData theme, Widget body) async {
  t.view.physicalSize = const Size(390, 400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: FrostedScaffold(body: Center(child: body)),
    ),
  );
  await t.pumpAndSettle();
}

/// The outlines the faces under [part] are clipped to, at their size.
Iterable<(Path, Rect)> _cuts(WidgetTester t, Finder part) sync* {
  for (final e
      in find
          .descendant(of: part, matching: find.byType(ClipPath))
          .evaluate()) {
    final clip = e.widget as ClipPath;
    final clipper = clip.clipper;
    if (clipper is! ShapeBorderClipper) continue;
    final box = e.renderObject! as RenderBox;
    final rect = Offset.zero & box.size;
    yield (clipper.shape.getOuterPath(rect), rect);
  }
}

void main() {
  testWidgets("a card's glass takes the theme's bevel", (t) async {
    const card = Key('card');
    await _pump(
      t,
      _bevelled(),
      const FrostedCard(key: card, child: SizedBox(width: 240, height: 120)),
    );
    final cuts = _cuts(t, find.byKey(card)).toList();
    expect(cuts, isNotEmpty);
    final r = FrostedThemeData.defaultShapeScheme.corners.large;
    // Inside a round corner of r, outside its bevel.
    final (path, rect) = cuts.first;
    expect(rect.width, greaterThan(200));
    expect(path.contains(Offset(.3 * r, .3 * r)), isFalse);
    expect(path.contains(rect.center), isTrue);
  });

  testWidgets('the ink pill stays round under a bevel', (t) async {
    const pill = Key('pill');
    await _pump(
      t,
      _bevelled(),
      FrostedButton(key: pill, onPressed: () {}, child: const Text('Go')),
    );
    final h = t.getSize(find.byKey(pill)).height;
    for (final (path, rect) in _cuts(t, find.byKey(pill))) {
      if (rect.height < h * .8) continue;
      final r = rect.height / 2;
      // Inside the round end, outside a bevelled one.
      expect(path.contains(Offset(.4 * r, .4 * r)), isTrue);
    }
  });
}
