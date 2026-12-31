/// Choosing the rows of a list with the arrow keys, letters and clicks.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/double_click.dart';
import 'internal/extend_range.dart';
import 'roving_focus.dart';
import 'type_to_find.dart' show RawTypedLetters;

/// Lets the user choose rows of a list with the keyboard and the mouse, as in
/// the lists of a desktop.
///
/// Put each row in a [RawListSelectionItem]. Tab reaches the list once, at the
/// row that is chosen. Up and Down choose the row above or below and bring it
/// into view, also in a list that builds its rows as they come into view. A
/// typed letter goes to a row that starts with it ([labelOf]). With
/// [arrowsSelect] off these keys, Home and End only move, and Space or Enter
/// chooses.
///
/// With [multiple], Shift and an arrow or a click chooses all rows from the
/// first one to there; Cmd and a click, on Windows and Linux Ctrl, adds a row
/// or takes it away; Cmd+A or Ctrl+A chooses all.
///
/// On macOS and iOS Option with an arrow goes to the first or the last row, and
/// Home and End scroll without choosing.
///
/// ```dart
/// RawListSelection<String>(
///   values: const ['Lima', 'Lisbon', 'Oslo'],
///   selected: const {'Lima'},
///   onChanged: (cities) {},
///   labelOf: (city) => city,
///   child: ListView(
///     children: [
///       for (final city in ['Lima', 'Lisbon', 'Oslo'])
///         RawListSelectionItem<String>(
///           value: city,
///           builder: (context, row) => RawButton(
///             focusNode: row.focusNode,
///             onPressed: row.press,
///             builder: (context, states, _) => Text(city),
///           ),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawListSelection<T extends Object> extends StatefulWidget {
  /// Chooses among [values], the rows of [child].
  const RawListSelection({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.multiple = false,
    this.arrowsSelect = true,
    this.labelOf,
    this.onActivate,
    required this.child,
  });

  /// The rows that can be chosen, from top to bottom, also those that aren't
  /// built yet.
  final List<T> values;

  /// The rows that are chosen.
  final Set<T> selected;

  /// Called with the rows chosen by a key or a click; null when nothing can be
  /// chosen.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether several rows can be chosen.
  final bool multiple;

  /// Whether the arrow keys and letters choose the row that they go to. When
  /// false they only move the focus there, and Space or Enter chooses the row.
  /// With [multiple] Space then adds the row or takes it away.
  ///
  /// Turn it off when it takes time or can't be undone to choose a row.
  final bool arrowsSelect;

  /// The text by which a typed letter finds a row; null when letters do
  /// nothing.
  final String Function(T value)? labelOf;

  /// Called with the row to open: by Enter, and by a double click.
  final ValueChanged<T>? onActivate;

  /// The list, with a [RawListSelectionItem] for each row.
  final Widget child;

  @override
  State<RawListSelection<T>> createState() => _RawListSelectionState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(
        FlagProperty(
          'arrowsSelect',
          value: arrowsSelect,
          ifFalse: 'the arrow keys only move',
        ),
      )
      ..add(
        FlagProperty(
          'onChanged',
          value: onChanged == null,
          ifTrue: 'nothing can be chosen',
        ),
      )
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('onActivate', onActivate));
  }
}

class _RawListSelectionState<T extends Object>
    extends State<RawListSelection<T>> {
  final Map<T, _RawListSelectionItemState<T>> _rows = {};
  final RawTypedLetters _letters = RawTypedLetters();
  // Where a range starts, and where it ends now.
  T? _anchor, _lead;
  // The row that the focus goes to once it is built.
  T? _wanted;
  final DoubleClick _clicks = DoubleClick();
  // Whether a row was chosen and nothing else was pressed since.
  bool _chose = false, _hears = false;
  // Has the focus on the way to a row that isn't built yet. The row it comes
  // from isn't chosen any more, so it must not show the focus or scroll back.
  final FocusNode _between = FocusNode(
    debugLabel: 'RawListSelection',
    skipTraversal: true,
  );

  @override
  void didUpdateWidget(RawListSelection<T> old) {
    super.didUpdateWidget(old);
    // The app has chosen something else.
    if (_lead case final lead? when !widget.selected.contains(lead)) {
      _anchor = _lead = null;
    }
  }

  @override
  void dispose() {
    _hear(false);
    _letters.dispose();
    _between.dispose();
    _clicks.cancel();
    super.dispose();
  }

  // The row the keys go on from: the last one a key or a click went to, else
  // the first that is chosen.
  T? get _current {
    if (_lead case final lead? when widget.selected.contains(lead)) return lead;
    for (final value in widget.values) {
      if (widget.selected.contains(value)) return value;
    }
    return null;
  }

  // The row that a key goes on from.
  T? get _at {
    if (widget.arrowsSelect) return _current;
    if (_wanted case final wanted?) return wanted;
    final focused = FocusManager.instance.primaryFocus;
    for (final MapEntry(key: value, value: row) in _rows.entries) {
      if (row._node == focused) return value;
    }
    return _current;
  }

  void _add(_RawListSelectionItemState<T> row) {
    _rows[row.widget.value] = row;
    if (row.widget.value == _wanted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (row.mounted && row.widget.value == _wanted) _focus(row);
      });
    }
  }

  void _remove(_RawListSelectionItemState<T> row, T value) {
    if (_rows[value] == row) _rows.remove(value);
  }

  void _choose(Set<T> selected, {required T lead, T? anchor}) {
    _anchor = anchor ?? lead;
    _lead = lead;
    if (!setEquals(selected, widget.selected)) {
      _chose = true;
      widget.onChanged?.call(selected);
    }
  }

  void _hear(bool on) {
    if (on == _hears) return;
    _hears = on;
    final router = GestureBinding.instance.pointerRouter;
    on ? router.addGlobalRoute(_pointer) : router.removeGlobalRoute(_pointer);
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _chose = false;
  }

  // The page of the row that was chosen may have a navigator of its own, whose
  // first route takes the focus as it comes. On a desktop the list keeps it,
  // unless something in that page asks for it.
  void _focusChanged(bool focused) {
    _hear(focused);
    if (focused || !_chose || !mounted) return;
    _chose = false;
    final now = FocusManager.instance.primaryFocus;
    if (now is! FocusScopeNode) return;
    final page = now.context?.findAncestorStateOfType<NavigatorState>();
    if (page == null) return;
    var over = false;
    context.visitAncestorElements((at) => !(over = at == page.context));
    if (over) return;
    _chose = true;
    (_wanted == null ? _rows[_current]?._node ?? _between : _between)
        .requestFocus();
  }

  // Goes to the row [to], and chooses it, or all from the anchor to it with
  // [extend].
  void _moveTo(T to, {bool extend = false}) {
    if (widget.multiple && extend) {
      final from = _anchor ?? _at ?? to;
      _choose(
        extendRange(
              widget.values,
              widget.selected,
              anchor: from,
              lead: _lead ?? from,
              to: to,
            ) ??
            {to},
        lead: to,
        anchor: from,
      );
    } else if (widget.arrowsSelect) {
      _choose({to}, lead: to);
    }
    _reveal(to);
  }

  void _focus(_RawListSelectionItemState<T> row) {
    _wanted = null;
    row._node.requestFocus();
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row.context, alignmentPolicy: policy).ignore();
    }
  }

  // Brings the row [value] into view and gives it the focus.
  void _reveal(T value) {
    if (_rows[value] case final row? when row._laidOut) {
      _focus(row);
      return;
    }
    _wanted = value;
    _between.requestFocus();
    _search(value, 8);
  }

  // Scrolls to about where the row [value] is, told by the rows that are built,
  // until it is built too.
  void _search(T value, int tries) {
    if (!mounted || value != _wanted || tries == 0) return;
    final to = widget.values.indexOf(value);
    final built = <(int, double)>[];
    ScrollPosition? position;
    for (final MapEntry(key: other, value: row) in _rows.entries) {
      final at = widget.values.indexOf(other);
      if (at < 0 || !row._laidOut) continue;
      final box = row.context.findRenderObject()!,
          view = RenderAbstractViewport.maybeOf(box);
      if (view == null) return;
      position ??= Scrollable.maybeOf(row.context)?.position;
      built.add((at, view.getOffsetToReveal(box, 0).offset));
    }
    if (position == null || built.isEmpty || to < 0) return;
    built.sort((a, b) => a.$1.compareTo(b.$1));
    final (first, start) = built.first;
    final (last, end) = built.last;
    final each = last > first
        ? (end - start) / (last - first)
        : position.viewportDimension;
    final (near, offset) = to < first ? built.first : built.last;
    position.jumpTo(
      clampDouble(
        offset + (to - near) * each,
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_rows[value] case final row? when row._laidOut) {
        if (value == _wanted) _focus(row);
      } else {
        _search(value, tries - 1);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  static bool get _apple => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };

  static bool get _desktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => true,
    _ => false,
  };

  static bool get _commandPressed => _apple
      ? HardwareKeyboard.instance.isMetaPressed
      : HardwareKeyboard.instance.isControlPressed;

  // What a click on the row [value] does.
  void _press(T value, {required PointerDeviceKind? by}) {
    final mouse = by == PointerDeviceKind.mouse;
    final change = widget.onChanged;
    if (change == null) return;
    final adds = _commandPressed || by == null && !widget.arrowsSelect;
    if (widget.multiple && adds) {
      _clicks.cancel();
      final selected = {...widget.selected};
      if (!selected.remove(value)) selected.add(value);
      _choose(selected, lead: value);
    } else if (widget.multiple && HardwareKeyboard.instance.isShiftPressed) {
      _clicks.cancel();
      _moveTo(value, extend: true);
    } else {
      _anchor = _lead = value;
      _chose = true;
      change({value});
      final open = widget.onActivate;
      if (open != null && _clicks.isSecond(value, mouse: mouse)) {
        _chose = false;
        open(value);
      }
    }
    // A click gives the list the keyboard; a finger doesn't. On a desktop a
    // screen reader's press does too, and in a browser with one on every click
    // is such a press.
    if (mouse || by == null && _desktop) _rows[value]?._node.requestFocus();
  }

  // Whether the focus is on one of the rows or on the way to one, not on
  // something in a row.
  bool get _hasKeys {
    final focused = FocusManager.instance.primaryFocus;
    return focused == _between ||
        _rows.values.any((row) => row._node == focused);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final result = _handle(event);
    if (event is KeyDownEvent && result == KeyEventResult.ignored) {
      _chose = false;
    }
    return result;
  }

  KeyEventResult _handle(KeyEvent event) {
    if (event is KeyUpEvent || !_hasKeys || widget.values.isEmpty) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final command = _commandPressed,
        alt = keys.isAltPressed,
        shift = keys.isShiftPressed,
        other = _apple ? keys.isControlPressed : keys.isMetaPressed;
    if (other) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (command || alt && !_apple || widget.onChanged == null) {
        return KeyEventResult.ignored;
      }
      final down = key == LogicalKeyboardKey.arrowDown,
          last = widget.values.length - 1;
      final current = _at,
          at = current == null ? -1 : widget.values.indexOf(current);
      final to = alt
          ? (down ? last : 0)
          : at < 0
          ? (down ? 0 : last)
          : (at + (down ? 1 : -1)).clamp(0, last);
      _moveTo(widget.values[to], extend: shift);
      return KeyEventResult.handled;
    }
    if (command && !alt && key == LogicalKeyboardKey.keyA) {
      if (!widget.multiple || widget.onChanged == null || shift) {
        return KeyEventResult.ignored;
      }
      final all = {...widget.values};
      if (!setEquals(all, widget.selected)) widget.onChanged!(all);
      return KeyEventResult.handled;
    }
    if (command || alt) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final open = widget.onActivate, current = _at;
      if (open == null || current == null || shift) {
        return KeyEventResult.ignored;
      }
      if (event is KeyDownEvent) {
        _chose = false;
        open(current);
      }
      return KeyEventResult.handled;
    }
    final home = key == LogicalKeyboardKey.home;
    if ((home || key == LogicalKeyboardKey.end) && !widget.arrowsSelect) {
      _moveTo(home ? widget.values.first : widget.values.last, extend: shift);
      return KeyEventResult.handled;
    }
    if (_apple && (home || key == LogicalKeyboardKey.end)) {
      final position = Scrollable.maybeOf(
        FocusManager.instance.primaryFocus!.context!,
      )?.position;
      if (position == null) return KeyEventResult.ignored;
      position.jumpTo(
        home ? position.minScrollExtent : position.maxScrollExtent,
      );
      return KeyEventResult.handled;
    }
    final label = widget.labelOf,
        letter = label == null || widget.onChanged == null
            ? null
            : RawTypedLetters.letterOf(event);
    if (letter == null) return KeyEventResult.ignored;
    final current = _at;
    final to = _letters.next(letter, [
      for (final value in widget.values) label!(value),
    ], current == null ? -1 : widget.values.indexOf(current));
    if (to != null) _moveTo(widget.values[to]);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _between,
    includeSemantics: false,
    onKeyEvent: _key,
    onFocusChange: _focusChanged,
    child: RawRovingFocusGroup(
      shortcuts: const {},
      child: _SelectionScope<T>(
        state: this,
        selected: widget.selected,
        entry: _current,
        child: widget.child,
      ),
    ),
  );
}

class _SelectionScope<T extends Object> extends InheritedWidget {
  const _SelectionScope({
    required this.state,
    required this.selected,
    required this.entry,
    required super.child,
  });

  final _RawListSelectionState<T> state;
  final Set<T> selected;
  final T? entry;

  @override
  bool updateShouldNotify(_SelectionScope<T> old) =>
      state != old.state ||
      entry != old.entry ||
      !setEquals(selected, old.selected);
}

/// What a [RawListSelectionItem] gives its row.
///
/// {@category Data display}
@immutable
class RawListSelectionItemDetails {
  /// The state of a row.
  const RawListSelectionItemDetails({
    required this.selected,
    required this.focusNode,
    required this.press,
  });

  /// Whether the row is chosen.
  final bool selected;

  /// The focus node for the control of the row. You don't dispose it.
  final FocusNode focusNode;

  /// Chooses the row as a click does, with Shift, Cmd and Ctrl. Call it when the
  /// row is pressed.
  final VoidCallback press;
}

/// A row of a [RawListSelection].
///
/// ```dart
/// RawListSelectionItem<String>(
///   value: 'Lima',
///   builder: (context, row) => RawButton(
///     focusNode: row.focusNode,
///     onPressed: row.press,
///     builder: (context, states, _) => const Text('Lima'),
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawListSelectionItem<T extends Object> extends StatefulWidget {
  /// The row of [value].
  const RawListSelectionItem({
    super.key,
    required this.value,
    required this.builder,
  });

  /// The value of the row in [RawListSelection.values]. A row whose value isn't
  /// there can't be chosen by a key.
  final T value;

  /// Builds the row.
  final Widget Function(BuildContext context, RawListSelectionItemDetails row)
  builder;

  @override
  State<RawListSelectionItem<T>> createState() =>
      _RawListSelectionItemState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<T>('value', value));
  }
}

class _RawListSelectionItemState<T extends Object>
    extends State<RawListSelectionItem<T>>
    with AutomaticKeepAliveClientMixin {
  final FocusNode _node = FocusNode(debugLabel: 'RawListSelectionItem');
  _RawListSelectionState<T>? _list;

  // What pointer pressed it; null once a press is through, so a press without
  // one is a key's or a screen reader's.
  PointerDeviceKind? _by;

  // The row with the focus stays built as the list scrolls on, so that the keys
  // go on from it.
  @override
  bool get wantKeepAlive => _node.hasFocus;

  // Whether it has a place in the list; one that is only kept alive has none.
  bool get _laidOut {
    final box = context.findRenderObject();
    for (var at = box; at != null; at = at.parent) {
      if (at.parentData case KeepAliveParentDataMixin(keptAlive: true)) {
        return false;
      }
      if (at is RenderAbstractViewport) break;
    }
    return box != null && box.attached;
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(updateKeepAlive);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final list = context
        .dependOnInheritedWidgetOfExactType<_SelectionScope<T>>()
        ?.state;
    assert(
      list != null,
      'A RawListSelectionItem<$T> belongs in a RawListSelection<$T>.',
    );
    if (list != _list) {
      _list?._remove(this, widget.value);
      _list = list?.._add(this);
    }
  }

  @override
  void didUpdateWidget(RawListSelectionItem<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _list
        ?.._remove(this, old.value)
        .._add(this);
    }
  }

  @override
  void dispose() {
    _list?._remove(this, widget.value);
    _node.dispose();
    super.dispose();
  }

  void _press() {
    final by = _by;
    _by = null;
    _list?._press(widget.value, by: by);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scope = context
        .dependOnInheritedWidgetOfExactType<_SelectionScope<T>>();
    return Listener(
      onPointerDown: (down) => _by = down.kind,
      // The press comes right after this, or not at all after a scroll.
      onPointerUp: (_) => scheduleMicrotask(() => _by = null),
      onPointerCancel: (_) => _by = null,
      child: RawRovingFocusItem(
        focusNode: _node,
        selected: scope?.entry == widget.value,
        child: widget.builder(
          context,
          RawListSelectionItemDetails(
            selected: scope?.selected.contains(widget.value) ?? false,
            focusNode: _node,
            press: _press,
          ),
        ),
      ),
    );
  }
}
