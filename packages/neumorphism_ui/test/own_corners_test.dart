// A part's corners and the theme's shapes, drawn as given: every shaped part takes the corners its style gives, each
// corner its own (a square one square, start and end mirrored right to left); a style's shape wins and is drawn as
// given; a strip's bank and a menu's rows follow the step; a change of corners, or of the theme's scale, eases with no
// snap.
import 'dart:typed_data';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _shotKey = ValueKey('shot');

// Every corner square.
const _square = RawCorners.all(RawCorner.none);

// Two corners square and two the part's own: corners that differ, each drawn its own.
const _diagonal = RawCorners(
  topStart: RawCorner.none,
  bottomEnd: RawCorner.none,
);

const _opaque = Color(0xFF203040);

NeumorphicStyle _cut(RawCorners corners) =>
    NeumorphicStyle(corners: WidgetStatePropertyAll(corners));

void _none() {}

void _ignore(Object? _) {}

Widget _app(
  Widget part,
  TextDirection direction, {
  NeumorphicThemeData? theme,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) => NeumorphicHost(
    theme: theme,
    brightness: Brightness.light,
    child: Directionality(textDirection: direction, child: app!),
  ),
  home: Material(
    type: MaterialType.transparency,
    child: Center(
      child: RepaintBoundary(
        key: _shotKey,
        child: Padding(padding: const EdgeInsets.all(32), child: part),
      ),
    ),
  ),
);

Future<void> _show(
  WidgetTester tester,
  Widget part,
  TextDirection direction, {
  NeumorphicThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(720, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // A fresh tree: nothing left open from the last part.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_app(part, direction, theme: theme));
  await tester.pumpAndSettle();
}

Iterable<Element> _outlines() => find
    .descendant(
      of: find.byKey(_shotKey),
      matching: find.byType(AnimatedNeumorphicShape),
    )
    .evaluate();

OutlinedBorder? _shapeOf(Element e) =>
    (e.widget as AnimatedNeumorphicShape).shape;

// The radius an outline is drawn at: a part's own, or the bank a cell is cut from; null when its corners differ.
double? _radiusOf(OutlinedBorder? shape) => switch (shape) {
  NeumorphicRoundedBorder(borderRadius: null, :final radius) => radius,
  NeumorphicCellBorder(:final bank) => _radiusOf(bank),
  _ => null,
};

// Each corner of a rounded outline, read in [direction].
BorderRadius? _cornersOf(OutlinedBorder? shape, TextDirection direction) =>
    switch (shape) {
      NeumorphicRoundedBorder(:final borderRadius?) => borderRadius.resolve(
        direction,
      ),
      NeumorphicRoundedBorder(:final radius) => BorderRadius.circular(radius),
      _ => null,
    };

List<OutlinedBorder?> _shapes() => [for (final e in _outlines()) _shapeOf(e)];

Rect _rectOf(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

// Each shaped part, built with a style.
final Map<String, Widget Function(NeumorphicStyle s)> _parts = {
  'button': (s) =>
      NeumorphicButton(onPressed: _none, style: s, child: const Text('Share')),
  'act': (s) => NeumorphicButton.filled(
    onPressed: _none,
    style: s,
    child: const Text('Save'),
  ),
  'chip': (s) => NeumorphicChip(
    label: const Text('Vegetarian'),
    onPressed: _none,
    style: s,
  ),
  'card': (s) => SizedBox(
    width: 260,
    child: NeumorphicCard(title: const Text('On pace'), style: s),
  ),
  'well': (s) => SizedBox(
    width: 260,
    child: NeumorphicWell(style: s, child: const Text('On pace')),
  ),
  'text field': (s) => SizedBox(
    width: 260,
    child: NeumorphicTextField(labelText: 'Name', onChanged: _ignore, style: s),
  ),
  'select': (s) => SizedBox(
    width: 260,
    child: NeumorphicSelect<String>(
      labelText: 'Space',
      options: const [NeumorphicMenuItem('quiet', label: Text('Quiet room'))],
      value: 'quiet',
      onChanged: _ignore,
      style: s,
    ),
  ),
  'badge': (s) => NeumorphicBadge(
    3,
    semanticLabel: '3 unread',
    style: s,
    child: const Icon(NeumorphicGlyphs.bell),
  ),
  'checkbox': (s) => NeumorphicCheckbox(
    value: true,
    semanticLabel: 'Walk',
    onChanged: _ignore,
    style: s,
  ),
  'snack bar': (s) => SizedBox(
    width: 340,
    child: NeumorphicSnackBar(message: const Text('Saved to Drafts'), style: s),
  ),
};

// The shot's paint, taken at four pixels a point: a point's red, green, blue and alpha (the wall round a part is left
// clear, so a cast shade is its alpha).
Future<List<int> Function(Offset)> _paintOf(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shotKey),
  );
  final origin = boundary.localToGlobal(Offset.zero);
  const scale = 4.0;
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: scale);
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (bytes, width);
  });
  final (ByteData bytes, int width) = shot!;
  return (Offset p) {
    final x = ((p.dx - origin.dx) * scale).floor();
    final y = ((p.dy - origin.dy) * scale).floor();
    final i = 4 * (y * width + x);
    return [for (var k = 0; k < 4; k++) bytes.getUint8(i + k)];
  };
}

// Whether a point is drawn in [_opaque], [within] a summed channel distance.
Future<bool Function(Offset)> _inkOf(
  WidgetTester tester, {
  int within = 48,
}) async {
  final paint = await _paintOf(tester);
  return (Offset p) {
    final [r, g, b, _] = paint(p);
    return (r - 0x20).abs() + (g - 0x30).abs() + (b - 0x40).abs() < within;
  };
}

// How far in along the diagonal from [rect]'s top left the face's ink begins: about 0.29 of the corner's radius.
Future<double> _cornerDepth(WidgetTester tester, Rect rect) async {
  final ink = await _inkOf(tester);
  for (var i = 0.0; i < rect.shortestSide / 2; i += 0.25) {
    if (ink(rect.topLeft + Offset(i + .125, i + .125))) return i;
  }
  return rect.shortestSide / 2;
}

void main() {
  test(
    "a theme's corners are drawn as given; the ranges only name the look's own",
    () {
      const own = NeumorphicThemeData.defaultShapeScheme;
      expect(NeumorphicThemeData.shapeRanges.contains(own), isTrue);
      final square = own.copyWith(
        corners: const RawCornerScale(
          extraSmall: 0,
          small: 0,
          medium: 0,
          large: 0,
          extraLarge: 0,
        ),
      );
      expect(
        NeumorphicThemeData.porcelain()
            .copyWith(shapeScheme: square)
            .shapeScheme,
        square,
      );
    },
  );

  for (final MapEntry(key: name, value: build) in _parts.entries) {
    testWidgets("a $name takes the corners its style gives, each its own", (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await _show(tester, build(const NeumorphicStyle()), direction);
        final own = _shapes();
        await _show(tester, build(_cut(_square)), direction);
        final square = [
          for (final s in _shapes())
            if (!own.contains(s)) s,
        ];
        expect(square, isNotEmpty, reason: direction.name);
        for (final s in square) {
          expect(_radiusOf(s), 0, reason: '$s, ${direction.name}');
        }
        // Its press, its focus and its face are drawn to one outline.
        expect(square.toSet(), hasLength(1), reason: direction.name);
        await _show(tester, build(_cut(_diagonal)), direction);
        final diagonal = [
          for (final s in _shapes())
            if (!own.contains(s)) s,
        ];
        expect(
          diagonal,
          isNotEmpty,
          reason: 'corners that differ, ${direction.name}',
        );
        final ltr = direction == TextDirection.ltr;
        for (final s in diagonal) {
          final r = _cornersOf(s, direction)!;
          // The top start and the bottom end square, the other two the part's own round, mirrored right to left.
          expect(ltr ? r.topLeft : r.topRight, Radius.zero, reason: '$s');
          expect(ltr ? r.bottomRight : r.bottomLeft, Radius.zero, reason: '$s');
          expect(
            (ltr ? r.topRight : r.topLeft).x,
            greaterThan(0),
            reason: '$s',
          );
          expect(
            (ltr ? r.bottomLeft : r.bottomRight).x,
            greaterThan(0),
            reason: '$s',
          );
        }
      }
    });
  }

  for (final (name, part) in [
    (
      'switch',
      (NeumorphicStyle s) => NeumorphicSwitch(
        value: true,
        onChanged: _ignore,
        semanticLabel: 'Face ID',
        style: s,
      ),
    ),
    (
      'round key',
      (NeumorphicStyle s) => NeumorphicRoundButton(
        const Icon(NeumorphicGlyphs.info),
        semanticLabel: 'Share',
        onPressed: _none,
        style: s,
      ),
    ),
  ]) {
    testWidgets("a $name keeps its own round: its geometry is the part", (
      tester,
    ) async {
      await _show(tester, part(const NeumorphicStyle()), TextDirection.ltr);
      final own = _shapes();
      await _show(tester, part(_cut(_square)), TextDirection.ltr);
      expect(_shapes(), own);
    });
  }

  testWidgets("a part's face is painted to its corners", (tester) async {
    Widget card(RawCorners? corners) => SizedBox(
      width: 260,
      child: NeumorphicCard(
        title: const Text('On pace'),
        style: NeumorphicStyle(
          backgroundColor: const WidgetStatePropertyAll(_opaque),
          corners: corners == null ? null : WidgetStatePropertyAll(corners),
        ),
      ),
    );
    for (final (corners, inked) in [(null, false), (_square, true)]) {
      await _show(tester, card(corners), TextDirection.ltr);
      final rect = _rectOf(_outlines().first);
      // The face's own ink, not the dark relief its fill casts beside it.
      final ink = await _inkOf(tester, within: 12);
      // 2.5 in from each corner: the face's ink where the corners are square, the wall at the card's own round.
      const d = 2.5;
      expect(
        [
          ink(rect.topLeft + const Offset(d, d)),
          ink(rect.topRight + const Offset(-d, d)),
          ink(rect.bottomLeft + const Offset(d, -d)),
          ink(rect.bottomRight + const Offset(-d, -d)),
        ],
        List.filled(4, inked),
        reason: '$corners',
      );
    }
  });

  testWidgets("an app's corners redraw a part and never move its words", (
    tester,
  ) async {
    for (final name in ['button', 'act', 'chip', 'text field', 'select']) {
      final build = _parts[name]!;
      Rect words() => tester.getRect(
        find
            .descendant(
              of: find.byKey(_shotKey),
              matching: find.byType(RichText),
            )
            .first,
      );
      Size size() => tester.getSize(find.byKey(_shotKey));
      await _show(tester, build(const NeumorphicStyle()), TextDirection.ltr);
      final (ownWords, ownSize) = (words(), size());
      await _show(tester, build(_cut(_square)), TextDirection.ltr);
      expect(words(), ownWords, reason: name);
      expect(size(), ownSize, reason: name);
    }
  });

  testWidgets("a style's shape wins over its corners", (tester) async {
    const shape = NeumorphicRoundedBorder(radius: 8);
    await _show(
      tester,
      const NeumorphicButton(
        onPressed: _none,
        style: NeumorphicStyle(
          shape: WidgetStatePropertyAll(shape),
          corners: WidgetStatePropertyAll(_square),
        ),
        child: Text('Save'),
      ),
      TextDirection.ltr,
    );
    expect(_shapes(), contains(shape));
    expect(_shapes().map(_radiusOf), isNot(contains(0)));
  });

  testWidgets("a style's sharp shape is drawn as given", (tester) async {
    await _show(
      tester,
      const NeumorphicButton(
        onPressed: _none,
        style: NeumorphicStyle(
          shape: WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 2)),
        ),
        child: Text('Save'),
      ),
      TextDirection.ltr,
    );
    expect(_shapes().map(_radiusOf), contains(2));
  });

  testWidgets("an app's corners are drawn in the theme's scale", (
    tester,
  ) async {
    final theme = NeumorphicThemeData.porcelain().copyWith(
      shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
        corners: NeumorphicThemeData.defaultShapeScheme.corners.copyWith(
          large: 28,
        ),
      ),
    );
    await _show(
      tester,
      NeumorphicButton(
        onPressed: _none,
        style: _cut(const RawCorners.all(RawCorner.large)),
        child: const Text('Save'),
      ),
      TextDirection.ltr,
      theme: theme,
    );
    expect(_shapes().map(_radiusOf), contains(28));
  });

  testWidgets("a strip's bank takes the step; the seams stay", (tester) async {
    Widget strip({NeumorphicStyle? style}) => NeumorphicSegmentedButton<String>(
      semanticLabel: 'Range',
      segments: const [
        NeumorphicButtonSegment('a', label: Text('Day')),
        NeumorphicButtonSegment('b', label: Text('Week')),
        NeumorphicButtonSegment('c', label: Text('Month')),
      ],
      value: 'b',
      onChanged: _ignore,
      style: style,
    );
    List<(Element, NeumorphicCellBorder)> cells() => [
      for (final e in _outlines())
        if (_shapeOf(e) case final NeumorphicCellBorder cell) (e, cell),
    ]..sort((a, b) => _rectOf(a.$1).left.compareTo(_rectOf(b.$1).left));
    // The middle cell's outline in its own box.
    Path middle(TextDirection direction) {
      final (e, cell) = cells()[1];
      return cell.getOuterPath(
        Offset.zero & _rectOf(e).size,
        textDirection: direction,
      );
    }

    for (final direction in TextDirection.values) {
      await _show(tester, strip(style: _cut(_square)), direction);
      expect(cells(), hasLength(3), reason: direction.name);
      for (final (_, cell) in cells()) {
        // Every cell is cut from the bank, which takes the step.
        expect(_radiusOf(cell), 0);
      }
      final size = _rectOf(cells()[1].$1).size;
      final cut = middle(direction);
      await _show(tester, strip(), direction);
      final own = middle(direction);
      // The middle cell meets its neighbours on both sides: drawn as it is without the corners, its seams too.
      final moved = [
        for (var x = .5; x < size.width; x += 1)
          for (var y = .5; y < size.height; y += 1)
            if (cut.contains(Offset(x, y)) != own.contains(Offset(x, y)))
              Offset(x, y),
      ];
      expect(moved, isEmpty, reason: direction.name);
    }
  });

  testWidgets("a menu's rows stand concentric with its corners", (
    tester,
  ) async {
    final theme = NeumorphicThemeData.porcelain().copyWith(
      menuStyle: _cut(const RawCorners.all(RawCorner.large)),
    );
    await _show(
      tester,
      const NeumorphicMenu<String>(
        items: [
          NeumorphicMenuItem('a', label: Text('Rename')),
          NeumorphicMenuItem('b', label: Text('Move')),
          NeumorphicMenuItem('c', label: Text('Delete')),
        ],
        onSelected: _ignore,
      ),
      TextDirection.ltr,
      theme: theme,
    );
    final outlines = _outlines().toList();
    final menu = outlines.reduce(
      (a, b) => _rectOf(a).height >= _rectOf(b).height ? a : b,
    );
    final outer = _radiusOf(_shapeOf(menu))!;
    expect(outer, NeumorphicThemeData.defaultShapeScheme.corners.large);
    final rows = [
      for (final e in outlines)
        if (!identical(e, menu) && _radiusOf(_shapeOf(e)) != null) e,
    ];
    expect(rows, isNotEmpty);
    // Concentric: a row's corners are the menu's, its inset less, all round.
    for (final row in rows) {
      expect(_radiusOf(_shapeOf(row)), lessThan(outer));
    }
  });

  test('a change of radius lerps, no snap', () {
    const own = NeumorphicRoundedBorder(radius: 12);
    const given = NeumorphicRoundedBorder(radius: 24);
    final mid = OutlinedBorder.lerp(own, given, .5)! as NeumorphicRoundedBorder;
    expect(mid.radius, 18);
    final back =
        OutlinedBorder.lerp(given, own, .25)! as NeumorphicRoundedBorder;
    expect(back.radius, 21);
  });

  testWidgets("a face moves between its own corners and an app's, no snap", (
    tester,
  ) async {
    // Hovered, the key turns every corner square; it eases there.
    final style = NeumorphicStyle(
      backgroundColor: const WidgetStatePropertyAll(_opaque),
      corners: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.hovered)
            ? const RawCorners.all(RawCorner.none)
            : null,
      ),
    );
    await _show(
      tester,
      SizedBox(
        width: 200,
        child: NeumorphicButton.filled(
          onPressed: _none,
          style: style,
          child: const Text('Save'),
        ),
      ),
      TextDirection.ltr,
    );
    final rect = _rectOf(_outlines().first);
    final rest = await _cornerDepth(tester, rect);
    expect(rest, greaterThan(3), reason: 'its own round at rest');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: rect.center);
    addTearDown(mouse.removePointer);
    await tester.pump();
    final depths = <double>[rest];
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      depths.add(await _cornerDepth(tester, rect));
    }
    await tester.pumpAndSettle();
    final held = await _cornerDepth(tester, rect);
    expect(held, lessThan(rest - 1), reason: 'square once hovered');
    final most = (rest - held) * .45 + .5;
    for (var i = 1; i < depths.length; i++) {
      expect(
        (depths[i] - depths[i - 1]).abs(),
        lessThanOrEqualTo(most),
        reason: 'frame $i of $depths',
      );
    }
    expect(
      depths.where((d) => d > held + .2 && d < rest - .2).length,
      greaterThan(1),
    );
  });

  group("the theme's shapes", () {
    const least = RawCornerScale(
      extraSmall: 6,
      small: 6,
      medium: 8,
      large: 14,
      extraLarge: 20,
      fullMaxRadius: 24,
    );
    const most = RawCornerScale(
      extraSmall: 6,
      small: 10,
      medium: 16,
      large: 28,
      extraLarge: 20,
      fullMaxRadius: 24,
    );

    for (final (end, scale, slab, control) in [
      ('least', least, 14.0, 8.0),
      ('most', most, 28.0, 16.0),
    ]) {
      testWidgets("a card and a field follow the theme at its $end", (
        tester,
      ) async {
        await _show(
          tester,
          const SizedBox(
            width: 260,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeumorphicCard(title: Text('On pace')),
                SizedBox(height: 16),
                NeumorphicTextField(labelText: 'Name'),
              ],
            ),
          ),
          TextDirection.ltr,
          theme: NeumorphicThemeData.porcelain().copyWith(
            shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
              corners: scale,
            ),
          ),
        );
        final radii = {
          for (final e in _outlines())
            if (_shapeOf(e) case NeumorphicRoundedBorder(:final radius)) radius,
        };
        expect(radii, containsAll([slab, control]));
      });
    }

    testWidgets("a theme's depth casts the relief deeper or shallower", (
      tester,
    ) async {
      final shade = <double, int>{};
      for (final depth in [.5, 1.5]) {
        await _show(
          tester,
          const SizedBox(
            width: 260,
            child: NeumorphicCard(title: Text('On pace')),
          ),
          TextDirection.ltr,
          theme: NeumorphicThemeData.porcelain().copyWith(
            shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
              depth: depth,
            ),
          ),
        );
        final card = _rectOf(_outlines().first);
        final paint = await _paintOf(tester);
        // The shade cast under the card's bottom end, summed down 24 points.
        var sum = 0;
        for (var d = 1; d <= 24; d++) {
          sum += paint(card.bottomRight + Offset(-24, d + .125))[3];
        }
        shade[depth] = sum;
      }
      expect(shade[1.5]!, greaterThan(shade[.5]! * 1.2), reason: '$shade');
    });

    testWidgets(
      "a theme switched from one end of the look's range to the other eases",
      (tester) async {
        Widget card(RawCornerScale scale) => _app(
          const SizedBox(
            width: 260,
            child: NeumorphicCard(
              title: Text('On pace'),
              style: NeumorphicStyle(
                backgroundColor: WidgetStatePropertyAll(_opaque),
              ),
            ),
          ),
          TextDirection.ltr,
          theme: NeumorphicThemeData.porcelain().copyWith(
            shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(
              corners: scale,
            ),
          ),
        );
        tester.view.physicalSize = const Size(720, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(card(least));
        await tester.pumpAndSettle();
        final rect = _rectOf(_outlines().first);
        final from = await _cornerDepth(tester, rect);
        await tester.pumpWidget(card(most));
        final depths = <double>[from];
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull);
          depths.add(await _cornerDepth(tester, rect));
        }
        await tester.pumpAndSettle();
        final to = await _cornerDepth(tester, rect);
        // A card's corner is the slab: from 14 to 28.
        expect(to, greaterThan(from + 2.5), reason: 'from 14 to 28');
        final step = (to - from) * .45 + .5;
        for (var i = 1; i < depths.length; i++) {
          expect(depths[i], greaterThanOrEqualTo(depths[i - 1] - .5));
          expect(
            depths[i] - depths[i - 1],
            lessThanOrEqualTo(step),
            reason: 'frame $i of $depths',
          );
        }
        expect(
          depths.where((d) => d > from + .2 && d < to - .2).length,
          greaterThan(1),
        );
      },
    );
  });
}
