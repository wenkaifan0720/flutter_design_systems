/// On a Mac, a text entry beside the buttons of its field. Not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// For a render object whose node is the text entry and holds the field's other
/// controls: a button that shows the password, or clears the field.
///
/// Flutter makes a Mac's own text field of such a node, and that has nothing in
/// it: VoiceOver never comes to the buttons. So there the node is a group, and
/// the entry a node of its own in it, before the buttons. It is so in a field
/// without a button too: one that comes with the first letter would otherwise
/// put another text field in the place of the one that is being typed in.
///
/// It can go once Flutter's text field on a Mac has the nodes in it as its
/// children (`accessibilityChildren`; not in 3.50.3).
mixin EntryBeside on RenderObject {
  SemanticsNode? _entry;

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.macOS ||
        !config.isTextField ||
        node.isMergedIntoParent) {
      _entry = null;
      super.assembleSemanticsNode(node, config, children);
      return;
    }
    final entry = _entry ??= SemanticsNode(showOnScreen: showOnScreen);
    entry.rect = semanticBounds;
    // What is merged into the entry stays in it.
    final merges = config.isMergingSemanticsOfDescendants;
    final group = SemanticsConfiguration()..isHidden = config.isHidden;
    if (config.sortKey case final order?) group.sortKey = order;
    node.updateWith(
      config: group,
      childrenInInversePaintOrder: [entry, if (!merges) ...children],
    );
    entry.updateWith(
      config: config,
      childrenInInversePaintOrder: merges ? [...children] : const [],
    );
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _entry = null;
  }
}
