/// What a screen reader knows a dialog, a sheet or a popover by. Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'desktop_semantics.dart';

/// The node round what opens over a page: a scope of its own, with a name.
///
/// Without a [label] the name is its first heading, or else [fallbackLabel]. A
/// [PageTitle] is left to say it alone. On a desktop the keyboard stands on the
/// node while nothing in the [FocusScope] round it has the focus: these systems
/// read what has the focus.
class PageNode extends StatefulWidget {
  /// The node round [child].
  const PageNode({
    super.key,
    this.label,
    this.fallbackLabel,
    this.role,
    this.onDismiss,
    this.takesFocus = true,
    required this.child,
  });

  /// The name.
  final String? label;

  /// The name where [child] has no heading.
  final String? fallbackLabel;

  /// What the node is, such as a dialog.
  final SemanticsRole? role;

  /// Closes it, for a screen reader.
  final VoidCallback? onDismiss;

  /// Whether the keyboard stands on the node on a desktop.
  final bool takesFocus;

  /// What opened.
  final Widget child;

  /// Whether what is on the route of [context] has a node already.
  static bool isRound(BuildContext context) {
    final route = ModalRoute.of(context);
    return route != null &&
        context.dependOnInheritedWidgetOfExactType<_Round>()?.route == route;
  }

  @override
  State<PageNode> createState() => _PageNodeState();
}

class _PageNodeState extends State<PageNode> {
  Animation<double>? _opening;
  // Whether it has come in: until then its heading may be out of sight.
  bool _hasOpened = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final opening = ModalRoute.of(context)?.animation;
    if (opening == _opening) return;
    _opening?.removeStatusListener(_statusChanged);
    _opening = opening?..addStatusListener(_statusChanged);
    _hasOpened = switch (opening?.status) {
      null || AnimationStatus.completed || AnimationStatus.reverse => true,
      AnimationStatus.dismissed || AnimationStatus.forward => false,
    };
  }

  @override
  void dispose() {
    _opening?.removeStatusListener(_statusChanged);
    super.dispose();
  }

  // The same one in each build, as another one would have the node told anew.
  void _dismiss() => widget.onDismiss?.call();

  void _statusChanged(AnimationStatus status) {
    if (_hasOpened || !status.isCompleted) return;
    // After this frame, which may be the first with the heading.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _hasOpened = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = _Round(route: ModalRoute.of(context), child: widget.child);
    Widget node(bool hasFocus) => _PageSemantics(
      hasFocus: hasFocus,
      hasOpened: _hasOpened,
      fallbackLabel: widget.fallbackLabel,
      label: widget.label,
      role: widget.role,
      onDismiss: widget.onDismiss == null ? null : _dismiss,
      textDirection: Directionality.of(context),
      child: page,
    );
    if (!widget.takesFocus || !RawDesktopSemantics.isHere) return node(false);
    final scope = FocusScope.of(context);
    return ListenableBuilder(
      listenable: scope,
      builder: (context, _) => node(scope.hasPrimaryFocus),
    );
  }
}

class _Round extends InheritedWidget {
  const _Round({required this.route, required super.child});

  final ModalRoute<Object?>? route;

  @override
  bool updateShouldNotify(_Round old) => route != old.route;
}

class _PageSemantics extends Semantics {
  _PageSemantics({
    required this.hasFocus,
    required this.hasOpened,
    required this.fallbackLabel,
    super.label,
    super.role,
    super.onDismiss,
    super.textDirection,
    super.child,
  }) : super(container: true, scopesRoute: true, explicitChildNodes: true);

  final bool hasFocus;
  final bool hasOpened;
  final String? fallbackLabel;

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) =>
      _RenderPage(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPage renderObject,
  ) {
    if (_says(renderObject._page)) return;
    renderObject._page = this;
    super.updateRenderObject(context, renderObject);
  }

  // Whether [other] says the same.
  bool _says(_PageSemantics other) =>
      hasFocus == other.hasFocus &&
      hasOpened == other.hasOpened &&
      fallbackLabel == other.fallbackLabel &&
      properties.label == other.properties.label &&
      properties.role == other.properties.role &&
      properties.onDismiss == other.properties.onDismiss &&
      properties.textDirection == other.properties.textDirection;
}

class _RenderPage extends RenderSemanticsAnnotations {
  _RenderPage(this._page)
    : super(
        properties: _page.properties,
        container: _page.container,
        explicitChildNodes: _page.explicitChildNodes,
        textDirection: _page.properties.textDirection,
      );

  _PageSemantics _page;

  // What gave the node its [_name], and the owner that tells of its changes.
  RenderObject? _heading;
  String? _name;
  SemanticsOwner? _owner;

  // Here, as what is on the page has its size by now. The other methods that
  // describe a node are also called while a page is built.
  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    _heading = null;
    _name = _page.properties.label ?? _findName();
    _follow(_heading == null ? null : owner?.semanticsOwner);
    if (_name case final name? when name.isNotEmpty) {
      config = config.copy()
        ..namesRoute = true
        ..label = name;
      if (_page.hasFocus &&
          config.accessibilityFocusBlockType ==
              AccessibilityFocusBlockType.none) {
        config.isFocused = true;
      }
    }
    super.assembleSemanticsNode(node, config, children);
  }

  // A heading with a node of its own, such as in a list, changes without this
  // one being assembled again.
  void _follow(SemanticsOwner? owner) {
    if (owner == _owner) return;
    _owner?.removeListener(_changed);
    _owner = owner?..addListener(_changed);
  }

  void _changed() {
    final heading = _heading;
    if (heading == null || heading.attached && _nameOf(heading) == _name) {
      return;
    }
    _heading = null;
    // Nothing may change while the nodes are sent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) markNeedsSemanticsUpdate();
    });
  }

  @override
  void detach() {
    _follow(null);
    super.detach();
  }

  // What the first title or heading on the page says, or null where that names
  // the page itself.
  String? _findName() {
    String? name;
    var namesItself = false;
    void visit(RenderObject child) {
      if (namesItself || name != null) return;
      name = _nameOf(child);
      if (name == null) return _visit(child, visit);
      _heading = child;
      // Where the keyboard stands on the page, that says the name too.
      namesItself =
          child is _RenderPageTitle ||
          child is RenderSemanticsAnnotations &&
              (child.properties.namesRoute ?? false) &&
              !_page.hasFocus;
    }

    _visit(this, visit);
    if (namesItself) {
      _heading = null;
      return null;
    }
    return name ?? (_page.hasOpened ? _page.fallbackLabel : null);
  }

  // The name that [it] gives a page; null for what is no title or heading.
  static String? _nameOf(RenderObject it) {
    if (it is RenderPageName) return it.name;
    if (it is! RenderSemanticsAnnotations) return null;
    final SemanticsProperties(:header, :label, :namesRoute, :scopesRoute) =
        it.properties;
    final isTitle = namesRoute ?? false;
    if (isTitle && label != null) return label;
    if (!(header ?? false) && (!isTitle || (scopesRoute ?? false))) return null;
    final words = _wordsOf(it);
    return words.isEmpty ? null : words;
  }

  // The words a screen reader reads of [heading].
  static String _wordsOf(RenderObject heading) {
    final words = <String>[];
    void visit(RenderObject child) {
      if (child is RenderSemanticsAnnotations) {
        final label =
            child.properties.label ?? child.properties.attributedLabel?.string;
        if (label != null && label.isNotEmpty) words.add(label);
        if (child.excludeSemantics) return;
      }
      if (child is RenderParagraph) {
        final text = child.text.toPlainText(includePlaceholders: false).trim();
        if (text.isNotEmpty) words.add(text);
      }
      _visit(child, visit);
    }

    visit(heading);
    return words.join(' ');
  }

  // What a screen reader has under [parent], also what is still to fade in.
  static void _visit(RenderObject parent, RenderObjectVisitor visitor) =>
      parent is RenderOpacity || parent is RenderAnimatedOpacityMixin
      ? parent.visitChildren(visitor)
      : parent.visitChildrenForSemantics(visitor);
}

/// Gives the [PageNode] round it its [name].
class PageName extends SingleChildRenderObjectWidget {
  /// The [name] of the page with [child].
  const PageName({super.key, required this.name, super.child});

  /// The name; null where the first heading is it.
  final String? name;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderPageName(name);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderPageName renderObject,
  ) => renderObject.name = name;
}

/// What draws a [PageName].
class RenderPageName extends RenderProxyBox {
  /// Gives the page [name].
  RenderPageName(this._name);

  /// The name; null where the first heading is it.
  String? get name => _name;
  String? _name;
  set name(String? value) {
    if (value == _name) return;
    _name = value;
    var page = parent;
    while (page != null && page is! _RenderPage) {
      page = page.parent;
    }
    page?.markNeedsSemanticsUpdate();
  }
}

/// A title that names its page itself, such as that of an alert.
class PageTitle extends Semantics {
  /// The title.
  PageTitle({
    super.key,
    super.container,
    super.header,
    super.headingLevel,
    super.namesRoute,
    super.label,
    super.focusable,
    super.focused,
    super.child,
  });

  @override
  RenderSemanticsAnnotations createRenderObject(BuildContext context) {
    final it = _RenderPageTitle(properties);
    updateRenderObject(context, it);
    return it;
  }
}

class _RenderPageTitle extends RenderSemanticsAnnotations {
  _RenderPageTitle(SemanticsProperties properties)
    : super(properties: properties, textDirection: TextDirection.ltr);
}
