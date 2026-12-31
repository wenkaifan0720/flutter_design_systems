// What a control does besides its tap, on the control's own semantics node: a
// swipe row's actions, what a held row's menu does. The render object that has
// them, and the target a control's node holds to take them.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// Marks the content of a [RowActions].
class RowActionsScope extends InheritedWidget {
  /// Marks [child].
  const RowActionsScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowActionsScope>() != null;

  @override
  bool updateShouldNotify(RowActionsScope oldWidget) => false;
}

/// [from] and what is below it, as long as each has a single child.
Iterable<RenderObject> _chainDown(RenderObject? from) sync* {
  var node = from;
  while (node != null) {
    yield node;
    node = node is RenderObjectWithChildMixin<RenderObject> ? node.child : null;
  }
}

/// What can be the one node of a control: the [RenderRowActions] and the
/// [RenderRowActionsTarget]s in it. The innermost one that is all of the
/// control has the actions of all those round it.
abstract class _Holder extends RenderSemanticsProxy {
  _Holder(super.child);

  RenderRowActions? _above;
  final _within = <_Holder>{};

  // As it was laid out last. What it says is asked for during layout too, when
  // the size of another box can't be read.
  Size _laid = Size.zero;

  RenderRowActions? _findAbove() {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderRowActions) return node;
      // It is on another control.
      if (node is RenderRowActionsTarget) return null;
    }
    return null;
  }

  void _changed() {
    markNeedsSemanticsUpdate();
    for (final holder in _within) {
      holder._changed();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _above = _findAbove();
    _above?._within.add(this);
    _above?.markNeedsSemanticsUpdate();
  }

  @override
  void detach() {
    _above?._within.remove(this);
    _above?.markNeedsSemanticsUpdate();
    _above = null;
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    if (size == _laid) return;
    _laid = size;
    _above?.markNeedsSemanticsUpdate();
    _changed();
  }

  // Those round it whose control it is, from the inside out.
  Iterable<RenderRowActions> get _round sync* {
    _Holder it = this;
    while (it._above != null && it._above!._isControl(it)) {
      yield it = it._above!;
    }
  }

  void _offer(
    SemanticsConfiguration config,
    Iterable<RenderRowActions> all, {
    bool longPress = true,
  }) {
    final actions = <CustomSemanticsAction, VoidCallback>{};
    for (final it in all) {
      for (final MapEntry(:key, :value) in it._actions.entries) {
        actions.putIfAbsent(key, () => value);
      }
      if (it._onLongPress case final press? when longPress) {
        longPress = false;
        config.onLongPress = press;
        if (it._onLongPressHint case final hint?) {
          config.hintOverrides = SemanticsHintOverrides(onLongPressHint: hint);
        }
      }
    }
    if (actions.isNotEmpty) config.customSemanticsActions = actions;
  }
}

/// More that a screen reader can do with what is in it: a swipe row's actions,
/// the menu of a held row. It offers them itself, unless the control in it does.
class RenderRowActions extends _Holder {
  /// Offers them for what is in [child].
  RenderRowActions({
    required this._actions,
    this._onLongPress,
    this._onLongPressHint,
    RenderBox? child,
  }) : super(child);

  /// What can be done, by name.
  Map<CustomSemanticsAction, VoidCallback> get actions => _actions;
  Map<CustomSemanticsAction, VoidCallback> _actions;
  set actions(Map<CustomSemanticsAction, VoidCallback> value) {
    if (mapEquals(value, _actions)) return;
    _actions = value;
    _changed();
  }

  /// What a long press does.
  VoidCallback? get onLongPress => _onLongPress;
  VoidCallback? _onLongPress;
  set onLongPress(VoidCallback? value) {
    if (value == _onLongPress) return;
    _onLongPress = value;
    _changed();
  }

  /// What a screen reader says that a long press does.
  String? get onLongPressHint => _onLongPressHint;
  String? _onLongPressHint;
  set onLongPressHint(String? value) {
    if (value == _onLongPressHint) return;
    _onLongPressHint = value;
    _changed();
  }

  // Whether [it] is all of the control in this: it fills at least half of it,
  // or nothing stands beside it. Something smaller is on the control.
  bool _isControl(_Holder it) {
    final all = _laid, own = it._laid;
    final large = 2 * own.width * own.height >= all.width * all.height;
    var alone = true;
    RenderObject node = it;
    while (node != this) {
      final above = node.parent;
      if (above == null) return false;
      // A screen reader has to find it.
      var heard = false;
      above.visitChildrenForSemantics((child) => heard |= child == node);
      if (!heard) return false;
      alone &= above is RenderObjectWithChildMixin<RenderObject>;
      node = above;
    }
    return large || alone;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_within.any(_isControl)) return;
    final all = [this, ..._round];
    if (all.every((it) => it._actions.isEmpty && it._onLongPress == null)) {
      return;
    }
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = _chainDown(child)
          .any((node) => node is RenderMergeSemantics);
    _offer(config, all);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<String>('actions', [
        for (final a in _actions.keys) a.label ?? '',
      ]),
    );
  }
}

/// Offers the actions of the [RenderRowActions] round it, on the node of the
/// control it is in, if that is the control of those.
class RenderRowActionsTarget extends _Holder {
  /// A target round [child].
  RenderRowActionsTarget({this._longPress = true, RenderBox? child})
    : super(child);

  /// Whether it takes a long press too. Not so if the control has its own.
  bool get longPress => _longPress;
  bool _longPress;
  set longPress(bool value) {
    if (value == _longPress) return;
    _longPress = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    _offer(config, _round, longPress: _longPress);
  }
}

/// The widget of a [RenderRowActionsTarget].
class RowActionsTarget extends SingleChildRenderObjectWidget {
  /// A target round [child].
  const RowActionsTarget({super.key, this.longPress = true, super.child});

  /// Whether it takes a long press too. Not so if the control has its own.
  final bool longPress;

  @override
  RenderRowActionsTarget createRenderObject(BuildContext context) =>
      RenderRowActionsTarget(longPress: longPress);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRowActionsTarget renderObject,
  ) {
    renderObject.longPress = longPress;
  }
}

/// The widget of a [RenderRowActions], with the [RowActionsScope] of what is in
/// it.
class RowActions extends SingleChildRenderObjectWidget {
  /// Offers [actions] and [onLongPress] for the control in [child].
  RowActions({
    super.key,
    required this.actions,
    this.onLongPress,
    this.onLongPressHint,
    required Widget child,
  }) : super(child: RowActionsScope(child: child));

  /// What can be done, by name.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// What a screen reader says that a long press does.
  final String? onLongPressHint;

  @override
  RenderRowActions createRenderObject(BuildContext context) => RenderRowActions(
    actions: actions,
    onLongPress: onLongPress,
    onLongPressHint: onLongPressHint,
  );

  @override
  void updateRenderObject(BuildContext context, RenderRowActions renderObject) {
    renderObject
      ..actions = actions
      ..onLongPress = onLongPress
      ..onLongPressHint = onLongPressHint;
  }
}
