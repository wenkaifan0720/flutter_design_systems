// The touch floor, over every part: in each live specimen of the inventory,
// every control a finger or a screen reader can press stands in a box at
// least 40 px each way. Words that link inside a line of text (a link, a
// breadcrumb's crumb) are exempt, as they are on the web.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'support/host.dart';

const _inline = {'Link', 'Breadcrumb', 'HoverCard'};

void _pressable(
  SemanticsNode node,
  Matrix4 transform,
  List<(String, Rect)> out,
) {
  final at = node.transform == null
      ? transform
      : (transform.clone()..multiply(node.transform!));
  final data = node.getSemanticsData();
  if (!node.isMergedIntoParent &&
      (data.hasAction(SemanticsAction.tap) ||
          data.hasAction(SemanticsAction.longPress))) {
    out.add((data.label, MatrixUtils.transformRect(at, node.rect)));
  }
  node.visitChildren((child) {
    _pressable(child, at, out);
    return true;
  });
}

void main() {
  for (final row in RawInventoryRow.all) {
    final entry = LacquerInventory.registry.entryFor(row.id)!;
    if (!entry.isPresent || _inline.contains(row.id)) continue;
    testWidgets('${row.id}: every press stands in 40 by 40', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLacquer(
        tester,
        Builder(builder: entry.builder!),
        settle: false,
      );
      await tester.pump(const Duration(seconds: 1));
      final root = tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!;
      final found = <(String, Rect)>[];
      _pressable(root, Matrix4.identity(), found);
      final small = [
        for (final (label, rect) in found)
          if (rect.width < 39.5 || rect.height < 39.5)
            '"$label" ${rect.width.toStringAsFixed(1)}×${rect.height.toStringAsFixed(1)}',
      ];
      expect(small, isEmpty, reason: row.id);
      semantics.dispose();
    });
  }
}
