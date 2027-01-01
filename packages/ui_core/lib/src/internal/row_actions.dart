// What a control does besides its tap, on the control's own semantics node: a
// swipe row's actions, what a held row's menu does. The render object that has
// them, and the target a control's node holds to take them. And the name of a
// row that doesn't say it itself.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'control_inside.dart';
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

String _textOf(RenderParagraph node) =>
    node.text.toPlainText(includePlaceholders: false).trim();

/// Reads what is in it as a screen reader does.
mixin _Reads on RenderObject {
  SemanticsConfiguration _described(RenderObject node) {
    final config = SemanticsConfiguration();
    node.describeSemanticsConfiguration(config);
    return config;
  }

  // Whether a screen reader finds anything in [node].
  bool _isHeard(RenderObject node) {
    if (node is RenderParagraph) {
      if (_textOf(node).isNotEmpty) return true;
    } else if (node is! _Holder) {
      // A holder only passes on what is in it. Asked, it would ask back.
      final config = _described(node);
      if (config.label.trim().isNotEmpty ||
          config.isSemanticBoundary && config.hasBeenAnnotated) {
        return true;
      }
    }
    var heard = false;
    node.visitChildrenForSemantics((child) => heard = heard || _isHeard(child));
    return heard;
  }
}

/// What can be the one node of a control: the [RenderRowActions] and the
/// [RenderRowActionsTarget]s in it. The innermost one that is all of the
/// control has the actions of all those round it.
abstract class _Holder extends RenderSemanticsProxy with _Reads {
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

  Map<CustomSemanticsAction, VoidCallback> _actions;
  VoidCallback? _onLongPress;
  String? _onLongPressHint;

  /// Takes what can be done by name, what a long press does and what a screen
  /// reader says of that, and reads what is in it again.
  void update(
    Map<CustomSemanticsAction, VoidCallback> actions,
    VoidCallback? onLongPress,
    String? onLongPressHint,
  ) {
    _actions = actions;
    _onLongPress = onLongPress;
    _onLongPressHint = onLongPressHint;
    _changed();
  }

  // Whether [it] is all of the control in this: it fills more than half of it,
  // or a screen reader finds nothing beside it. Something smaller is on the
  // control.
  bool _isControl(_Holder it) {
    final way = <RenderObject>[it];
    while (way.last != this) {
      final node = way.last, above = node.parent;
      if (above == null) return false;
      // A screen reader has to find it.
      var found = false;
      above.visitChildrenForSemantics((child) => found |= child == node);
      if (!found) return false;
      way.add(above);
    }
    final all = _laid, own = it._laid;
    if (2 * own.width * own.height > all.width * all.height) return true;
    for (var i = 1; i < way.length; i++) {
      var beside = false;
      way[i].visitChildrenForSemantics((child) {
        beside = beside || child != way[i - 1] && _isHeard(child);
      });
      if (beside) return false;
    }
    return true;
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
      ..isMergingSemanticsOfDescendants = _chainDown(child).any(
        (node) =>
            node is RenderMergeSemantics &&
            (node is! RenderMergeSemanticsWhen || node.isMerging),
      );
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
  void updateRenderObject(
    BuildContext context,
    RenderRowActions renderObject,
  ) => renderObject.update(actions, onLongPress, onLongPressHint);
}

/// Says the name of a row that doesn't say it itself: one whose texts are all in
/// a button of their own, or that has other texts.
class RenderRowName extends RenderSemanticsProxy with _Reads {
  /// The row in [child], with its name.
  RenderRowName(this._name, this._direction, [super.child]);

  String _name;
  TextDirection _direction;

  /// Takes a new name, and reads the row again.
  void update(String name, TextDirection direction) {
    _name = name;
    _direction = direction;
    markNeedsSemanticsUpdate();
  }

  // Whether a text outside a button has the name. Those of a button are read
  // with the button.
  bool _says(RenderObject node, String name) {
    bool has(String text) => text.toLowerCase().contains(name);
    if (node is RenderRowActionsTarget) return false;
    if (node is RenderParagraph) {
      if (has(_textOf(node))) return true;
    } else {
      final config = _described(node);
      if (config.isSemanticBoundary && config.hasBeenAnnotated) return false;
      if (has(config.label)) return true;
    }
    var said = false;
    node.visitChildrenForSemantics(
      (child) => said = said || _says(child, name),
    );
    return said;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final name = _name.toLowerCase();
    final row = child;
    if (row != null && _says(row, name)) return;
    config
      ..label = _name
      ..textDirection = _direction;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', _name))
      ..add(EnumProperty<TextDirection>('textDirection', _direction));
  }
}

/// The widget of a [RenderRowName].
class RowName extends SingleChildRenderObjectWidget {
  /// The row in [child], called [name].
  const RowName({super.key, required this.name, super.child});

  /// The row's name.
  final String name;

  @override
  RenderRowName createRenderObject(BuildContext context) =>
      RenderRowName(name, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderRowName renderObject) =>
      renderObject.update(name, Directionality.of(context));
}
