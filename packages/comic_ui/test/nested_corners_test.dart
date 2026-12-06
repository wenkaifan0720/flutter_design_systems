// What stands nested in a frame keeps its corners concentric with the frame's (the 12-01 nested-corners rule): a
// segment in its band, a tab in its trough and a command in its palette take the frame's radius less the inset between
// them, for an app's outline of any rectangle kind. Through 2.0.0 only a rounded outline nested so: a bevelled,
// continuous or superellipse one stood inside at the frame's own radius, its corners off the frame's line.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void _drop(Object? _) {}

// An outline's start corner radius; -1 for a kind with none.
double _radiusOf(ShapeBorder shape) => switch (shape) {
  BeveledRectangleBorder(:final borderRadius) ||
  ContinuousRectangleBorder(:final borderRadius) ||
  RoundedSuperellipseBorder(:final borderRadius) ||
  RoundedRectangleBorder(
    :final borderRadius,
  ) => borderRadius.resolve(TextDirection.ltr).topLeft.x,
  _ => -1,
};

// Every outline of [kind] drawn inside [part], as the start corner's radius.
List<double> _radii(WidgetTester tester, Finder part, Type kind) {
  final shapes = <ShapeBorder>[
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(of: part, matching: find.byType(DecoratedBox)),
    ))
      if (box.decoration case ShapeDecoration(:final shape)) shape,
    // A track's cells (a segment, a tab): Comic's own face, not exported, read through its widget.
    for (final face in tester.widgetList(
      find.descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'ComicTrackCell',
        ),
      ),
    ))
      (face as dynamic).shape as ShapeBorder,
    for (final eased in tester.widgetList<AnimatedComicShape>(
      find.descendant(of: part, matching: find.byType(AnimatedComicShape)),
    ))
      ?eased.shape,
  ];
  return [
    for (final shape in shapes)
      if (shape.runtimeType == kind) _radiusOf(shape),
  ];
}

typedef _Frame = (
  String name,
  ComicComponentThemes Function(ComicComponentThemes own, ComicStyle style)
  slot,
  Widget part,
  Type type,
);

final List<_Frame> _frames = [
  (
    'a segment in its band',
    (c, s) => c.copyWith(segmentedButtonStyle: s),
    const ComicSegmentedButton<String>(
      semanticLabel: 'View',
      segments: [
        ComicButtonSegment('all', 'All'),
        ComicButtonSegment('saved', 'Saved'),
      ],
      value: 'all',
      onChanged: _drop,
    ),
    ComicSegmentedButton<String>,
  ),
  (
    'a tab in its trough',
    (c, s) => c.copyWith(tabBarStyle: s),
    const SizedBox(
      width: 360,
      child: ComicTabBar(tabs: ['All', 'Saved'], onTap: _drop),
    ),
    ComicTabBar,
  ),
  (
    'a command in its palette',
    (c, s) => c.copyWith(menuStyle: s),
    SizedBox(
      width: 360,
      child: ComicCommand(
        commands: [
          RawCommand(label: 'New issue', onPressed: () {}),
          RawCommand(label: 'Open', onPressed: () {}),
        ],
      ),
    ),
    ComicCommand,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget part,
  ComicComponentThemes Function(ComicComponentThemes own)? slots,
) async {
  final own = ComicThemeData.offset();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ComicTheme(
        data: slots == null
            ? own
            : own.copyWith(components: slots(own.components)),
        child: Center(child: part),
      ),
    ),
  );
  for (var frame = 0; frame < 3; frame++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  const outlines = <OutlinedBorder>[
    BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    ContinuousRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(28)),
    ),
    RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
  ];
  for (final (name, slot, part, type) in _frames) {
    for (final outline in outlines) {
      testWidgets('$name keeps its corners concentric in a '
          '${outline.runtimeType}', (tester) async {
        await _pump(
          tester,
          part,
          (c) => slot(c, ComicStyle(shape: WidgetStatePropertyAll(outline))),
        );
        final frame = _radiusOf(outline);
        final radii = _radii(tester, find.byType(type), outline.runtimeType);
        // The frame wears the app's outline as given; what stands inside it, the same kind at a smaller radius.
        expect(radii, contains(frame));
        final nested = radii.where((r) => r != frame).toList();
        expect(nested, isNotEmpty, reason: 'nothing nested inside: $radii');
        for (final r in nested) {
          expect(r, inInclusiveRange(0, frame - 1), reason: '$radii');
        }
      });
    }
  }

  testWidgets("Comic's own band keeps its corners as before", (tester) async {
    await _pump(tester, _frames.first.$3, null);
    final radii = _radii(
      tester,
      find.byType(ComicSegmentedButton<String>),
      RoundedRectangleBorder,
    );
    expect(radii, isNotEmpty);
  });
}
