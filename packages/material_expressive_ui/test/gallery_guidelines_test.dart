// Flutter's accessibility guidelines on every gallery page: tap targets at
// ui_core's touch floor, 40 px (Expressive's floor for a finger and a pointer; Compose's 48 is the one Material
// measure the look leaves) and a label on every tappable node. Each is evaluated on its own, so one failing never
// hides another. Readability of the look's own colours is judged by eye in review: no contrast number is a test.
//
// Tap targets are Flutter's two guidelines, measured at the scale a node is laid out at: a page drawn inside a scaled
// device preview (the preview page shows a phone at a fraction of its size) is a picture of that phone, and its
// targets are held to the size in the phone's own pixels.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargets;
import 'package:ui_core_test/guidelines.dart';

import 'gallery_support.dart';

void main() {
  setUpAll(loadExpressiveFonts);

  // Neither a preset nor a mode changes a target or a label: they take turns
  // over the pages.
  final cases = presetsAndModes.toList();
  for (final (row, page) in galleryPages.indexed) {
    final (preset, b) = cases[row % cases.length];
    testWidgets('${page.id} in $preset ${b.name} meets the guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpGalleryPage(tester, page, preset, b);
      final failed = await galleryGuidelineFailures(tester);
      expect(failed, isEmpty, reason: failed.join('\n'));
      semantics.dispose();
    });
  }
}

final _floor = _LaidOutTapTargetGuideline(size: RawTapTargets.fallback.touch);

/// The guideline, except that a node drawn smaller than it is laid out (under a transform that scales it down)
/// is held to the size in its own coordinates, and that a cell of a data grid may be half scrolled away.
class _LaidOutTapTargetGuideline extends DesignTapTargetGuideline {
  const _LaidOutTapTargetGuideline({required super.size});

  @override
  bool shouldSkipNode(SemanticsNode node) {
    if (super.shouldSkipNode(node)) return true;
    final clip = node.parentPaintClipRect;
    if (clip != null &&
        node.role == SemanticsRole.cell &&
        (node.rect.top <= clip.top || node.rect.bottom >= clip.bottom)) {
      return true;
    }
    for (SemanticsNode? n = node; n != null; n = n.parent) {
      if (_planeScale(n.transform) < 1 - precisionErrorTolerance) {
        final own = node.rect.size;
        return own.width >= size.width - precisionErrorTolerance &&
            own.height >= size.height - precisionErrorTolerance;
      }
    }
    return false;
  }
}

/// The smaller of [t]'s scales along x and y (a node's transform scales the plane; its z scale is always 1).
double _planeScale(Matrix4? t) {
  if (t == null) return 1;
  final m = t.storage;
  return math.min(
    math.sqrt(m[0] * m[0] + m[1] * m[1]),
    math.sqrt(m[4] * m[4] + m[5] * m[5]),
  );
}

/// The tap-target and label guidelines, read from the semantics tree.
Future<List<String>> galleryGuidelineFailures(WidgetTester tester) async {
  final failed = <String>[];
  for (final (name, guideline) in [
    ('40 px targets (the touch floor)', _floor),
    ('labelled targets', labeledTapTargetGuideline),
  ]) {
    final result = await guideline.evaluate(tester);
    if (!result.passed) failed.add('$name: ${result.reason}');
  }
  return failed;
}
