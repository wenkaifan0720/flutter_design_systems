// The family's floor for long labels at large text (fluent2's C1): at 200%
// a row's label (a tree's, a list's, a menu's, a select option's, a tab's)
// is never cut mid-word with no ellipsis. It ends in the look's ellipsis
// (or fades), or the row grows with its words; the whole label stays in
// semantics. A look's long-label test pumps each row under its own app, on
// its ground, and asks [expectLabelWhole] of each.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// About forty characters, left to right.
const longLabelLtr = 'Quarterly service for every kitchen kettle';

/// About forty characters, right to left.
const longLabelRtl = 'الصيانة الفصلية لكل غلاية في المطبخ والبيت';

/// Pumps at 200% text for the rest of the test.
void largeText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Fails, naming [state], when words holding [label] under [part] are cut
/// with no ellipsis, inside their own box or by a clip round them, or when
/// no node in the semantics tree says the whole label.
void expectLabelWhole(
  WidgetTester tester,
  Finder part,
  String label, {
  required String state,
}) {
  final root = tester.renderObject(part);
  final found = <RenderParagraph>[];
  void visit(RenderObject node) {
    if (node is RenderParagraph &&
        node.hasSize &&
        node.text.toPlainText().toLowerCase().contains(label.toLowerCase())) {
      found.add(node);
    }
    node.visitChildren(visit);
  }

  visit(root);
  final faults = <String>[
    if (found.isEmpty) 'no words hold the label',
    for (final p in found) ...[
      if (_cut(p) &&
          p.overflow != TextOverflow.ellipsis &&
          p.overflow != TextOverflow.fade)
        'cut inside its ${p.size} box with no ellipsis '
            '(overflow: ${p.overflow.name})',
      if (_clip(p, root) case final by?) 'cut by $by',
    ],
  ];
  expect(faults, isEmpty, reason: '$state: "$label"');
  final said = RegExp(RegExp.escape(label), caseSensitive: false);
  expect(
    find.bySemanticsLabel(said),
    findsWidgets,
    reason: '$state: the whole label in semantics',
  );
}

// Whether [p]'s words need more room than its box: more lines than it
// holds, or wider or taller than it is.
bool _cut(RenderParagraph p) {
  final ellipsis = p.overflow == TextOverflow.ellipsis;
  final painter = TextPainter(
    text: p.text,
    textAlign: p.textAlign,
    textDirection: p.textDirection,
    textScaler: p.textScaler,
    maxLines: p.maxLines,
    ellipsis: ellipsis ? '…' : null,
    locale: p.locale,
    strutStyle: p.strutStyle,
    textWidthBasis: p.textWidthBasis,
    textHeightBehavior: p.textHeightBehavior,
  );
  try {
    painter.layout(
      maxWidth: p.softWrap || ellipsis ? p.size.width + 0.5 : double.infinity,
    );
    return painter.didExceedMaxLines ||
        painter.width > p.size.width + 0.5 ||
        painter.height > p.size.height + 0.5;
  } finally {
    painter.dispose();
  }
}

// The clip between [p] and [root] that cuts [p]'s box, named; null when
// none does. A scroll view's clip is left out: words scrolled past its
// edge are there to scroll to.
String? _clip(RenderParagraph p, RenderObject root) {
  for (RenderObject? node = p.parent; node != null; node = node.parent) {
    if (node is RenderAbstractViewport) return null;
    final clips =
        node is RenderClipRect ||
        node is RenderClipRRect ||
        node is RenderClipPath ||
        node is RenderClipOval;
    if (clips && node is RenderBox && node.hasSize) {
      final box = MatrixUtils.transformRect(
        p.getTransformTo(node),
        Offset.zero & p.size,
      );
      final room = (Offset.zero & node.size).inflate(0.5);
      if (!(room.contains(box.topLeft) && room.contains(box.bottomRight))) {
        return '${node.runtimeType} ${node.size} round it';
      }
    }
    if (node == root) return null;
  }
  return null;
}
