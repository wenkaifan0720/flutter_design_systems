/// On a Mac, a text entry beside the buttons of its field. Not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'hidden_text.dart';

/// For a render object whose node is the text entry and holds the field's other
/// controls: a button that shows the password, or clears the field.
///
/// Flutter makes a Mac's own text field of such a node, and VoiceOver finds
/// nothing in that. So there the node is a group with the entry and the buttons
/// in it, also without a button: the first one to come would otherwise replace
/// the text field that is being typed in. It can go once Flutter's text field
/// has `accessibilityChildren` on a Mac (not in 3.50.3).
mixin EntryBeside on RenderObject {
  SemanticsNode? _entry;
  bool _wasInWords = false;

  /// The entry: what finds a field by its node, such as
  /// `find.bySemanticsLabel`, finds the same node as on other systems.
  @override
  SemanticsNode? get debugSemantics {
    final node = super.debugSemantics;
    return node == null ? null : _entry ?? node;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.macOS ||
        node.isMergedIntoParent ||
        !config.isTextField && (config.explicitChildNodes || !_isInWords)) {
      _entry = null;
      super.assembleSemanticsNode(node, config, children);
      return;
    }
    // Words that become a text field are another part. The system gives the
    // keyboard to one it knows whose text has changed.
    final inWords = !config.isTextField;
    if (_wasInWords != inWords) _entry = null;
    _wasInWords = inWords;
    final entry = _entry ??= SemanticsNode(showOnScreen: showOnScreen);
    entry.rect = node.rect;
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

  // A field that hides its text is no text field there.
  bool get _isInWords {
    var isInWords = false;
    void look(RenderObject part) {
      if (isInWords) return;
      if (part is RenderHiddenText) {
        isInWords = part.isInWords;
        return;
      }
      // A password on a node of its own leaves the group's words there.
      final config = SemanticsConfiguration();
      part.describeSemanticsConfiguration(config);
      if (config.isSemanticBoundary || config.explicitChildNodes) return;
      part.visitChildrenForSemantics(look);
    }

    visitChildrenForSemantics(look);
    return isInWords;
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _entry = null;
  }
}
