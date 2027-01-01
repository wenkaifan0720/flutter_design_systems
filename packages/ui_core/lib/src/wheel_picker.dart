/// A picker with one or more wheels, as on iOS.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'form_field.dart' show RawInputDecorator;
import 'haptics.dart';
import 'internal/decimal.dart' show asciiDigits;
import 'internal/key_owner.dart';
import 'internal/web_semantics.dart';
import 'motion.dart';
import 'value_semantics.dart';

/// A column of a [RawPicker]: its rows, and which of them can be selected.
///
/// ```dart
/// RawPickerColumn(
///   itemCount: 12,
///   itemLabel: (index) => 'Month ${index + 1}',
///   semanticLabel: 'Month',
/// )
/// ```
///
/// {@category Forms & fields}
@immutable
class RawPickerColumn {
  /// A column with [itemCount] rows.
  const RawPickerColumn({
    required this.itemCount,
    required this.itemLabel,
    this.semanticLabel,
    this.minIndex = 0,
    this.maxIndex,
    this.isItemEnabled,
    this.looping = false,
  }) : assert(itemCount > 0, 'a column has at least one row'),
       assert(minIndex >= 0 && minIndex < itemCount),
       assert(
         maxIndex == null || (maxIndex >= minIndex && maxIndex < itemCount),
       );

  /// The number of rows.
  final int itemCount;

  /// The name of a row, for a screen reader and for typing.
  final String Function(int index) itemLabel;

  /// The column's name for a screen reader, such as "Month".
  final String? semanticLabel;

  /// The first row that can be selected. The rows before it are disabled.
  final int minIndex;

  /// The last row that can be selected; null is the last row of the column.
  final int? maxIndex;

  /// Whether a row between [minIndex] and [maxIndex] can be selected; null
  /// allows all.
  final bool Function(int index)? isItemEnabled;

  /// Whether the rows start again after the last one, as for minutes.
  final bool looping;

  /// Whether row [index] can be selected.
  bool isEnabled(int index) =>
      index >= minIndex &&
      index <= (maxIndex ?? itemCount - 1) &&
      (isItemEnabled?.call(index) ?? true);

  /// The enabled row nearest to [index], or null when there is none.
  ///
  /// With [forward] true it looks at the rows after [index] first, and with
  /// false at those before it.
  int? nearestEnabled(int index, {bool? forward}) {
    final from = index.clamp(0, itemCount - 1);
    if (isEnabled(from)) return from;
    int? step(int sign) {
      for (var d = 1; d < itemCount; d++) {
        var i = from + sign * d;
        if (looping) {
          i %= itemCount;
        } else if (i < 0 || i >= itemCount) {
          return null;
        }
        if (isEnabled(i)) return i;
      }
      return null;
    }

    if (forward != null) {
      return step(forward ? 1 : -1) ?? step(forward ? -1 : 1);
    }
    final before = step(-1);
    final after = step(1);
    if (before == null || after == null) return before ?? after;
    int distance(int i) {
      final d = (i - from).abs();
      return looping ? (d < itemCount - d ? d : itemCount - d) : d;
    }

    return distance(after) < distance(before) ? after : before;
  }

  /// The enabled row [count] rows after [index], or before it when [count] is
  /// negative. It stops at the last enabled row, unless the column is
  /// [looping].
  int stepFrom(int index, int count) {
    var at = index;
    final sign = count.sign;
    for (var n = 0; n < count.abs(); n++) {
      int? next;
      for (var d = 1; d < itemCount; d++) {
        var i = at + sign * d;
        if (looping) {
          i %= itemCount;
        } else if (i < 0 || i >= itemCount) {
          break;
        }
        if (isEnabled(i)) {
          next = i;
          break;
        }
      }
      if (next == null) break;
      at = next;
    }
    return at;
  }

  /// The first enabled row; null when there is none.
  int? get firstEnabled => nearestEnabled(0, forward: true);

  /// The last enabled row; null when there is none.
  int? get lastEnabled => nearestEnabled(itemCount - 1, forward: false);
}

/// What [RawPicker.itemBuilder] gets to draw a row.
///
/// {@category Forms & fields}
@immutable
class RawPickerItemDetails {
  /// Made by the picker.
  const RawPickerItemDetails({
    required this.column,
    required this.index,
    required this.label,
    required this.selected,
    required this.enabled,
  });

  /// The column, from 0.
  final int column;

  /// The row, from 0.
  final int index;

  /// The name of the row ([RawPickerColumn.itemLabel]).
  final String label;

  /// Whether it is in the middle of the wheel now, also while the wheel turns.
  final bool selected;

  /// Whether it can be selected.
  final bool enabled;
}

/// What [RawPicker.columnBuilder] gets to draw what is round a wheel.
///
/// {@category Forms & fields}
@immutable
class RawPickerColumnDetails {
  /// Made by the picker.
  const RawPickerColumnDetails({
    required this.column,
    required this.states,
    required this.itemExtent,
  });

  /// The column, from 0.
  final int column;

  /// The column's states: focused (by the keyboard), hovered, pressed and
  /// dragged while it is turned, disabled, and error while a
  /// [RawInputDecorator] round the picker has an error.
  final Set<WidgetState> states;

  /// The height of a row, for a band behind the middle one.
  final double itemExtent;
}

/// Builds a row of a [RawPicker].
///
/// {@category Forms & fields}
typedef RawPickerItemBuilder = Widget Function(
  BuildContext context,
  RawPickerItemDetails details,
);

/// Builds what is round a [wheel], such as a band behind the middle row.
///
/// {@category Forms & fields}
typedef RawPickerColumnBuilder = Widget Function(
  BuildContext context,
  RawPickerColumnDetails details,
  Widget wheel,
);

/// Wheels that the user turns to select a row in each, as in the iOS picker.
///
/// [selection] holds the row of each column. [columns] returns the columns for
/// a selection, so that one can depend on another, such as the days on the
/// month. When the selected row of a column gets disabled, the column moves to
/// the nearest enabled one.
///
/// With the keyboard, Up and Down turn a wheel, Left and Right go to another,
/// and typing finds a row.
///
/// ```dart
/// RawPicker(
///   columns: (selection) => [
///     RawPickerColumn(
///       itemCount: 24,
///       itemLabel: (index) => '$index',
///       semanticLabel: 'Hour',
///       looping: true,
///     ),
///   ],
///   selection: const [9],
///   onChanged: (selection) {},
///   itemExtent: 40,
///   itemBuilder: (context, details) => Center(child: Text(details.label)),
/// )
/// ```
///
/// {@category Forms & fields}
class RawPicker extends StatefulWidget {
  /// A picker with the rows in [selection] selected.
  const RawPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    required this.itemExtent,
    required this.itemBuilder,
    this.columnBuilder,
    this.layoutBuilder,
    this.visibleItemCount = 5,
    this.diameterRatio = 1.07,
    this.perspective = 0.003,
    this.offAxisFraction = 0,
    this.squeeze = 1.45,
    this.useMagnifier = false,
    this.magnification = 1,
    this.overAndUnderCenterOpacity = 1,
    this.semanticLabel,
    this.autofocus = false,
    this.motion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 700,
    this.mouseCursor,
  }) : assert(itemExtent > 0),
       assert(visibleItemCount > 0),
       assert(dampingRatio > 0 && stiffness > 0);

  /// Returns the columns for a selection. It is called again for each new one,
  /// so that the rows of a column can depend on the others.
  final List<RawPickerColumn> Function(List<int> selection) columns;

  /// The mouse cursor over a column; a [WidgetStateMouseCursor] can differ by
  /// state. Null uses a grabbing hand.
  final MouseCursor? mouseCursor;

  /// The selected row of each column.
  final List<int> selection;

  /// Called with the new selection when a wheel stops at another row, or a row
  /// is pressed.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<List<int>>? onChanged;

  /// The height of a row.
  final double itemExtent;

  /// Builds a row.
  final RawPickerItemBuilder itemBuilder;

  /// Builds what is round each wheel; null for nothing.
  final RawPickerColumnBuilder? columnBuilder;

  /// Lays out the columns; null puts them side by side with equal widths.
  final Widget Function(BuildContext context, List<Widget> columns)?
  layoutBuilder;

  /// The height of a column, in rows.
  final int visibleItemCount;

  /// The diameter of the wheel compared with its height
  /// (`ListWheelScrollView.diameterRatio`). A large number makes it flat.
  final double diameterRatio;

  /// How strong the perspective is (`ListWheelScrollView.perspective`).
  final double perspective;

  /// How far the wheel is turned to a side
  /// (`ListWheelScrollView.offAxisFraction`).
  final double offAxisFraction;

  /// How close the rows are to each other (`ListWheelScrollView.squeeze`).
  final double squeeze;

  /// Whether the middle row is magnified (`ListWheelScrollView.useMagnifier`).
  final bool useMagnifier;

  /// How much the middle row is magnified
  /// (`ListWheelScrollView.magnification`).
  final double magnification;

  /// The opacity of the rows above and below the middle
  /// (`ListWheelScrollView.overAndUnderCenterOpacity`).
  final double overAndUnderCenterOpacity;

  /// The picker's name for a screen reader, such as "Date".
  final String? semanticLabel;

  /// Whether the first column takes the focus when the picker first appears.
  final bool autofocus;

  /// How a wheel turns to a row. Null is `RawMotion.spring(dampingRatio: 1,
  /// stiffness: 700)`, or the old [dampingRatio] and [stiffness].
  ///
  /// A timed motion runs as a spring of the same duration.
  final RawMotion? motion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  @override
  State<RawPicker> createState() => _RawWheelPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        ObjectFlagProperty<List<RawPickerColumn> Function(List<int>)>.has(
          'columns',
          columns,
        ),
      )
      ..add(
        ObjectFlagProperty<RawPickerItemBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawPickerColumnBuilder>.has(
          'columnBuilder',
          columnBuilder,
        ),
      )
      ..add(IterableProperty<int>('selection', selection))
      ..add(
        ObjectFlagProperty<ValueChanged<List<int>>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('itemExtent', itemExtent))
      ..add(IntProperty('visibleItemCount', visibleItemCount, defaultValue: 5))
      ..add(DoubleProperty('diameterRatio', diameterRatio, defaultValue: 1.07))
      ..add(DoubleProperty('perspective', perspective, defaultValue: 0.003))
      ..add(DoubleProperty('offAxisFraction', offAxisFraction, defaultValue: 0))
      ..add(DoubleProperty('squeeze', squeeze, defaultValue: 1.45))
      ..add(
        FlagProperty(
          'useMagnifier',
          value: useMagnifier,
          ifTrue: 'useMagnifier',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('magnification', magnification, defaultValue: 1))
      ..add(
        DoubleProperty(
          'overAndUnderCenterOpacity',
          overAndUnderCenterOpacity,
          defaultValue: 1,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(DoubleProperty('dampingRatio', dampingRatio, defaultValue: 1))
      ..add(DoubleProperty('stiffness', stiffness, defaultValue: 700));
  }
}

class _RawWheelPickerState extends State<RawPicker> {
  final List<FixedExtentScrollController> _controllers = [];
  final List<FocusNode> _nodes = [];
  // Per column: the row at the centre now, where a spring is heading, the
  // way it was last turned (by a finger, a wheel or a key, not by its own way
  // to a row), and its states.
  final List<int> _centre = [];
  final List<int?> _heading = [];
  final List<BallisticScrollActivity?> _springs = [];
  final List<bool> _forward = [];
  final List<bool> _focused = [];
  // Each column's focus, shown as a browser's :focus-visible shows it.
  final List<RawFocusShown> _focus = [];
  final List<bool> _hovered = [];
  final List<bool> _dragged = [];
  late List<RawPickerColumn> _columns;
  String _typed = '';
  Timer? _typedClear;

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _columns = _columnsFor(widget.selection);
    _sizeTo(widget.selection);
    RawWebSemantics.ensure();
  }

  List<RawPickerColumn> _columnsFor(List<int> selection) {
    final columns = widget.columns(selection);
    assert(
      columns.length == selection.length,
      'columns gives ${columns.length} columns for a selection of '
      '${selection.length}: one row per column',
    );
    return columns;
  }

  void _sizeTo(List<int> selection) {
    while (_controllers.length > selection.length) {
      _controllers.removeLast().dispose();
      _nodes.removeLast().dispose();
      _focus.removeLast().dispose();
      for (final list in <List<Object?>>[
        _centre,
        _heading,
        _springs,
        _forward,
        _focused,
        _hovered,
        _dragged,
      ]) {
        list.removeLast();
      }
    }
    for (var c = _controllers.length; c < selection.length; c++) {
      // Its place is the row the app says, not one the page remembers.
      _controllers.add(
        FixedExtentScrollController(
          initialItem: selection[c],
          keepScrollOffset: false,
        ),
      );
      _nodes.add(FocusNode(debugLabel: 'RawPicker column $c'));
      _centre.add(selection[c]);
      _heading.add(null);
      _springs.add(null);
      _forward.add(true);
      _focused.add(false);
      _focus.add(
        RawFocusShown((on) {
          if (mounted) setState(() => _focused[c] = on);
        }),
      );
      _hovered.add(false);
      _dragged.add(false);
    }
  }

  @override
  void didUpdateWidget(RawPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _columns = _columnsFor(widget.selection);
    _sizeTo(widget.selection);
    final resized = oldWidget.itemExtent != widget.itemExtent;
    for (var c = 0; c < _columns.length; c++) {
      final position = _positionOf(c);
      if (resized && position != null) {
        // On its row in rows of another height.
        position.correctPixels(
          position.pixels * widget.itemExtent / oldWidget.itemExtent,
        );
      }
      // Fewer rows: it stands on the last one left.
      final last = _columns[c].itemCount - 1;
      if (_centre[c] > last) _centre[c] = last < 0 ? 0 : last;
    }
    // After layout: a column whose row count changed applies it first, and
    // a spring started before that would give way to the physics. A column
    // a finger holds or a fling turns is left to come to rest.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (var c = 0; c < widget.selection.length; c++) {
        final position = _positionOf(c);
        if (_dragged[c] || position == null) continue;
        final flung = position.isScrollingNotifier.value && _heading[c] == null;
        if (resized && position.isScrollingNotifier.value) {
          // What turned it was on its way in the old rows.
          _heading[c] = null;
          _springs[c] = null;
          if (flung) position.goBallistic(0);
        }
        if (!flung) {
          _turnTo(c, widget.selection[c]);
          _onCentre(c, _rowOf(c), feedback: false);
        }
      }
    });
  }

  ScrollPositionWithSingleContext? _positionOf(int c) {
    final controller = _controllers[c];
    if (!controller.hasClients) return null;
    final position = controller.position;
    return position is ScrollPositionWithSingleContext ? position : null;
  }

  @override
  void dispose() {
    _typedClear?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _nodes) {
      node.dispose();
    }
    for (final focus in _focus) {
      focus.dispose();
    }
    super.dispose();
  }

  // The row [c]'s wheel stands on, within its column.
  int _rowOf(int c) {
    final controller = _controllers[c];
    if (!controller.hasClients) return widget.selection[c];
    final count = _columns[c].itemCount;
    return controller.selectedItem % count;
  }

  // Turns [c]'s wheel to [row] on the spring.
  void _turnTo(int c, int row) {
    final position = _positionOf(c);
    if (position == null) return;
    final column = _columns[c];
    final count = column.itemCount;
    final extent = widget.itemExtent;
    // A looping wheel goes the short way round.
    var target = row;
    if (column.looping) {
      final at = (position.pixels / extent).round();
      final base = at - at % count;
      final candidates = [base + row - count, base + row, base + row + count];
      target = candidates.reduce(
        (a, b) => (a - at).abs() <= (b - at).abs() ? a : b,
      );
    }
    final pixels = target * extent;
    if ((position.pixels - pixels).abs() < precisionErrorTolerance) {
      // There already, or about to leave it for a row that is no longer meant.
      if (_heading[c] != null && _heading[c] != target) {
        _springs[c] = null;
        position.goIdle();
      }
      _heading[c] = null;
      return;
    }
    if (_heading[c] == target && position.isScrollingNotifier.value) return;
    _heading[c] = target;
    final spring = RawMotionPolicy.of(context).springOf(widget._token);
    // A spring retargeted mid-turn keeps its momentum.
    final running = _springs[c];
    final activity = BallisticScrollActivity(
      position,
      rawSpringSimulation(
        spring,
        from: position.pixels,
        to: pixels,
        velocity: running?.velocity ?? 0,
      ),
      position.context.vsync,
      false,
    );
    _springs[c] = activity;
    position.beginActivity(activity);
  }

  // [c] comes to rest on [row] (a fling, a drag, a key): a disabled row
  // turns on to the nearest live one; a live one is picked.
  void _settle(int c) {
    if (!_enabled) return _turnTo(c, widget.selection[c]);
    final row = _rowOf(c);
    final column = _columns[c];
    final live = column.nearestEnabled(row, forward: _forward[c]);
    if (live == null) return;
    if (live != row) {
      _turnTo(c, live);
      return;
    }
    _pick(c, live);
  }

  // Picks [row] in [c]: every other column moves to its nearest live row
  // in the columns that pick gives, and onChanged gets the whole selection.
  void _pick(int c, int row) {
    final onChanged = widget.onChanged;
    if (onChanged == null) return;
    final next = [...widget.selection]..[c] = row;
    for (var pass = 0; pass <= next.length; pass++) {
      final columns = _columnsFor(next);
      var moved = false;
      for (var j = 0; j < columns.length; j++) {
        final live = columns[j].nearestEnabled(next[j]);
        if (live != null && live != next[j]) {
          next[j] = live;
          moved = true;
        }
      }
      if (!moved) break;
    }
    if (listEquals(next, widget.selection)) {
      // Nothing changed for the parent, but a wheel may stand elsewhere.
      for (var j = 0; j < next.length; j++) {
        if (j != c && _rowOf(j) != next[j]) _turnTo(j, next[j]);
      }
      return;
    }
    onChanged(next);
    // A row the app did not take: back to its own, once it has built.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || c >= _controllers.length || _dragged[c]) return;
        if (_heading[c] != null || _rowOf(c) != widget.selection[c]) {
          _turnTo(c, widget.selection[c]);
        }
      })
      ..ensureVisualUpdate();
  }

  // A key's or a screen reader's move to [row] in [c]: picked at once, and
  // the wheel turns there.
  void _moveTo(int c, int row) {
    if (!_enabled) return;
    _forward[c] = row >= _centre[c];
    _turnTo(c, row);
    _pick(c, row);
  }

  void _onCentre(int c, int row, {bool feedback = true}) {
    if (_centre[c] == row) return;
    _put(() => _centre[c] = row);
    if (feedback) RawHaptics.of(context).selectionChanged?.call();
  }

  // A setState that may come during layout: a wheel left with one row, or
  // disabled, lets go of the finger there.
  void _put(VoidCallback change) {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      return setState(change);
    }
    change();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  bool _onScroll(int c, ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _heading[c] = null;
      _springs[c] = null;
      _put(() => _dragged[c] = true);
    } else if (n is ScrollUpdateNotification) {
      // Let go past a disabled row, it turns back to that one first.
      final delta = n.scrollDelta ?? 0;
      if (delta != 0 && (n.dragDetails != null || !_dragged[c])) {
        _forward[c] = delta > 0;
      }
    } else if (n is ScrollEndNotification) {
      if (_dragged[c]) _put(() => _dragged[c] = false);
      _heading[c] = null;
      _springs[c] = null;
      // The end is told inside the scroll's own frame work: settle after. Not
      // when it turns to another row by then: a tap stops a wheel and chooses
      // one in the same frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || c >= _controllers.length || _heading[c] != null) return;
        _settle(c);
      });
    }
    return false;
  }

  KeyEventResult _onKey(int c, FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    if (!_enabled) return KeyEventResult.ignored;
    final column = _columns[c];
    final row = widget.selection[c];
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    int? to;
    if (key == LogicalKeyboardKey.arrowDown) {
      to = column.stepFrom(row, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      to = column.stepFrom(row, -1);
    } else if (key == LogicalKeyboardKey.pageDown) {
      to = column.stepFrom(row, 5);
    } else if (key == LogicalKeyboardKey.pageUp) {
      to = column.stepFrom(row, -5);
    } else if (key == LogicalKeyboardKey.home) {
      to = column.firstEnabled;
    } else if (key == LogicalKeyboardKey.end) {
      to = column.lastEnabled;
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final after = (key == LogicalKeyboardKey.arrowRight) != rtl;
      final other = c + (after ? 1 : -1);
      if (other < 0 || other >= _nodes.length) return KeyEventResult.handled;
      _nodes[other].requestFocus();
      return KeyEventResult.handled;
    } else {
      final typed = event.character;
      if (typed == null || typed.trim().isEmpty || typed.runes.length != 1) {
        return KeyEventResult.ignored;
      }
      if (typed.codeUnitAt(0) < 0x20) return KeyEventResult.ignored;
      _typedClear?.cancel();
      _typedClear = Timer(const Duration(seconds: 1), () => _typed = '');
      _typed += typed.toLowerCase();
      to = _matching(column, row, _typed);
      if (to == null) return KeyEventResult.handled;
    }
    if (to != null && to != row) _moveTo(c, to);
    return KeyEventResult.handled;
  }

  // The next live row from [row] whose name starts with [typed]: after it
  // for one character (so a letter cycles), from it for more. A digit finds a
  // row in any script's.
  int? _matching(RawPickerColumn column, int row, String typed) {
    final count = column.itemCount;
    final start = typed.length == 1 ? 1 : 0;
    final wanted = asciiDigits(typed);
    for (var d = start; d < count + start; d++) {
      final i = (row + d) % count;
      if (!column.isEnabled(i)) continue;
      if (asciiDigits(column.itemLabel(i).toLowerCase()).startsWith(wanted)) {
        return i;
      }
    }
    return null;
  }

  Widget _column(BuildContext context, int c) {
    final column = _columns[c];
    final enabled = _enabled;
    final row = widget.selection[c].clamp(0, column.itemCount - 1);
    final next = column.stepFrom(row, 1);
    final previous = column.stepFrom(row, -1);
    final wrong = RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (wrong) WidgetState.error,
      if (enabled && _focused[c]) WidgetState.focused,
      if (enabled && _hovered[c]) WidgetState.hovered,
      if (enabled && _dragged[c]) ...{WidgetState.pressed, WidgetState.dragged},
    };
    Widget item(BuildContext context, int index) {
      final live = enabled && column.isEnabled(index);
      return GestureDetector(
        // The whole row, not its words alone.
        behavior: HitTestBehavior.opaque,
        onTap: live
            ? () {
                _nodes[c].requestFocus();
                _moveTo(c, index);
              }
            : null,
        child: widget.itemBuilder(
          context,
          RawPickerItemDetails(
            column: c,
            index: index,
            label: column.itemLabel(index),
            selected: index == _centre[c],
            enabled: live,
          ),
        ),
      );
    }

    final behavior = ScrollConfiguration.of(context);
    Widget wheel = NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(c, n),
      child: SizedBox(
        height: widget.itemExtent * widget.visibleItemCount,
        child: ListWheelScrollView.useDelegate(
          scrollBehavior: behavior.copyWith(
            scrollbars: false,
            dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
          ),
          controller: _controllers[c],
          itemExtent: widget.itemExtent,
          physics: enabled
              ? const FixedExtentScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          diameterRatio: widget.diameterRatio,
          perspective: widget.perspective,
          offAxisFraction: widget.offAxisFraction,
          squeeze: widget.squeeze,
          useMagnifier: widget.useMagnifier,
          magnification: widget.magnification,
          overAndUnderCenterOpacity: widget.overAndUnderCenterOpacity,
          onSelectedItemChanged: (i) => _onCentre(c, i % column.itemCount),
          childDelegate: column.looping
              ? ListWheelChildLoopingListDelegate(
                  children: [
                    for (var i = 0; i < column.itemCount; i++)
                      Builder(builder: (context) => item(context, i)),
                  ],
                )
              : ListWheelChildBuilderDelegate(
                  childCount: column.itemCount,
                  builder: item,
                ),
        ),
      ),
    );
    if (kIsWeb) wheel = CustomPaint(painter: const _WholeWheel(), child: wheel);
    final framed =
        widget.columnBuilder?.call(
          context,
          RawPickerColumnDetails(
            column: c,
            states: states,
            itemExtent: widget.itemExtent,
          ),
          wheel,
        ) ??
        wheel;
    String? say(int i) => column.itemLabel(i);
    return RawValueSemantics(
      container: true,
      label: column.semanticLabel,
      value: say(row),
      increasedValue: next != row ? say(next) : null,
      decreasedValue: previous != row ? say(previous) : null,
      onIncrease: enabled && next != row ? () => _moveTo(c, next) : null,
      onDecrease: enabled && previous != row
          ? () => _moveTo(c, previous)
          : null,
      enabled: enabled,
      validationResult: wrong
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (node, event) => _onKey(c, node, event),
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: _nodes[c],
          autofocus: widget.autofocus && c == 0,
          onFocusChange: _focus[c].onFocusChange,
          // A mouse turns a wheel by dragging it: it grabs, and grabbing
          // while it turns.
          mouseCursor: switch (widget.mouseCursor) {
            null =>
              !enabled
                  ? SystemMouseCursors.basic
                  : _dragged[c]
                  ? SystemMouseCursors.grabbing
                  : SystemMouseCursors.grab,
            final cursor => WidgetStateProperty.resolveAs<MouseCursor>(cursor, {
              if (!enabled) WidgetState.disabled,
              if (_hovered[c]) WidgetState.hovered,
              if (enabled && _dragged[c]) WidgetState.dragged,
            }),
          },
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered[c] = true),
            onExit: (_) => setState(() => _hovered[c] = false),
            child: ExcludeSemantics(child: framed),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = [
      for (var c = 0; c < _columns.length; c++) _column(context, c),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child:
          widget.layoutBuilder?.call(context, columns) ??
          Row(children: [for (final c in columns) Expanded(child: c)]),
    );
  }
}

// Marks the whole box of a wheel without changing a pixel. In a browser,
// Flutter measures a row that is turned away too narrow, and a fade round the
// wheel then cuts off its numbers when it is pulled past its end.
class _WholeWheel extends CustomPainter {
  const _WholeWheel();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..color = const Color(0x00000000)
      // A clear colour over the page would be left out altogether.
      ..blendMode = BlendMode.xor,
  );

  @override
  bool shouldRepaint(_WholeWheel old) => false;
}
