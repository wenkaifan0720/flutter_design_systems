// What a screen reader gets of a row in a list: its name and its actions, on
// the row's own node.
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

/// The semantics of a row with actions. It offers the [actions] itself, unless
/// all there is in the row is a button, which offers them then.
class RenderRowActions extends RenderSemanticsProxy with _ReadsRows {
  /// A row round [child], with [actions].
  RenderRowActions({required this._actions, RenderBox? child}) : super(child);

  /// The actions of the row.
  Map<CustomSemanticsAction, VoidCallback> get actions => _actions;
  Map<CustomSemanticsAction, VoidCallback> _actions;

  /// Takes new [actions], and reads the row again.
  void update(Map<CustomSemanticsAction, VoidCallback> actions) {
    _actions = actions;
    markNeedsSemanticsUpdate();
    for (final button in _buttons) {
      button.markNeedsSemanticsUpdate();
    }
  }

  final Set<RenderRowActionsTarget> _buttons = {};

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_actions.isEmpty || _read(child).only != null) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = _chainDown(child)
          .any((n) => n is RenderMergeSemantics)
      ..customSemanticsActions = _actions;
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

/// A button in a row. It offers the row's actions when it is all there is in
/// the row.
class RenderRowActionsTarget extends RenderSemanticsProxy {
  /// A target round [child].
  RenderRowActionsTarget([super.child]);

  RenderRowActions? _row;

  RenderRowActions? _findRow() {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderRowActions) return node;
      if (node is RenderRowActionsTarget) return null;
    }
    return null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _row = _findRow()
      ?.._buttons.add(this)
      ..markNeedsSemanticsUpdate();
  }

  @override
  void detach() {
    final row = _row;
    if (row != null && row._buttons.remove(this) && row.attached) {
      row.markNeedsSemanticsUpdate();
    }
    _row = null;
    super.detach();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final row = _row;
    if (row == null || row.actions.isEmpty) return;
    if (row._read(row.child).only != this) return;
    config.customSemanticsActions = row.actions;
  }
}

/// The widget of a [RenderRowActionsTarget].
class RowActionsTarget extends SingleChildRenderObjectWidget {
  /// A target round [child].
  const RowActionsTarget({super.key, super.child});

  @override
  RenderRowActionsTarget createRenderObject(BuildContext context) =>
      RenderRowActionsTarget();
}

/// The widget of a [RenderRowActions].
class RowActions extends SingleChildRenderObjectWidget {
  /// A row round [child], with [actions].
  const RowActions({super.key, required this.actions, super.child});

  /// The actions of the row.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  @override
  RenderRowActions createRenderObject(BuildContext context) =>
      RenderRowActions(actions: actions);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRowActions renderObject,
  ) => renderObject.update(actions);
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
