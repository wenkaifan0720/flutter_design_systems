/// The node of a menu for a screen reader in a browser, and what tells the
/// items in it that they are in one. Inside ui_core; not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'web_semantics.dart';

/// Tells the controls in it whether they are items of a menu, and counts those
/// that asked.
class MenuScope extends InheritedWidget {
  /// Tells the controls in [child] that they are the items of a menu.
  const MenuScope._(this._items, {required super.child});

  /// Tells the controls in [child] that they are no items, whatever is round
  /// it.
  const MenuScope.none({super.key, required super.child}) : _items = null;

  final _MenuItems? _items;

  /// Whether [context] is in a menu. The menu counts it as an item from then on.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MenuScope>()?._items != null;

  /// Whether a menu is round [context], without being counted.
  static bool isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MenuScope>()?._items != null;

  @override
  InheritedElement createElement() => _MenuScopeElement(this);

  @override
  bool updateShouldNotify(MenuScope oldWidget) => _items != oldWidget._items;
}

class _MenuScopeElement extends InheritedElement {
  _MenuScopeElement(MenuScope super.widget);

  _MenuItems? get _items => (widget as MenuScope)._items;

  @override
  void setDependencies(Element dependent, Object? value) {
    super.setDependencies(dependent, value);
    _items?.add(dependent);
  }

  @override
  void removeDependent(Element dependent) {
    super.removeDependent(dependent);
    _items?.remove(dependent);
  }
}

// The items of one menu, which hears of the first and of the last. Its node has
// no role while there is none: Flutter refuses an empty menu in a debug build,
// and a screen reader would find nothing in it.
class _MenuItems {
  final Set<Element> _all = {};

  VoidCallback? onChanged;

  bool get isEmpty => _all.isEmpty;

  void add(Element item) {
    if (_all.add(item) && _all.length == 1) onChanged?.call();
  }

  void remove(Element item) {
    if (_all.remove(item) && _all.isEmpty) onChanged?.call();
  }
}

/// The node of a menu, or with [isBar] of a menu bar, with the [label] as its
/// name. Without an item in it, it is a group with that name.
class MenuNode extends StatefulWidget {
  /// The node round [child].
  const MenuNode({
    super.key,
    this.label,
    this.isBar = false,
    required this.child,
  });

  /// The name.
  final String? label;

  /// Whether it is a menu bar.
  final bool isBar;

  /// What is in the menu.
  final Widget child;

  @override
  State<MenuNode> createState() => _MenuNodeState();
}

class _MenuNodeState extends State<MenuNode> {
  final _MenuItems _items = _MenuItems();

  @override
  Widget build(BuildContext context) {
    // Its items are checked on the page, where a click is mended.
    RawWebSemantics.ensure();
    return _MenuBox(
      items: _items,
      label: widget.label,
      isBar: widget.isBar,
      textDirection: Directionality.of(context),
      child: MenuScope._(_items, child: widget.child),
    );
  }
}

class _MenuBox extends SingleChildRenderObjectWidget {
  const _MenuBox({
    required this.items,
    required this.label,
    required this.isBar,
    required this.textDirection,
    required super.child,
  });

  final _MenuItems items;

  final String? label;

  final bool isBar;

  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMenuBox(items, label, isBar, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderMenuBox renderObject) =>
      renderObject.update(label, isBar, textDirection);
}

class _RenderMenuBox extends RenderProxyBox {
  _RenderMenuBox(this._items, this._label, this._isBar, this._textDirection) {
    _items.onChanged = markNeedsSemanticsUpdate;
  }

  final _MenuItems _items;

  String? _label;

  bool _isBar;

  TextDirection _textDirection;

  void update(String? label, bool isBar, TextDirection textDirection) {
    if (label == _label && isBar == _isBar && textDirection == _textDirection) {
      return;
    }
    _label = label;
    _isBar = isBar;
    _textDirection = textDirection;
    markNeedsSemanticsUpdate();
  }

  @override
  void dispose() {
    _items.onChanged = null;
    super.dispose();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
    if (_label case final label?) {
      config
        ..label = label
        ..textDirection = _textDirection;
    }
  }

  // What is found in it decides, not what is built: rows that fade in are not
  // there for a screen reader in the first frame.
  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) => super.assembleSemanticsNode(
    node,
    !_items.isEmpty && children.any(_hasItem)
        ? (config.copy()
            ..role = _isBar ? SemanticsRole.menuBar : SemanticsRole.menu)
        : config,
    children,
  );

  static bool _hasItem(SemanticsNode node) {
    switch (node.role) {
      case SemanticsRole.menuItem ||
          SemanticsRole.menuItemCheckbox ||
          SemanticsRole.menuItemRadio:
        return true;
      case SemanticsRole.menu || SemanticsRole.menuBar:
        return false;
      case _:
        var found = false;
        node.visitChildren((child) {
          found = _hasItem(child);
          return !found;
        });
        return found;
    }
  }
}
