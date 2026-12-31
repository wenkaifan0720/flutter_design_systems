import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Builds [child] a step later than what is around it: as it is laid out for the first time, still in the same frame.
///
/// Flutter builds a page in one go, every widget from within the one around it. While an app starts, a browser on an iPhone has room for about
/// 1,050 calls within each other, as its WebAssembly isn't compiled yet, and 270 widgets take that many. With one more the frame is lost halfway,
/// without an error an app could catch, and the page stays as it was: empty. What the layout builds begins near the top again, as the rows of a
/// list do.
///
/// Afterwards it is as if it weren't there: what is under it is rebuilt like all else.
///
/// It has no size before it is laid out. So it belongs round what fills a page, which nobody asks how large it would like to be.
class Staged extends RenderObjectWidget {
  const Staged._(this.child);

  /// [child] in a stage of its own, in a browser; elsewhere [child] alone, as there is room enough.
  static Widget of(Widget child) => everywhere ? Staged._(child) : child;

  /// Whether it is used. A test may say so.
  @visibleForTesting
  static bool everywhere = kIsWeb;

  /// What is built later.
  final Widget child;

  @override
  RenderObjectElement createElement() => _StagedElement(this);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStaged();
}

class _RenderStaged extends RenderProxyBox {
  // Until it has been built.
  VoidCallback? _build;

  @override
  void performLayout() {
    if (_build case final build?) {
      _build = null;
      invokeLayoutCallback<BoxConstraints>((_) => build());
    }
    super.performLayout();
  }
}

class _StagedElement extends RenderObjectElement {
  _StagedElement(Staged super.widget);

  Element? _child;
  bool _built = false;

  @override
  _RenderStaged get renderObject => super.renderObject as _RenderStaged;

  Widget get _wanted => (widget as Staged).child;

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    renderObject._build = () => owner!.buildScope(this, () {
      _built = true;
      _child = updateChild(_child, _wanted, null);
    });
  }

  @override
  void update(Staged newWidget) {
    super.update(newWidget);
    if (_built) _child = updateChild(_child, _wanted, null);
  }

  @override
  void unmount() {
    renderObject._build = null;
    super.unmount();
  }

  @override
  void visitChildren(ElementVisitor visitor) {
    if (_child case final child?) visitor(child);
  }

  @override
  void forgetChild(Element child) {
    _child = null;
    super.forgetChild(child);
  }

  @override
  void insertRenderObjectChild(RenderBox child, Object? slot) =>
      renderObject.child = child;

  @override
  void moveRenderObjectChild(RenderObject child, Object? old, Object? slot) {}

  @override
  void removeRenderObjectChild(RenderObject child, Object? slot) =>
      renderObject.child = null;
}
