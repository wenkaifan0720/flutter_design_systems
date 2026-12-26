/// A toolbar, headless: one tab stop for a row (or column) of controls, the
/// arrows moving between them, as WAI-ARIA's toolbar; and a layout that folds
/// the controls that do not fit into one that holds them (a "More" button
/// and its menu), as Fluent 2's toolbar does.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'internal/toolbar_scope.dart';
import 'pressable.dart' show RawButton;
import 'roving_focus.dart' show RawRovingFocusGroup;
import 'roving_focus_intent.dart';
import 'toggle_group.dart' show RawSegmentedButton;

/// A toolbar: the controls in [child] share one tab stop, and the arrows
/// move between them, as WAI-ARIA's toolbar pattern and Radix's `Toolbar`.
///
/// - **One tab stop.** Tab reaches the toolbar once: on the control that
///   last had the focus in it, else its first enabled one. The next Tab
///   leaves the toolbar from wherever the focus is in it.
/// - **The arrows.** Along a horizontal [orientation] (the default), Right
///   moves to the next control and Left to the previous one (mirrored right
///   to left); along a vertical one, Down and Up. Home and End go to the
///   first and the last ([homeAndEnd]). The ends wrap round when [loop] is
///   true. Controls turned off (a [RawButton] with no `onPressed`) are passed
///   over.
/// - **Controls that take the arrows themselves keep them.** A text field
///   moves its caret, a slider its value. A roving group inside (a
///   [RawSegmentedButton] for bold, italic and underline) moves inside itself
///   and hands an arrow past its ends on to the toolbar.
///
/// The controls are whatever can take the focus under [child], in reading
/// order: the toolbar needs no item wrapper and no focus node from them, so
/// a design system's own buttons, toggles, split buttons and selects join it
/// as they are. It lays [child] out as given; [RawToolbarOverflow] is a
/// layout that folds what does not fit into a menu.
///
/// A screen reader hears one group named [semanticLabel] round the controls,
/// each with its own node. Flutter 3.47 has no toolbar role
/// (`SemanticsRole`), so it is a named group; the controls are read in
/// order.
///
/// Each arrow, Home and End is a [RawRovingFocusIntent], which an [Actions]
/// round the toolbar overrides; [shortcuts] changes the key bindings.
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
  /// A toolbar over the controls in [child].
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

  /// The controls, laid out by the caller.
  final Widget child;

  /// Which way the controls run, and so which arrows move between them:
  /// Right and Left for [Axis.horizontal] (the default), Down and Up for
  /// [Axis.vertical].
  final Axis orientation;

  /// Whether a move past the last control goes round to the first, and
  /// back. Defaults to true, as WAI-ARIA's example toolbar does.
  final bool loop;

  /// Whether Home and End go to the first and the last control. Defaults to
  /// true.
  final bool homeAndEnd;

  /// What a screen reader calls the toolbar ("Text formatting"); null: a
  /// group with no name.
  final String? semanticLabel;

  /// Which way Left and Right move; null: the ambient [Directionality].
  final TextDirection? textDirection;

  /// Each key and what it does; null: [RawRovingFocusGroup.defaultShortcuts]
  /// for [orientation], [homeAndEnd] and the reading direction.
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
  // The control that last had the focus: Tab's way back in.
  FocusNode? _last;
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
    if (focus != null && _isControl(focus)) _last = focus;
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

  // The control Tab enters on: the last focused, else the first.
  FocusNode? _entry() {
    final last = _last;
    if (last != null && _isControl(last)) return last;
    final controls = _controls();
    return controls.isEmpty ? null : controls.first;
  }

  FocusNode? _focused() {
    final focus = FocusManager.instance.primaryFocus;
    return focus != null && _isControl(focus) ? focus : null;
  }

  // Whether the focused control is a text entry: its arrows, Home and End
  // move its caret (the app's text editing shortcuts, above the toolbar's).
  bool _typing() =>
      _focused()?.context?.findAncestorStateOfType<EditableTextState>() != null;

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

// Reading order inside the toolbar with one stop: the focused control while
// the focus is in it (Tab leaves from there), else the entry. A group nested
// in it (a roving group's) stays only when it holds the stop.
class _ToolbarPolicy extends ReadingOrderTraversalPolicy {
  _ToolbarPolicy(this._toolbar);

  final _RawToolbarState _toolbar;

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final stop = _toolbar._isControl(currentNode)
        ? currentNode
        : _toolbar._entry();
    return super.sortDescendants(
      descendants.where(
        (node) =>
            node == stop ||
            (stop != null &&
                !node.canRequestFocus &&
                stop.ancestors.contains(node)),
      ),
      currentNode,
    );
  }
}

/// Builds the control that holds a [RawToolbarOverflow]'s folded children,
/// from their indexes in order.
///
/// {@category Controls}
typedef RawToolbarOverflowBuilder = Widget Function(
  BuildContext context,
  List<int> hidden,
);

/// Lays a toolbar's [children] along [direction] while they fit; once they
/// do not, the last ones leave the line and [overflowBuilder]'s control (a
/// "More" button that opens a menu of them) stands at its end instead, as
/// Fluent 2's toolbar folds its commands.
///
/// Whether they fit is measured, at their own size and [spacing] apart, so
/// they fold as the text grows (labels that fit at 1x fold at 2x) and
/// come back as the room does. A separator ([isSeparator]) never ends the
/// line before the overflow control: it folds with what follows it. The
/// folded children are gone from the screen, from the focus and from a
/// screen reader; [overflowBuilder] gets their indexes (separators at
/// their head dropped), once a layout has folded them, and builds the
/// control that offers them. It shows only while one is folded. A folded
/// control that had the focus hands it to the overflow control. An
/// overflow control of no size takes no room, nor the [spacing] before it:
/// for a design system that offers the folded children outside the line.
///
/// With [priorityOf] the children fold by rank, as iOS's bar buttons fold by
/// their visibility priority and Fluent 2's toolbar by its items' priority:
/// the lowest first wherever it stands, and of two of the same rank the
/// later one; what stays keeps its order.
///
/// Along a row the line runs in the reader's direction: right to left, the
/// first child stands at the right and the overflow control at the left.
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
  /// A line of [children] that folds into [overflowBuilder]'s control.
  const RawToolbarOverflow({
    super.key,
    required this.children,
    required this.overflowBuilder,
    this.direction = Axis.horizontal,
    this.spacing = 0,
    this.isSeparator,
    this.priorityOf,
    this.squeezesLast = true,
  }) : assert(spacing >= 0);

  /// The controls, in order.
  final List<Widget> children;

  /// Builds the control that holds the children that do not fit.
  final RawToolbarOverflowBuilder overflowBuilder;

  /// Which way the line runs. Defaults to [Axis.horizontal].
  final Axis direction;

  /// The gap between neighbours. Defaults to 0.
  final double spacing;

  /// Whether the child at an index is a separator (a rule between groups of
  /// controls), which never ends the line before the overflow control;
  /// null: none is.
  final bool Function(int index)? isSeparator;

  /// The rank of the child at an index: as the room runs out, the lowest
  /// rank folds first, and of two of the same rank the later one. A
  /// separator has none: it stands while controls stand on both sides of it.
  /// Null: the last children fold first.
  final int Function(int index)? priorityOf;

  /// Whether a child too wide for the line even alone stays in it, as wide as
  /// the line, where the overflow control takes no room there. False: it folds
  /// like the rest, and the line may stand empty. For an overflow control of no
  /// size, with what has folded offered outside the line. Defaults to true.
  final bool squeezesLast;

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
    return _OverflowLine(
      key: _line,
      direction: widget.direction,
      spacing: widget.spacing,
      separators: [for (var i = 0; i < n; i++) isSeparator(i)],
      ranks: rank == null
          ? null
          : [for (var i = 0; i < n; i++) isSeparator(i) ? 0 : rank(i)],
      squeezesLast: widget.squeezesLast,
      textDirection: Directionality.of(context),
      onLaidOut: _laidOut,
      children: [
        for (final (i, child) in children.indexed)
          ExcludeFocus(excluding: !stands(i), child: child),
        Focus(
          focusNode: _more,
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          descendantsAreFocusable: folded,
          descendantsAreTraversable: folded,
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
  final TextDirection textDirection;
  final ValueChanged<List<bool>> onLaidOut;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOverflowLine(
    direction: direction,
    spacing: spacing,
    separators: separators,
    ranks: ranks,
    squeezesLast: squeezesLast,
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
      ..textDirection = textDirection
      ..onLaidOut = onLaidOut;
  }
}

class _OverflowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderOverflowLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OverflowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OverflowParentData> {
  _RenderOverflowLine({
    required this._direction,
    required this._spacing,
    required this._separators,
    required this._ranks,
    required this._squeezesLast,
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
  bool _folded = true;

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
      final control = folded && more > 0;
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

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final children = getChildrenAsList();
    if (children.isEmpty) return constraints.smallest;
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
    final bool folded;
    if (ranks == null || ranks.length != items.length) {
      final shown = _fit(extents, _main(moreSize), room);
      kept = [for (var i = 0; i < items.length; i++) i < shown];
      folded = shown < items.length;
    } else {
      kept = _fitByRank(extents, _main(moreSize), room, ranks);
      // A separator dropped from an end of the line folds nothing.
      folded = [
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
    if (folded && _main(moreSize) > 0) {
      along += _main(moreSize) + (count > 0 ? _spacing : 0);
      cross = math.max(cross, _cross(moreSize));
    }
    final size = constraints.constrain(
      _horizontal ? Size(along, cross) : Size(cross, along),
    );
    if (!dry) {
      _kept = kept;
      _folded = folded;
      final rtl = _horizontal && _textDirection == TextDirection.rtl;
      var at = 0.0;
      void place(RenderBox child, Size s) {
        final across = (_cross(size) - _cross(s)) / 2;
        final from = rtl ? size.width - at - s.width : at;
        (child.parentData! as _OverflowParentData).offset = _horizontal
            ? Offset(from, across)
            : Offset(across, from);
        at += _main(s) + _spacing;
      }

      for (var i = 0; i < items.length; i++) {
        if (kept[i]) {
          place(items[i], sizes[i]);
        } else {
          (items[i].parentData! as _OverflowParentData).offset = Offset.zero;
        }
      }
      if (folded) {
        place(more, moreSize);
      } else {
        (more.parentData! as _OverflowParentData).offset = Offset.zero;
      }
      onLaidOut(kept);
    }
    return size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  // Along the line: every child at its widest, or, at the least, the
  // overflow control alone.
  double _intrinsicAlong(double cross, {required bool least}) {
    final children = getChildrenAsList();
    if (children.isEmpty) return 0;
    if (least) return _along(children.last, cross);
    final items = children.sublist(0, children.length - 1);
    return items.fold(0.0, (sum, c) => sum + _along(c, cross)) +
        _spacing * math.max(0, items.length - 1);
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
      if (_folded || kept.length != n) children.last,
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
