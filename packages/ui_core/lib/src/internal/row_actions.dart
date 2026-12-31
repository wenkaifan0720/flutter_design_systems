// What a screen reader gets of a row in a list: its name and what else it does,
// on the row's own node.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// Marks the content of a row with actions.
class RowActionsScope extends InheritedWidget {
  /// Marks [child].
  const RowActionsScope({super.key, required super.child});

  /// Whether [context] is in a row with actions.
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

/// What the content of a row says to a screen reader.
class _RowContent {
  /// The buttons that can take the row's actions.
  final List<RenderRowActionsTarget> buttons = [];

  /// The texts outside a button, which belong to the row itself.
  final List<String> texts = [];

  /// Whether something else in it is read by itself.
  bool others = false;

  /// The button that is all there is in the row; null when there is more.
  RenderRowActionsTarget? get only =>
      buttons.length == 1 && texts.isEmpty && !others ? buttons.single : null;
}

/// Reads rows with the semantics each render object describes.
mixin _ReadsRows on RenderObject {
  _RowContent _read(RenderObject? row) {
    final content = _RowContent();
    void visit(RenderObject node) {
      if (node is RenderRowActionsTarget) {
        content.buttons.add(node);
        return;
      }
      if (node is RenderRowActions) {
        if (node._isRead) {
          content.others = true;
        } else {
          node.visitChildrenForSemantics(visit);
        }
        return;
      }
      if (node is RenderParagraph) {
        final text = node.text.toPlainText(includePlaceholders: false).trim();
        if (text.isNotEmpty) content.texts.add(text);
        node.visitChildrenForSemantics(visit);
        return;
      }
      final config = SemanticsConfiguration();
      node.describeSemanticsConfiguration(config);
      final label = config.label.trim();
      if (config.isSemanticBoundary && config.hasBeenAnnotated) {
        final button = _chainDown(node).whereType<RenderRowActionsTarget>();
        if (button.isNotEmpty) {
          content.buttons.add(button.first);
          return;
        }
        content.others = true;
        return;
      }
      if (label.isNotEmpty) content.texts.add(label);
      node.visitChildrenForSemantics(visit);
    }

    if (row != null) visit(row);
    return content;
  }
}

/// What can be the one node of a row: the [RenderRowActions] and the
/// [RenderRowActionsTarget]s in it. The innermost one that is all of the row has
/// the actions of all those round it.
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

  // Those round it that it is all of, from the inside out.
  Iterable<RenderRowActions> get _round sync* {
    _Holder it = this;
    while (it._above != null && it._above!._isAll(it)) {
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

/// The semantics of a row with actions: those of a swipe, the menu of a held row.
/// It offers them itself, unless a button that is all of the row does.
class RenderRowActions extends _Holder with _ReadsRows {
  /// A row round [child].
  RenderRowActions({
    required this._actions,
    this._onLongPress,
    this._onLongPressHint,
    RenderBox? child,
  }) : super(child);

  Map<CustomSemanticsAction, VoidCallback> _actions;
  VoidCallback? _onLongPress;
  String? _onLongPressHint;

  /// Takes what the row does now, and reads the row again.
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

  // Whether it is read by itself: no button in it is all of it.
  bool get _isRead =>
      (_actions.isNotEmpty || _onLongPress != null) && !_within.any(_isAll);

  // Whether [it] is all of this row: it fills at least half of it, or nothing is
  // read beside it. Something smaller is on the row.
  bool _isAll(_Holder it) {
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
    if (large || alone) return true;
    for (RenderObject? n = _read(child).only; n != null; n = n.parent) {
      if (n == it) return true;
      if (n == this) break;
    }
    return false;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_within.any(_isAll)) return;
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

/// A button in a row, or the row's own node. It offers the row's actions when it
/// is all of the row.
class RenderRowActionsTarget extends _Holder {
  /// A target round [child].
  RenderRowActionsTarget({this._longPress = true, RenderBox? child})
    : super(child);

  /// Whether it takes a long press too. Not so if the button has its own.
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

  /// Whether it takes a long press too. Not so if the button has its own.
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
  /// A row round [child], with [actions] and [onLongPress].
  RowActions({
    super.key,
    required this.actions,
    this.onLongPress,
    this.onLongPressHint,
    required Widget child,
  }) : super(child: RowActionsScope(child: child));

  /// The actions of the row.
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
    renderObject.update(actions, onLongPress, onLongPressHint);
  }
}

/// Says the name of a row that doesn't say it itself: one whose texts are all in
/// a button of their own, or that has other texts.
class RenderRowName extends RenderSemanticsProxy with _ReadsRows {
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

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final name = _name.toLowerCase();
    final said = _read(child).texts.any((t) => t.toLowerCase().contains(name));
    if (said) return;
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
