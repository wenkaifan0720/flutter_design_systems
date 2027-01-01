/// A toolbar, and a layout that moves controls into a menu when they don't fit.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'arrow_key_control.dart';
import 'backdrop_blur.dart';
import 'internal/toolbar_scope.dart';
import 'roving_focus.dart' show RawRovingFocusGroup;
import 'roving_focus_intent.dart';
import 'toggle_group.dart' show RawSegmentedButton;

/// A toolbar: Tab reaches it once, and the arrow keys move between the controls
/// in [child], such as buttons, selects and a [RawSegmentedButton]. Disabled
/// controls are passed over, and Tab comes back to the one that had the focus.
///
/// Tab reaches a control that needs the arrow keys itself, such as a text field,
/// a slider or a date, on its own and goes on to the next. Put a
/// [RawArrowKeyControl] round a control of yours that uses the arrow keys.
///
/// [RawToolbarOverflow] moves controls that don't fit into a menu.
///
/// ```dart
/// RawToolbar(
///   semanticLabel: 'Text formatting',
///   child: Row(
///     children: [
///       RawButton(
///         onPressed: () {},
///         semanticLabel: 'Bold',
///         builder: (context, states, _) => const Text('B'),
///       ),
///       RawButton(
///         onPressed: () {},
///         semanticLabel: 'Italic',
///         builder: (context, states, _) => const Text('I'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawToolbar extends StatefulWidget {
  /// A toolbar with the controls in [child].
  const RawToolbar({
    super.key,
    required this.child,
    this.orientation = Axis.horizontal,
    this.loop = true,
    this.homeAndEnd = true,
    this.semanticLabel,
    this.textDirection,
    this.shortcuts,
  });

  /// The controls, already laid out.
  final Widget child;

  /// The direction of the controls: Left and Right move between them when
  /// horizontal, Up and Down when vertical.
  final Axis orientation;

  /// Whether the arrow keys go from the last control to the first and back.
  final bool loop;

  /// Whether Home and End go to the first and the last control.
  final bool homeAndEnd;

  /// The toolbar's name for a screen reader, such as "Text formatting".
  final String? semanticLabel;

  /// The text direction for Left and Right; null uses the [Directionality].
  final TextDirection? textDirection;

  /// The shortcuts and what they do; null uses
  /// [RawRovingFocusGroup.defaultShortcuts].
  final Map<ShortcutActivator, Intent>? shortcuts;

  @override
  State<RawToolbar> createState() => _RawToolbarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<Axis>(
          'orientation',
          orientation,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(FlagProperty('loop', value: loop, ifFalse: 'no loop'))
      ..add(
        FlagProperty(
          'homeAndEnd',
          value: homeAndEnd,
          ifFalse: 'no Home and End',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<ShortcutActivator, Intent>>(
          'shortcuts',
          shortcuts,
          defaultValue: null,
        ),
      );
  }
}

class _RawToolbarState extends State<RawToolbar> {
  // Round the controls, taking no focus itself.
  final FocusNode _area = FocusNode(
    debugLabel: 'RawToolbar',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // The controls that had the focus, the last one first: Tab's way back in.
  final List<FocusNode> _recent = [];
  late final _ToolbarPolicy _policy = _ToolbarPolicy(this);
  // The arrows' move, which an [Actions] round the toolbar may override.
  late final Action<RawRovingFocusIntent> _move =
      Action<RawRovingFocusIntent>.overridable(
        defaultAction: _ToolbarMove(this),
        context: context,
      );

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _area.dispose();
    super.dispose();
  }

  void _focusMoved() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || !_isControl(focus)) return;
    _recent
      ..removeWhere((node) => node == focus || node.context == null)
      ..insert(0, focus);
  }

  // Whether Tab could land on [node], a node under the toolbar.
  bool _isControl(FocusNode node) {
    if (node.context == null || !node.canRequestFocus || node.skipTraversal) {
      return false;
    }
    for (final ancestor in node.ancestors) {
      if (ancestor == _area) return true;
      // A scope that skips traversal hides what is in it (a closed menu's).
      if (ancestor is FocusScopeNode && ancestor.skipTraversal) return false;
    }
    return false;
  }

  // The controls, in reading order.
  List<FocusNode> _controls() =>
      ReadingOrderTraversalPolicy.sort(_area.descendants.where(_isControl))
          .toList();

  // The controls Tab reaches, in reading order: each one that keeps the arrow
  // keys, and one of the others before, between and after those. That is
  // [current], or else the one that had the focus last, or else the first.
  List<FocusNode> _stops(FocusNode current) {
    final stops = <FocusNode>[];
    final run = <FocusNode>[];
    void endRun() {
      if (run.isEmpty) return;
      stops.add(
        run.contains(current)
            ? current
            : _recent.firstWhere(run.contains, orElse: () => run.first),
      );
      run.clear();
    }

    for (final control in _controls()) {
      if (_keepsArrows(control)) {
        endRun();
        stops.add(control);
      } else {
        run.add(control);
      }
    }
    endRun();
    return stops;
  }

  // Whether the arrow keys of the toolbar do something else in [control]: move
  // a caret, a slider or the focus between the parts of a date.
  bool _keepsArrows(FocusNode control) {
    if (_isText(control)) return true;
    final mark = control.context!
        .getInheritedWidgetOfExactType<RawArrowKeyControl>();
    return mark != null &&
        (mark.axis == null || mark.axis == widget.orientation);
  }

  bool _isText(FocusNode control) =>
      control.context!.findAncestorStateOfType<EditableTextState>() != null;

  FocusNode? _focused() {
    final focus = FocusManager.instance.primaryFocus;
    return focus != null && _isControl(focus) ? focus : null;
  }

  // Whether the focused control is a text entry: its arrows, Home and End
  // move its caret (the app's text editing shortcuts, above the toolbar's).
  bool _typing() {
    final focused = _focused();
    return focused != null && _isText(focused);
  }

  // Moves the focus from the focused control, into view where the controls
  // scroll; the key is taken whether or not the focus could move.
  bool _moveFocus(RawRovingFocusMove move) {
    final from = _focused();
    if (from == null) return false;
    final all = _controls();
    final n = all.length;
    final at = all.indexOf(from);
    if (at < 0) return false;
    int? to;
    switch (move) {
      case RawRovingFocusMove.first:
        to = 0;
      case RawRovingFocusMove.last:
        to = n - 1;
      case RawRovingFocusMove.next:
        to = at + 1 < n ? at + 1 : (widget.loop ? 0 : null);
      case RawRovingFocusMove.previous:
        to = at > 0 ? at - 1 : (widget.loop ? n - 1 : null);
    }
    if (to != null && to != at) {
      all[to].requestFocus();
      // The least way: each policy moves only when its own edge is out.
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(all[to].context!, alignmentPolicy: policy);
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts =
        widget.shortcuts ??
        RawRovingFocusGroup.defaultShortcuts(
          orientation: widget.orientation,
          homeAndEnd: widget.homeAndEnd,
          textDirection: widget.textDirection ?? Directionality.of(context),
        );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Focus(
        focusNode: _area,
        includeSemantics: false,
        child: FocusTraversalGroup(
          policy: _policy,
          child: Shortcuts(
            shortcuts: shortcuts,
            includeSemantics: false,
            child: Actions(
              actions: {RawRovingFocusIntent: _move},
              child: ToolbarScope(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

// The toolbar's move: enabled while one of its controls has the focus, so a
// key no control took goes on.
class _ToolbarMove extends Action<RawRovingFocusIntent> {
  _ToolbarMove(this._toolbar);

  final _RawToolbarState _toolbar;

  @override
  bool isEnabled(RawRovingFocusIntent intent) =>
      _toolbar.mounted && _toolbar._focused() != null && !_toolbar._typing();

  @override
  Object? invoke(RawRovingFocusIntent intent) =>
      _toolbar._moveFocus(intent.move);
}

// Reading order inside the toolbar, with its stops alone. A group nested in it
// (a roving group's) stays only when it holds a stop. The focused node always
// stays, also one that is no control (a tag in a field): Tab leaves from it.
class _ToolbarPolicy extends ReadingOrderTraversalPolicy {
  _ToolbarPolicy(this._toolbar)
    : super(
        requestFocusCallback: FocusTraversalGroup.maybeOf(_toolbar.context)
            ?.requestFocusCallback,
      );

  final _RawToolbarState _toolbar;

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final stops = {..._toolbar._stops(currentNode), currentNode};
    return super.sortDescendants(
      descendants.where(
        (node) =>
            stops.contains(node) ||
            (!node.canRequestFocus &&
                stops.any((stop) => stop.ancestors.contains(node))),
      ),
      currentNode,
    );
  }
}

/// Builds the button for the children that didn't fit, from their indexes in
/// order.
///
/// {@category Controls}
typedef RawToolbarOverflowBuilder = Widget Function(
  BuildContext context,
  List<int> hidden,
);

/// A line of [children] that moves the last ones into a "More" button when they
/// don't fit.
///
/// [overflowBuilder] builds the button from the indexes of the hidden children
/// and must offer them, as in a menu. Set [priorityOf] to hide others than the
/// last ones first, and [isSeparator] so that no separator stands at the end.
/// Set [alwaysShowsOverflow] when its menu also has commands of its own. If
/// your button has no size, it takes no space, and neither does the gap before
/// it.
///
/// ```dart
/// RawToolbar(
///   semanticLabel: 'Editing',
///   child: RawToolbarOverflow(
///     overflowBuilder: (context, hidden) => RawButton(
///       onPressed: () {},
///       semanticLabel: 'More, ${hidden.length}',
///       builder: (context, states, _) => const Text('...'),
///     ),
///     children: [
///       for (final label in const ['Cut', 'Copy', 'Paste'])
///         RawButton(
///           onPressed: () {},
///           builder: (context, states, _) => Text(label),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawToolbarOverflow extends StatefulWidget {
  /// A line of [children] with [overflowBuilder]'s button for those that don't
  /// fit.
  const RawToolbarOverflow({
    super.key,
    required this.children,
    required this.overflowBuilder,
    this.direction = Axis.horizontal,
    this.spacing = 0,
    this.isSeparator,
    this.priorityOf,
    this.squeezesLast = true,
    this.alwaysShowsOverflow = false,
  }) : assert(spacing >= 0);

  /// The controls, in order.
  final List<Widget> children;

  /// Builds the button for the children that don't fit. It is shown only when
  /// there are some, or always with [alwaysShowsOverflow].
  final RawToolbarOverflowBuilder overflowBuilder;

  /// The direction of the line.
  final Axis direction;

  /// The space between two children.
  final double spacing;

  /// Whether the child at an index is a separator, which never stands at the
  /// end of the line; null when none is.
  final bool Function(int index)? isSeparator;

  /// The priority of the child at an index: the lowest is hidden first, and of
  /// two equal ones the later one. Not used for separators. Null hides the last
  /// children first.
  final int Function(int index)? priorityOf;

  /// Whether a child that is too wide for the line on its own stays, made as
  /// wide as the line. False hides it as well. It matters only when the
  /// overflow button has no size.
  final bool squeezesLast;

  /// Whether the overflow button is there when every child fits, too, as for a
  /// menu that always has some commands in it.
  final bool alwaysShowsOverflow;

  @override
  State<RawToolbarOverflow> createState() => _RawToolbarOverflowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      )
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0))
      ..add(
        FlagProperty(
          'squeezesLast',
          value: squeezesLast,
          ifFalse: 'folds the last',
        ),
      )
      ..add(
        FlagProperty(
          'alwaysShowsOverflow',
          value: alwaysShowsOverflow,
          ifTrue: 'always shows the overflow button',
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(int index)>.has(
          'isSeparator',
          isSeparator,
        ),
      )
      ..add(
        ObjectFlagProperty<int Function(int index)>.has(
          'priorityOf',
          priorityOf,
        ),
      );
  }
}

class _RawToolbarOverflowState extends State<RawToolbarOverflow> {
  // Which children the last layout kept in the line; all until one is laid
  // out.
  List<bool>? _kept;
  final _line = GlobalKey();
  final _more = FocusNode(
    debugLabel: 'RawToolbarOverflow more',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  void _laidOut(List<bool> kept) {
    if (listEquals(kept, _kept)) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || listEquals(kept, _kept)) return;
      final focused = _focusedChild();
      final handOver =
          focused != null && focused < kept.length && !kept[focused];
      setState(() => _kept = kept);
      // A control that folds with the focus in it hands the focus to the
      // overflow control, once that stands.
      if (handOver) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _more.descendants
              .where((node) => node.canRequestFocus)
              .firstOrNull
              ?.requestFocus();
        });
      }
    });
  }

  // The index of the child with the focus in it, if one has.
  int? _focusedChild() {
    final line = _line.currentContext?.findRenderObject();
    RenderObject? at = FocusManager.instance.primaryFocus?.context
        ?.findRenderObject();
    RenderObject? below;
    while (at != null && at != line) {
      below = at;
      at = at.parent;
    }
    if (at == null || below is! RenderBox) return null;
    final index = (line! as _RenderOverflowLine).getChildrenAsList().indexOf(
      below,
    );
    return index < 0 ? null : index;
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.children;
    final n = children.length;
    final separator = widget.isSeparator;
    final rank = widget.priorityOf;
    final kept = _kept;
    bool isSeparator(int i) => separator?.call(i) ?? false;
    final bool Function(int i) stands;
    var hidden = <int>[];
    final bool folded;
    if (rank == null) {
      // The first of them, as many as the line showed.
      final shown = math.min(kept?.where((k) => k).length ?? n, n);
      stands = (i) => i < shown;
      var head = shown;
      while (head < n && isSeparator(head)) {
        head++;
      }
      hidden = [for (var i = head; i < n; i++) i];
      folded = shown < n;
    } else {
      // Those the line kept, wherever they stand. A separator between two
      // folded controls goes with them; one at either end of them doesn't,
      // nor the second of two that folding brought together.
      stands = (i) => kept == null || i < kept.length && kept[i];
      for (var i = 0; i < n; i++) {
        if (stands(i)) continue;
        if (isSeparator(i) && (hidden.isEmpty || isSeparator(hidden.last))) {
          continue;
        }
        hidden.add(i);
      }
      while (hidden.isNotEmpty && isSeparator(hidden.last)) {
        hidden.removeLast();
      }
      folded = hidden.isNotEmpty;
    }
    final always = widget.alwaysShowsOverflow;
    return _OverflowLine(
      key: _line,
      direction: widget.direction,
      spacing: widget.spacing,
      separators: [for (var i = 0; i < n; i++) isSeparator(i)],
      ranks: rank == null
          ? null
          : [for (var i = 0; i < n; i++) isSeparator(i) ? 0 : rank(i)],
      squeezesLast: widget.squeezesLast,
      always: always,
      textDirection: Directionality.of(context),
      onLaidOut: _laidOut,
      children: [
        for (final (i, child) in children.indexed)
          ExcludeFocus(
            // A child is known by its own key, so it keeps its state as one
            // comes or goes before it.
            key: child.key == null ? null : ValueKey<Key>(child.key!),
            excluding: !stands(i),
            child: child,
          ),
        Focus(
          focusNode: _more,
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          descendantsAreFocusable: folded || always,
          descendantsAreTraversable: folded || always,
          child: widget.overflowBuilder(context, hidden),
        ),
      ],
    );
  }
}

class _OverflowLine extends MultiChildRenderObjectWidget {
  const _OverflowLine({
    required this.direction,
    required this.spacing,
    required this.separators,
    required this.ranks,
    required this.squeezesLast,
    required this.always,
    required this.textDirection,
    required this.onLaidOut,
    super.key,
    required super.children,
  });

  final Axis direction;
  final double spacing;
  final List<bool> separators;
  final List<int>? ranks;
  final bool squeezesLast;
  final bool always;
  final TextDirection textDirection;
  final ValueChanged<List<bool>> onLaidOut;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOverflowLine(
    direction: direction,
    spacing: spacing,
    separators: separators,
    ranks: ranks,
    squeezesLast: squeezesLast,
    always: always,
    textDirection: textDirection,
    onLaidOut: onLaidOut,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOverflowLine renderObject,
  ) {
    renderObject
      ..direction = direction
      ..spacing = spacing
      ..separators = separators
      ..ranks = ranks
      ..squeezesLast = squeezesLast
      ..always = always
      ..textDirection = textDirection
      ..onLaidOut = onLaidOut;
  }
}

class _OverflowParentData extends ContainerBoxParentData<RenderBox> {}

// What a layout of the line finds: which children it keeps, whether the
// overflow control stands, and where those that stand go.
typedef _LaidLine = ({
  Size size,
  List<bool> kept,
  bool more,
  List<(RenderBox, Offset)> placed,
});

class _RenderOverflowLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OverflowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OverflowParentData>
    implements RawPaintsNothing {
  _RenderOverflowLine({
    required this._direction,
    required this._spacing,
    required this._separators,
    required this._ranks,
    required this._squeezesLast,
    required this._always,
    required this._textDirection,
    required this.onLaidOut,
  });

  Axis _direction;
  set direction(Axis value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  List<bool> _separators;
  set separators(List<bool> value) {
    if (listEquals(value, _separators)) return;
    _separators = value;
    markNeedsLayout();
  }

  List<int>? _ranks;
  set ranks(List<int>? value) {
    if (listEquals(value, _ranks)) return;
    _ranks = value;
    markNeedsLayout();
  }

  bool _squeezesLast;
  set squeezesLast(bool value) {
    if (value == _squeezesLast) return;
    _squeezesLast = value;
    markNeedsLayout();
  }

  bool _always;
  set always(bool value) {
    if (value == _always) return;
    _always = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ValueChanged<List<bool>> onLaidOut;

  // Which of the children (the overflow control aside) stand in the line, and
  // whether the overflow control does.
  List<bool> _kept = const [];
  bool _more = true;

  bool get _horizontal => _direction == Axis.horizontal;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OverflowParentData) {
      child.parentData = _OverflowParentData();
    }
  }

  double _main(Size size) => _horizontal ? size.width : size.height;
  double _cross(Size size) => _horizontal ? size.height : size.width;

  // How many children fit in [room], an overflow control [more] long at the
  // end when they do not all fit.
  int _fit(List<double> extents, double more, double room) {
    final n = extents.length;
    var all = 0.0;
    for (var i = 0; i < n; i++) {
      all += extents[i] + (i > 0 ? _spacing : 0);
    }
    if (_always && more > 0) all += more + (n > 0 ? _spacing : 0);
    if (all <= room + precisionErrorTolerance) return n;
    // A control of no size takes no spacing either.
    var used = more > 0 ? more : -_spacing;
    var shown = 0;
    for (var i = 0; i < n; i++) {
      final next = used + extents[i] + _spacing;
      if (next > room + precisionErrorTolerance) break;
      used = next;
      shown++;
    }
    // A separator never ends the line before the overflow control.
    while (shown > 0 && shown <= _separators.length && _separators[shown - 1]) {
      shown--;
    }
    return shown;
  }

  bool _isSeparator(int i) => i < _separators.length && _separators[i];

  // Which children stand when the controls in [controls] do: a separator
  // while a control stands on both sides of it, the first of two.
  List<bool> _standing(List<bool> controls) {
    final n = controls.length;
    final stand = List.filled(n, false);
    final after = List.filled(n + 1, false);
    for (var i = n - 1; i >= 0; i--) {
      after[i] = after[i + 1] || !_isSeparator(i) && controls[i];
    }
    var control = false;
    for (var i = 0; i < n; i++) {
      if (_isSeparator(i)) {
        stand[i] = control && after[i + 1];
        if (stand[i]) control = false;
      } else if (controls[i]) {
        stand[i] = true;
        control = true;
      }
    }
    return stand;
  }

  // Which children stand in [room] by rank: the lowest folds first, and of
  // two of the same rank the later one; an overflow control [more] long at
  // the end once one has folded.
  List<bool> _fitByRank(
    List<double> extents,
    double more,
    double room,
    List<int> ranks,
  ) {
    final n = extents.length;
    double along(List<bool> stand, bool folded) {
      final control = (folded || _always) && more > 0;
      var sum = control ? more : 0.0;
      var count = control ? 1 : 0;
      for (var i = 0; i < n; i++) {
        if (!stand[i]) continue;
        sum += extents[i];
        count++;
      }
      return sum + _spacing * math.max(0, count - 1);
    }

    final all = List.filled(n, true);
    if (along(all, false) <= room + precisionErrorTolerance) return all;
    final controls = [for (var i = 0; i < n; i++) !_isSeparator(i)];
    var stand = _standing(controls);
    if (along(stand, false) <= room + precisionErrorTolerance) return stand;
    final order = [
      for (var i = 0; i < n; i++)
        if (controls[i]) i,
    ]..sort((a, b) => ranks[a] != ranks[b] ? ranks[a] - ranks[b] : b - a);
    for (final i in order) {
      controls[i] = false;
      stand = _standing(controls);
      if (along(stand, true) <= room + precisionErrorTolerance) break;
    }
    return stand;
  }

  _LaidLine _lay(BoxConstraints constraints, {required bool dry}) {
    final children = getChildrenAsList();
    if (children.isEmpty) {
      return (
        size: constraints.smallest,
        kept: const [],
        more: false,
        placed: const [],
      );
    }
    final more = children.last;
    final items = children.sublist(0, children.length - 1);
    // Each child at its own size, told the room the line has: with no widest
    // width a button of the design system's own cap wraps in a line with room
    // to spare.
    final loose = constraints.loosen();
    Size lay(RenderBox child) => dry
        ? child.getDryLayout(loose)
        : (child..layout(loose, parentUsesSize: true)).size;
    final sizes = [for (final child in items) lay(child)];
    final moreSize = lay(more);
    final room = _horizontal ? constraints.maxWidth : constraints.maxHeight;
    // As long as the line, a child may have been squeezed into it: what it
    // wants to be is longer than the room then.
    double extent(int i) {
      final along = _main(sizes[i]);
      if (_squeezesLast || along < room - precisionErrorTolerance) return along;
      final across = _horizontal ? loose.maxHeight : loose.maxWidth;
      return math.max(along, _along(items[i], across));
    }

    final extents = [for (var i = 0; i < items.length; i++) extent(i)];
    final ranks = _ranks;
    final List<bool> kept;
    final bool stands;
    if (ranks == null || ranks.length != items.length) {
      final shown = _fit(extents, _main(moreSize), room);
      kept = [for (var i = 0; i < items.length; i++) i < shown];
      stands = _always || shown < items.length;
    } else {
      kept = _fitByRank(extents, _main(moreSize), room, ranks);
      // A separator dropped from an end of the line folds nothing.
      stands =
          _always ||
          [
            for (var i = 0; i < items.length; i++)
              if (!kept[i] && !_isSeparator(i)) i,
          ].isNotEmpty;
    }
    var along = 0.0;
    var cross = 0.0;
    var count = 0;
    for (var i = 0; i < items.length; i++) {
      if (!kept[i]) continue;
      along += _main(sizes[i]) + (count > 0 ? _spacing : 0);
      cross = math.max(cross, _cross(sizes[i]));
      count++;
    }
    if (stands && _main(moreSize) > 0) {
      along += _main(moreSize) + (count > 0 ? _spacing : 0);
      cross = math.max(cross, _cross(moreSize));
    }
    final size = constraints.constrain(
      _horizontal ? Size(along, cross) : Size(cross, along),
    );
    final rtl = _horizontal && _textDirection == TextDirection.rtl;
    final placed = <(RenderBox, Offset)>[];
    var at = 0.0;
    void place(RenderBox child, Size s) {
      final across = (_cross(size) - _cross(s)) / 2;
      final from = rtl ? size.width - at - s.width : at;
      placed.add((
        child,
        _horizontal ? Offset(from, across) : Offset(across, from),
      ));
      at += _main(s) + _spacing;
    }

    for (var i = 0; i < items.length; i++) {
      if (kept[i]) place(items[i], sizes[i]);
    }
    if (stands) place(more, moreSize);
    return (size: size, kept: kept, more: stands, placed: placed);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, dry: true).size;

  @override
  void performLayout() {
    final laid = _lay(constraints, dry: false);
    size = laid.size;
    if (childCount == 0) return;
    _kept = laid.kept;
    _more = laid.more;
    for (final child in getChildrenAsList()) {
      (child.parentData! as _OverflowParentData).offset = Offset.zero;
    }
    for (final (child, offset) in laid.placed) {
      (child.parentData! as _OverflowParentData).offset = offset;
    }
    onLaidOut(laid.kept);
  }

  // The highest line of text of the children that stand, as a Wrap's.
  double? _baseline(
    Iterable<(RenderBox, Offset)> placed,
    double? Function(RenderBox child) of,
  ) {
    double? highest;
    for (final (child, offset) in placed) {
      final at = of(child);
      if (at == null) continue;
      highest = math.min(highest ?? double.infinity, at + offset.dy);
    }
    return highest;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _baseline([
    for (final child in _visible)
      (child, (child.parentData! as _OverflowParentData).offset),
  ], (child) => child.getDistanceToActualBaseline(baseline));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _baseline(
    _lay(constraints, dry: true).placed,
    (child) => child.getDryBaseline(constraints.loosen(), baseline),
  );

  // Along the line: every child at its widest, and the overflow control where
  // it always stands, or, at the least, that alone.
  double _intrinsicAlong(double cross, {required bool least}) {
    final children = getChildrenAsList();
    if (children.isEmpty) return 0;
    if (least) return _along(children.last, cross);
    final items = children.sublist(0, children.length - 1);
    final more = _always ? _along(children.last, cross) : 0.0;
    final count = items.length + (more > 0 ? 1 : 0);
    return items.fold(more, (sum, c) => sum + _along(c, cross)) +
        _spacing * math.max(0, count - 1);
  }

  // How long [child] wants to be.
  double _along(RenderBox child, double across) => _horizontal
      ? child.getMaxIntrinsicWidth(across)
      : child.getMaxIntrinsicHeight(across);

  double _intrinsicAcross() => getChildrenAsList().fold(
    0.0,
    (m, c) => math.max(
      m,
      _horizontal
          ? c.getMaxIntrinsicHeight(double.infinity)
          : c.getMaxIntrinsicWidth(double.infinity),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _horizontal ? _intrinsicAlong(height, least: true) : _intrinsicAcross();

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _horizontal ? _intrinsicAlong(height, least: false) : _intrinsicAcross();

  @override
  double computeMinIntrinsicHeight(double width) =>
      _horizontal ? _intrinsicAcross() : _intrinsicAlong(width, least: true);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _horizontal ? _intrinsicAcross() : _intrinsicAlong(width, least: false);

  // The children in the line, and the overflow control while it shows.
  List<RenderBox> get _visible {
    final children = getChildrenAsList();
    if (children.isEmpty) return const [];
    final n = children.length - 1;
    final kept = _kept;
    return [
      for (var i = 0; i < n; i++)
        if (i < kept.length && kept[i]) children[i],
      if (_more || kept.length != n) children.last,
    ];
  }

  @override
  bool paintsChild(RenderBox child) => _visible.contains(child);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _visible) {
      final data = child.parentData! as _OverflowParentData;
      context.paintChild(child, data.offset + offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _visible.reversed) {
      final data = child.parentData! as _OverflowParentData;
      final hit = result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    _visible.forEach(visitor);
  }
}
