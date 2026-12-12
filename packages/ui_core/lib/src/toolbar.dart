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
/// control that offers them. It shows only while one is folded.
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
        ObjectFlagProperty<bool Function(int index)>.has(
          'isSeparator',
          isSeparator,
        ),
      );
  }
}

class _RawToolbarOverflowState extends State<RawToolbarOverflow> {
  // How many children the last layout showed; all until one is laid out.
  int? _shown;

  void _laidOut(int shown) {
    if (shown == _shown) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && shown != _shown) setState(() => _shown = shown);
    });
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.children;
    final n = children.length;
    final shown = math.min(_shown ?? n, n);
    final separator = widget.isSeparator;
    var head = shown;
    while (head < n && (separator?.call(head) ?? false)) {
      head++;
    }
    final hidden = [for (var i = head; i < n; i++) i];
    return _OverflowLine(
      direction: widget.direction,
      spacing: widget.spacing,
      separators: [for (var i = 0; i < n; i++) separator?.call(i) ?? false],
      textDirection: Directionality.of(context),
      onLaidOut: _laidOut,
      children: [
        for (final (i, child) in children.indexed)
          ExcludeFocus(excluding: i >= shown, child: child),
        ExcludeFocus(
          excluding: shown >= n,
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
    required this.textDirection,
    required this.onLaidOut,
    required super.children,
  });

  final Axis direction;
  final double spacing;
  final List<bool> separators;
  final TextDirection textDirection;
  final ValueChanged<int> onLaidOut;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOverflowLine(
    direction: direction,
    spacing: spacing,
    separators: separators,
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

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ValueChanged<int> onLaidOut;

  // How many of the children (the overflow control aside) stand in the line.
  int _shown = 0;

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
    var used = more;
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
    final shown = _fit(
      [for (final s in sizes) _main(s)],
      _main(moreSize),
      room,
    );
    final folded = shown < items.length;
    var along = 0.0;
    var cross = 0.0;
    for (var i = 0; i < shown; i++) {
      along += _main(sizes[i]) + (i > 0 ? _spacing : 0);
      cross = math.max(cross, _cross(sizes[i]));
    }
    if (folded) {
      along += _main(moreSize) + (shown > 0 ? _spacing : 0);
      cross = math.max(cross, _cross(moreSize));
    }
    final size = constraints.constrain(
      _horizontal ? Size(along, cross) : Size(cross, along),
    );
    if (!dry) {
      _shown = shown;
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
        if (i < shown) {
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
      onLaidOut(shown);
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
    double along(RenderBox c) => _horizontal
        ? c.getMaxIntrinsicWidth(cross)
        : c.getMaxIntrinsicHeight(cross);
    if (least) return along(children.last);
    final items = children.sublist(0, children.length - 1);
    return items.fold(0.0, (sum, c) => sum + along(c)) +
        _spacing * math.max(0, items.length - 1);
  }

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
    return [
      for (var i = 0; i < math.min(_shown, n); i++) children[i],
      if (_shown < n) children.last,
    ];
  }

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
