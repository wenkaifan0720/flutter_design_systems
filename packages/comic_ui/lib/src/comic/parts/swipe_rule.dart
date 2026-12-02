import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Where a swipe's slide starts: inside it, a row's rule paints where the row
/// rests, so the rules of a list stay whole while a row slides under them.
///
/// `ComicSwipeActions` stands one round its strip; `ComicRuled` reads it.
class ComicSwipeRuleAnchor extends StatelessWidget {
  /// Holds [child]'s rules at rest.
  const ComicSwipeRuleAnchor({super.key, required this.child});

  /// The strip that slides.
  final Widget child;

  /// Whether a swipe holds the rules at [context].
  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SwipeRuleScope>() != null;

  @override
  Widget build(BuildContext context) =>
      _SwipeRuleBox(child: _SwipeRuleScope(child: child));
}

class _SwipeRuleScope extends InheritedWidget {
  const _SwipeRuleScope({required super.child});

  @override
  bool updateShouldNotify(_SwipeRuleScope oldWidget) => false;
}

class _SwipeRuleBox extends SingleChildRenderObjectWidget {
  const _SwipeRuleBox({required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderSwipeRule();
}

class _RenderSwipeRule extends RenderProxyBox {}

/// How far the swipe round [ruled] has slid it along: the translation of the
/// transform nearest the swipe's [ComicSwipeRuleAnchor] (the slide itself, not a
/// transform of the row's own), 0 outside one.
double comicSwipeSlideOf(RenderObject ruled) {
  var dx = 0.0;
  RenderObject child = ruled;
  var node = ruled.parent;
  while (node != null && node is! _RenderSwipeRule) {
    if (node is RenderTransform && child is RenderBox) {
      final m = Matrix4.identity();
      node.applyPaintTransform(child, m);
      dx = m.getTranslation().x;
    }
    child = node;
    node = node.parent;
  }
  return node == null ? 0 : dx;
}
