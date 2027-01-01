import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The node by which a screen reader knows a text field: its name, its words, and the signs in it, such as a unit.
///
/// On a Mac the buttons in the field stand beside that node, in a group without a name. Flutter makes a Mac's own text field of it, and that has
/// nothing in it: VoiceOver never came to the button that shows a password. ui_core does the same for its own fields. It can go once Flutter's
/// text field there has the nodes in it as its children (`accessibilityChildren`; not in 3.50.3).
class FieldNode extends SingleChildRenderObjectWidget {
  /// Makes the node of the text field in [child].
  const FieldNode({
    super.key,
    required this.isOwn,
    required this.label,
    required super.child,
  });

  /// Whether the field is a node of its own, and not part of one around it.
  final bool isOwn;

  /// What the field is called.
  final String? label;

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) =>
      _RenderFieldNode(
        container: isOwn,
        properties: SemanticsProperties(label: label),
        textDirection: Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSemanticsAnnotations renderObject,
  ) => renderObject
    ..container = isOwn
    ..properties = SemanticsProperties(label: label)
    ..textDirection = Directionality.maybeOf(context);
}

class _RenderFieldNode extends RenderSemanticsAnnotations {
  _RenderFieldNode({
    required super.container,
    required super.properties,
    required super.textDirection,
  });

  SemanticsNode? _words;
  bool _wasField = true;

  // The words: an app's test that looks for the field by its name, as with `find.bySemanticsLabel`, finds the same node as on other systems.
  @override
  SemanticsNode? get debugSemantics {
    final node = super.debugSemantics;
    return node == null ? null : _words ?? node;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.macOS ||
        // A hidden password can be words with a focus, and no text field.
        !config.isTextField && config.isFocused == null ||
        node.isMergedIntoParent) {
      _words = null;
      super.assembleSemanticsNode(node, config, children);
      return;
    }
    // Also without a button: one that comes with the first letter would put another text field in the place of the one that is typed in.
    // Words that become a text field are another part: a Mac gives the keyboard to a text field it knows whose text changes.
    if (_wasField != config.isTextField) _words = null;
    _wasField = config.isTextField;
    final words = _words ??= SemanticsNode(showOnScreen: showOnScreen);
    // As far as it shows: a list may cut it off.
    words.rect = node.rect.isEmpty ? semanticBounds : node.rect;
    final group = SemanticsConfiguration()..isHidden = config.isHidden;
    if (config.sortKey case final order?) group.sortKey = order;
    node.updateWith(
      config: group,
      childrenInInversePaintOrder: [words, ...children],
    );
    words.updateWith(config: config, childrenInInversePaintOrder: const []);
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _words = null;
  }
}
