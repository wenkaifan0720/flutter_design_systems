/// The places of a schedule that take the focus, of which Tab reaches one.
/// Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Which places there are, and which of them Tab reaches.
class ScheduleFocus {
  final Map<Object, _ScheduleStopState> _there = {};

  Object? _current;

  /// The place that Tab reaches, the one that had the focus last.
  Object? get current => _current;
  set current(Object? id) {
    if (id == _current) return;
    _current = id;
    for (final stop in _there.values) {
      stop._update();
    }
  }

  /// Called when a place gets the focus.
  ValueChanged<Object>? onFocus;

  /// Called when the place with the focus is gone.
  VoidCallback? onLost;

  /// Whether the place [id] is built.
  bool has(Object id) => _there.containsKey(id);

  /// The first place that is built and for which [isIt]; null for none.
  Object? firstWhere(bool Function(Object id) isIt) =>
      _there.keys.where(isIt).firstOrNull;

  /// The place with the focus, or null.
  Object? get focused {
    for (final MapEntry(:key, :value) in _there.entries) {
      if (value._node.hasFocus) return key;
    }
    return null;
  }

  /// Focuses [id], and scrolls it into view if it [scrolls].
  void focus(Object id, {bool scrolls = true}) {
    final stop = _there[id];
    if (stop == null) return;
    current = id;
    stop._node.requestFocus();
    if (scrolls) stop.context.findRenderObject()?.showOnScreen();
  }
}

/// A place of a schedule that takes the focus.
class ScheduleStop extends StatefulWidget {
  /// The place [id] of [places], built with its node.
  const ScheduleStop({
    required super.key,
    required this.places,
    required this.id,
    required this.isShown,
    this.isReached,
    required this.builder,
  });

  /// All places.
  final ScheduleFocus places;

  /// Which one it is.
  final Object id;

  /// Whether it is on the page shown, and not on the one that comes.
  final bool isShown;

  /// Whether Tab reaches it beside the current one, such as the events of the
  /// day with the focus.
  final bool Function(Object? current)? isReached;

  /// Builds it with its focus node.
  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<ScheduleStop> createState() => _ScheduleStopState();
}

class _ScheduleStopState extends State<ScheduleStop> {
  final FocusNode _node = FocusNode(debugLabel: 'ScheduleStop');

  @override
  void initState() {
    super.initState();
    _node.addListener(_moved);
    _enter();
  }

  @override
  void didUpdateWidget(ScheduleStop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id || oldWidget.isShown != widget.isShown) {
      _leave(oldWidget);
      _enter();
    } else {
      _update();
    }
  }

  void _enter() {
    if (widget.isShown) widget.places._there[widget.id] = this;
    _update();
  }

  void _leave(ScheduleStop old) {
    if (old.places._there[old.id] == this) old.places._there.remove(old.id);
  }

  void _update() {
    final current = widget.places.current;
    _node
      ..canRequestFocus = widget.isShown
      ..skipTraversal =
          widget.id != current && !(widget.isReached?.call(current) ?? false);
  }

  // Which place Tab reaches can't change while the focus changes.
  void _moved() => scheduleMicrotask(() {
    if (mounted && _node.hasPrimaryFocus) {
      widget.places.onFocus?.call(widget.id);
    }
  });

  @override
  void dispose() {
    final hadFocus = _node.hasFocus;
    _leave(widget);
    _node
      ..removeListener(_moved)
      ..dispose();
    if (hadFocus) widget.places.onLost?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);
}
