// The laws over every part: each live specimen of the inventory, on a phone.
// Every control a finger or a screen reader can press stands in a box at
// least 40 px each way (words that link inside a line of text are exempt, as
// they are on the web). Each builds right to left and at twice the text with
// nothing overflowing. And every frame the pencil draws is symmetric about
// its upright middle, its two top corners alike and its two bottom ones
// alike, under Sketch's square scale and under a scale an app opens.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/host.dart';

const _inline = {'Link', 'Breadcrumb', 'HoverCard'};

const _opened = RawShapeScheme(
  corners: RawCornerScale(
    extraSmall: 4,
    small: 6,
    medium: 8,
    large: 12,
    extraLarge: 16,
  ),
  stroke: 1.5,
  depth: 0,
);

void _pressable(
  SemanticsNode node,
  Matrix4 transform,
  List<(String, Rect)> out, [
  Rect? scroller,
]) {
  final at = node.transform == null
      ? transform
      : (transform.clone()..multiply(node.transform!));
  final data = node.getSemanticsData();
  final rect = MatrixUtils.transformRect(at, node.rect);
  if (!node.isMergedIntoParent &&
      !_cut(node) &&
      !_atEdge(rect, scroller) &&
      (data.hasAction(SemanticsAction.tap) ||
          data.hasAction(SemanticsAction.longPress))) {
    out.add((data.label, rect));
  }
  final scrolls = const [
    SemanticsAction.scrollLeft,
    SemanticsAction.scrollRight,
    SemanticsAction.scrollUp,
    SemanticsAction.scrollDown,
  ].any(data.hasAction);
  node.visitChildren((child) {
    _pressable(child, at, out, scrolls ? rect : scroller);
    return true;
  });
}

/// Whether [rect], short of 40 across or down, stands at an edge of the
/// [scroller] holding it: cut by it, whole once scrolled to.
bool _atEdge(Rect rect, Rect? scroller) {
  if (scroller == null) return false;
  bool at(double a, double b) => (a - b).abs() < 0.5;
  return (rect.width < 39.5 &&
          (at(rect.left, scroller.left) || at(rect.right, scroller.right))) ||
      (rect.height < 39.5 &&
          (at(rect.top, scroller.top) || at(rect.bottom, scroller.bottom)));
}

/// Whether a scroller's edge cuts [node] short: a tab half scrolled out of
/// a row is whole once scrolled to, as a screen reader scrolls it in.
bool _cut(SemanticsNode node) {
  final clip = node.parentPaintClipRect ?? node.parentSemanticsClipRect;
  if (clip == null) return false;
  final r = node.rect;
  bool at(double a, double b) => (a - b).abs() < 0.5;
  return (r.width < 39.5 &&
          (at(r.left, clip.left) || at(r.right, clip.right))) ||
      (r.height < 39.5 && (at(r.top, clip.top) || at(r.bottom, clip.bottom)));
}

/// Every press on the page under 40 by 40, as "label" w×h.
List<String> _small(WidgetTester tester) {
  final root = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  final found = <(String, Rect)>[];
  _pressable(root, Matrix4.identity(), found);
  return [
    for (final (label, rect) in found)
      if (rect.width < 39.5 || rect.height < 39.5)
        '"$label" ${rect.width.toStringAsFixed(1)}×${rect.height.toStringAsFixed(1)}',
  ];
}

/// The frames whose corners differ across the upright middle.
List<String> _lopsided(WidgetTester tester, TextDirection direction) => [
  for (final frame in tester.widgetList<SketchFrame>(find.byType(SketchFrame)))
    if (frame.ink.radii.resolve(direction) case final r
        when r.topLeft != r.topRight || r.bottomLeft != r.bottomRight)
      '${frame.ink.radii}',
];

void main() {
  final inventory = SketchInventory.registry;
  final present = [
    for (final row in RawInventoryRow.all)
      if (inventory.entryFor(row.id)! case final entry when entry.isPresent)
        (row.id, entry.builder!),
  ];

  group('every press stands in 40 by 40', () {
    for (final (id, builder) in present) {
      if (_inline.contains(id)) continue;
      testWidgets(id, (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpSketch(tester, Builder(builder: builder), settle: false);
        await tester.pump(const Duration(seconds: 1));
        expect(_small(tester), isEmpty, reason: id);
        semantics.dispose();
      });
    }
  });

  // The effects are decoration an app may turn down or push past their
  // ends: under each preset and past both ends, every press still stands
  // in 40 by 40, every frame is symmetric and nothing throws.
  group('whatever the effects, each part keeps its laws', () {
    final settings = {
      ...SketchEffects.presets,
      'past the most': const SketchEffects(wobble: 9, overshoot: 9),
      'past the least': const SketchEffects(
        wobble: -1,
        overshoot: -1,
        secondPass: SketchSecondPass.off,
        hatch: SketchHatch.flat,
      ),
    };
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        final semantics = tester.ensureSemantics();
        for (final MapEntry(key: name, value: effects) in settings.entries) {
          await pumpSketch(
            tester,
            Builder(builder: builder),
            theme: SketchThemeData.light().copyWith(effects: effects),
            settle: false,
          );
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: '$id, $name');
          if (!_inline.contains(id)) {
            expect(_small(tester), isEmpty, reason: '$id, $name');
          }
          expect(
            _lopsided(tester, TextDirection.ltr),
            isEmpty,
            reason: '$id, $name',
          );
        }
        semantics.dispose();
      });
    }
  });

  group('right to left, each part builds', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        await pumpSketch(
          tester,
          Builder(builder: builder),
          direction: TextDirection.rtl,
          settle: false,
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('at twice the text, nothing overflows', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpSketch(tester, Builder(builder: builder), settle: false);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('every drawn frame is symmetric about its upright middle', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        for (final shapes in [null, _opened]) {
          for (final direction in TextDirection.values) {
            await pumpSketch(
              tester,
              Builder(builder: builder),
              direction: direction,
              theme: shapes == null
                  ? null
                  : SketchThemeData.light().copyWith(shapes: shapes),
              settle: false,
            );
            await tester.pump(const Duration(seconds: 1));
            expect(
              _lopsided(tester, direction),
              isEmpty,
              reason:
                  '$id, ${direction.name}, ${shapes == null ? 'square' : 'opened'}',
            );
          }
        }
      });
    }
  });
}
