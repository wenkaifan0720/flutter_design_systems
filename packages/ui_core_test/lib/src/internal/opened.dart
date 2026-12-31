/// What a control opens, as a screen reader finds it. Not exported.
library;

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The controls on the screen, first those that say whether they are expanded.
List<Rect> controlsOn(WidgetTester tester) {
  final expands = <Rect>[], others = <Rect>[];
  _visit(tester, (node, data, rect) {
    if (!data.hasAction(SemanticsAction.tap)) return;
    (data.flagsCollection.isExpanded == Tristate.none ? others : expands).add(
      rect,
    );
  });
  return [...expands, ...others];
}

/// The middle of the first text field on the screen.
Offset fieldOn(WidgetTester tester) {
  Offset? middle;
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isTextField) middle ??= rect.center;
  });
  expect(middle, isNotNull, reason: 'It has no text field.');
  return middle!;
}

/// All that a screen reader finds on the screen, with the place of each.
Map<String, Rect> saidOn(WidgetTester tester) {
  final said = <String, Rect>{};
  _visit(tester, (node, data, rect) {
    final before = said[data.label];
    said[data.label] = before == null ? rect : before.expandToInclude(rect);
  });
  return said..remove('');
}

void _visit(
  WidgetTester tester,
  void Function(SemanticsNode node, SemanticsData data, Rect rect) see,
) {
  void visit(SemanticsNode node, Matrix4 above) {
    final transform = node.transform;
    final to = transform == null ? above : above.multiplied(transform);
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden) {
        see(node, data, MatrixUtils.transformRect(to, node.rect));
      }
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, Matrix4.identity());
  }
}

/// Lets everything that moves come to its end.
Future<void> restOf(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
