/// A chat message's node: its sentence, and inside it the button that sends
/// a failed message again. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../chat.dart' show RawChatMessage;
import 'browser_menu.dart';
import 'semantics_proxy.dart';

/// Marks the semantics node of the button that sends a failed message again.
const SemanticsTag _retryTag = SemanticsTag('RawChatMessage.retry');

/// Tells the buttons a [RawChatMessage]'s builder draws which press sends
/// the message again.
class ChatRetryScope extends InheritedWidget {
  /// Offers [retry] to the buttons in [child]; null: there is none.
  const ChatRetryScope({super.key, required this.retry, required super.child});

  /// Sends the message again.
  final VoidCallback? retry;

  /// Whether [onPressed] sends the message [context] stands in again; null
  /// outside a message.
  static bool? sends(BuildContext context, VoidCallback? onPressed) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChatRetryScope>();
    if (scope == null) return null;
    return onPressed != null && onPressed == scope.retry;
  }

  /// [button], its node marked when it [sends] its message again. A message's
  /// button keeps its place in the tree as that turns on and off; [sends] is
  /// null outside one.
  static Widget mark(Widget button, {required bool? sends}) => sends == null
      ? button
      : Semantics(tagForChildren: sends ? _retryTag : null, child: button);

  @override
  bool updateShouldNotify(ChatRetryScope oldWidget) => retry != oldWidget.retry;
}

/// A message's node, saying [label], round what its builder draws.
class ChatMessageSemantics extends SingleChildRenderObjectWidget {
  /// The node round [child].
  const ChatMessageSemantics({
    super.key,
    required this.label,
    required this.retryLabel,
    required this.retry,
    super.child,
  });

  /// The message as one sentence.
  final String label;

  /// What sending it again is called.
  final String retryLabel;

  /// Sends it again; null: not offered.
  final VoidCallback? retry;

  @override
  RenderChatMessageSemantics createRenderObject(BuildContext context) =>
      RenderChatMessageSemantics(
        label: label,
        retryLabel: retryLabel,
        retry: retry,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderChatMessageSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..retryLabel = retryLabel
      ..retry = retry
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of a [ChatMessageSemantics].
///
/// Nothing the message's builder draws is read, but for the button that
/// sends it again: that keeps its own node inside the message's, with its
/// name, its place and its focus. Where no button of the builder's calls
/// [retry], the node offers it itself: as an action, or on the web, which has
/// no such actions, as a button along the message's foot.
class RenderChatMessageSemantics extends RenderSemanticsProxy {
  /// The node saying [label], offering [retry].
  RenderChatMessageSemantics({
    required this._label,
    required this._retryLabel,
    required this._retry,
    required this._textDirection,
    RenderBox? child,
  }) : super(child);

  /// How tall the button along the foot is, on the web.
  static const double _footHeight = 24;

  /// The message as one sentence.
  String get label => _label;
  String _label;
  set label(String value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  /// What sending it again is called.
  String get retryLabel => _retryLabel;
  String _retryLabel;
  set retryLabel(String value) {
    if (value == _retryLabel) return;
    _retryLabel = value;
    markNeedsSemanticsUpdate();
  }

  /// Sends it again; null: not offered.
  VoidCallback? get retry => _retry;
  VoidCallback? _retry;
  set retry(VoidCallback? value) {
    if (value == _retry) return;
    _retry = value;
    markNeedsSemanticsUpdate();
  }

  @override
  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  @override
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  // The button along the foot, kept so its node keeps its id.
  SemanticsNode? _foot;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_retry != null) super.visitChildrenForSemantics(visitor);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true
      ..label = _label
      ..textDirection = _textDirection;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final retry = _retry;
    final kept = <SemanticsNode>[];
    var said = config;
    if (retry != null) {
      // Merged into a node round it (a MergeSemantics), the message has no
      // button of its own to hold.
      final merged = node.isMergedIntoParent;
      if (!merged) {
        kept.addAll(children.where((node) => _holds(node, _sends)));
        // A button that is no RawButton, or does more than call it (a tick
        // under the finger), is the one with its name.
        if (kept.isEmpty) {
          kept.addAll(children.where((node) => _holds(node, _isNamedRetry)));
        }
      }
      if (kept.isEmpty) {
        if (RawBrowserMenu.inBrowser && !merged) {
          kept.add(_footButton(node.rect, retry));
        } else {
          said = config.copy()
            ..customSemanticsActions = {
              CustomSemanticsAction(label: _retryLabel): retry,
            };
        }
      }
    }
    node.updateWith(config: said, childrenInInversePaintOrder: kept);
  }

  // Whether [node] is the button [test] looks for, or is drawn round it, as
  // a tap target's is.
  static bool _holds(SemanticsNode node, bool Function(SemanticsNode) test) {
    if (test(node)) return true;
    var holds = false;
    node.visitChildren((child) => !(holds = _holds(child, test)));
    return holds;
  }

  static bool _sends(SemanticsNode node) => node.isTagged(_retryTag);

  bool _isNamedRetry(SemanticsNode node) {
    final data = node.getSemanticsData();
    return data.label == _retryLabel && data.hasAction(SemanticsAction.tap);
  }

  SemanticsNode _footButton(Rect message, VoidCallback retry) {
    final height = message.height < _footHeight ? message.height : _footHeight;
    return (_foot ??= SemanticsNode(showOnScreen: showOnScreen))
      ..rect = Rect.fromLTRB(
        message.left,
        message.bottom - height,
        message.right,
        message.bottom,
      )
      ..updateWith(
        config: SemanticsConfiguration()
          ..isSemanticBoundary = true
          ..isButton = true
          ..isEnabled = true
          ..label = _retryLabel
          ..textDirection = _textDirection
          ..onTap = retry,
        childrenInInversePaintOrder: const [],
      );
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _foot = null;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', _label))
      ..add(StringProperty('retryLabel', _retryLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('retry', _retry));
  }
}
