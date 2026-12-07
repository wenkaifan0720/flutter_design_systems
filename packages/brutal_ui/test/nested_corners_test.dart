// Family rule 8 (12-01): a nested fill follows its group's outer corners.
// Under a group's outline (its style's or the theme's), the group's cells take
// none of their own: the group's cut gives them its corners, and a fill that
// stands inside the frame (a switch's thumb, a palette's row) takes the
// frame's corners less its inset, never below 0. Only a shape on the nested
// part's own style overrides it.
import 'dart:typed_data';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _k = Key('part');

const _border = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
);
const _round = BrutalStyle(shape: WidgetStatePropertyAll(_border));

// [outer]'s outline [inset] inside it, its corners concentric.
OutlinedBorder _nested(OutlinedBorder outer, EdgeInsetsGeometry inset) =>
    RawCornerBorder.maybeFrom(outer)!
        .inset(inset)
        .copyWith(side: BorderSide.none);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  BrutalThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BrutalApp(
      theme: theme ?? BrutalThemeData.light(),
      home: Center(
        child: RepaintBoundary(key: _k, child: part),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The faces under [of] as drawn, outermost first.
List<BrutalSurfaceDecoration> _faces(Finder of) => [
  for (final e
      in find
          .descendant(of: of, matching: find.byType(BrutalSurface))
          .evaluate())
    (e.widget as BrutalSurface).decoration,
];

// The cells of a group: faces that share their rules with the frame.
List<BrutalSurfaceDecoration> _cells(Finder of) =>
    _faces(of).where((f) => f.borderWidth == 0).toList();

Future<int> _alphaAt(WidgetTester tester, Offset at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_k));
  final (px, width) = (await tester.runAsync<(Uint8List, int)>(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (bytes.buffer.asUint8List(), width);
  }))!;
  return px[(at.dy.floor() * width + at.dx.floor()) * 4 + 3];
}

void main() {
  testWidgets("a segmented button's style outline cuts its cells", (
    tester,
  ) async {
    await _show(
      tester,
      BrutalSegmentedButton<int>(
        segments: const [
          BrutalSegment(value: 0, label: Text('List')),
          BrutalSegment(value: 1, label: Text('Grid')),
          BrutalSegment(value: 2, label: Text('Map')),
        ],
        value: 0,
        onChanged: (_) {},
        expand: false,
        style: _round,
      ),
    );
    final cells = _cells(find.byKey(_k));
    expect(cells, isNotEmpty);
    for (final cell in cells) {
      expect(cell.shape, isNull);
      expect(cell.corners, isNull);
    }
    // The chosen first cell's ink stops at the frame's round corner.
    expect(await _alphaAt(tester, const Offset(1.5, 1.5)), lessThan(128));
  });

  for (final (name, part) in <(String, Widget)>[
    ('a stepper', BrutalStepper(value: 2, onChanged: (_) {}, style: _round)),
    (
      'a toggle group',
      BrutalToggleGroup<String>(
        options: const ['Music', 'Talks', 'Film'],
        selected: const {'Music'},
        onSelectionChanged: (_) {},
        labelOf: (s) => s,
        style: _round,
      ),
    ),
    (
      'a button group',
      BrutalButtonGroup(
        items: [
          BrutalButtonGroupItem(onPressed: () {}, label: const Text('Bold')),
          BrutalButtonGroupItem(onPressed: () {}, label: const Text('Italic')),
        ],
        style: _round,
      ),
    ),
  ]) {
    testWidgets("$name's cells take the group's corners, not its shape", (
      tester,
    ) async {
      await _show(tester, part);
      final cells = _cells(find.byKey(_k));
      expect(cells, isNotEmpty);
      for (final cell in cells) {
        expect(cell.shape, isNull);
        expect(cell.corners, isNull);
      }
      // The frame itself is round.
      expect(_faces(find.byKey(_k)).first.shape, _border);
    });
  }

  testWidgets("a menu's rows take its corners; a row's own shape wins", (
    tester,
  ) async {
    final theme = BrutalThemeData.light().copyWith(menuStyle: _round);
    await _show(
      tester,
      const BrutalMenuPanel(
        children: [
          BrutalMenuRow(label: Text('Copy'), states: {}),
          BrutalMenuRow(label: Text('Paste'), states: {}, style: _round),
        ],
      ),
      theme: theme,
    );
    final rows = find.byType(BrutalMenuRow);
    expect(_cells(rows.at(0)).single.shape, isNull);
    expect(_cells(rows.at(1)).single.shape, _border);
  });

  testWidgets("a switch's thumb stands concentric with its track", (
    tester,
  ) async {
    final theme = BrutalThemeData.light();
    ShapeBorder? thumb() {
      final shaped = find.descendant(
        of: find.byKey(_k),
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
        ),
      );
      if (shaped.evaluate().isEmpty) return null;
      return (tester.widget<DecoratedBox>(shaped.last).decoration
              as ShapeDecoration)
          .shape;
    }

    await _show(
      tester,
      BrutalSwitch(
        value: true,
        onChanged: (_) {},
        semanticLabel: 'Steam',
        style: _round,
      ),
      theme: theme,
    );
    expect(thumb(), _nested(_border, EdgeInsets.all(theme.borderWidth)));
    // Square by default: no outline to follow.
    await _show(
      tester,
      BrutalSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Steam'),
      theme: theme,
    );
    expect(thumb(), isNull);
  });

  testWidgets("a palette's rows take its corners less their inset", (
    tester,
  ) async {
    final theme = BrutalThemeData.light();
    await _show(
      tester,
      SizedBox(
        width: 400,
        height: 300,
        child: BrutalCommandPalette(
          commands: [BrutalCommand(label: 'Open', onPressed: () {})],
          style: _round,
        ),
      ),
      theme: theme,
    );
    final row = _cells(find.byType(BrutalMenuRow)).single;
    expect(
      row.shape,
      _nested(
        _border,
        const EdgeInsets.all(BrutalSpacing.medium) +
            EdgeInsets.all(theme.borderWidth),
      ),
    );
  });

  testWidgets("a disclosure takes its group's corners inside a group", (
    tester,
  ) async {
    final theme = BrutalThemeData.light().copyWith(disclosureStyle: _round);
    await _show(
      tester,
      const SizedBox(
        width: 400,
        child: BrutalDisclosureGroup(
          children: [
            BrutalDisclosure(title: Text('Refunds'), child: Text('A day.')),
          ],
        ),
      ),
      theme: theme,
    );
    expect(_cells(find.byType(BrutalDisclosure)).single.shape, isNull);
    await _show(
      tester,
      const SizedBox(
        width: 400,
        child: BrutalDisclosure(title: Text('Refunds'), child: Text('A day.')),
      ),
      theme: theme,
    );
    expect(_cells(find.byType(BrutalDisclosure)).single.shape, _border);
  });
}
