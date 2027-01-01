import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawTree, RawTreeController, RawTreeRow;

import 'cut_words.dart' show CutWords;
import 'float.dart' show MenuChevron;
import 'glass.dart';
import 'lists.dart' show TreeListRow, treeRoomOf;
import 'row_picture.dart';
import 'run.dart' show Moves;
import 'sizes.dart';
import 'tones.dart';
import 'squircle.dart';
import 'window_active.dart' show calmAt;

const _white = Color(0xFFFFFFFF);

/// Nodes that hold other nodes, opened and closed in place, as Apple's outline: SwiftUI's `OutlineGroup` in a list on a phone and an iPad,
/// AppKit's outline view with a Mac's sizes.
///
/// On a phone or an iPad it lies in a [GlassListSection] as the section's rows do: each node is a row of the list, set in by 20 points a
/// level, its picture ([iconOf]) before its words in the accent, a chevron at its end that turns down as it opens. The chosen node is grey
/// on a phone; on an iPad it lies on the accent with white words, grey in a split view's column that is not in use. With a Mac's sizes ([GlassDevice]) its rows are AppKit's: 24 high, the chevron
/// first and the picture after it, 12 points a level, and the chosen node on a capsule of the accent while the tree has the keyboard, grey
/// while it hasn't. A node opened brings its rows in fading, as the rows under it move down; closed, they fade as the rows under it move up.
///
/// A tap or a click chooses a node and opens or closes it; a node with nothing under it is chosen and handed to [onActivate]. With the
/// keyboard the tree is one stop: Up and Down go through its rows, Right opens a node or steps into it and Left closes it or steps out
/// (mirrored right to left), Home and End go to the ends, Space chooses, Enter activates, and `*` opens every sibling. A screen reader
/// hears each row's level and place and whether it is open. The [controller] holds the nodes and which are open and chosen. Needs a
/// [GlassScope] above it.
///
/// ```dart
/// GlassListSection(
///   header: const Text('Files'),
///   children: [
///     GlassTree<String>(
///       controller: files,
///       labelOf: (name) => name,
///       iconOf: (name) => Icon(files.hasChildren(name) ? Symbols.folder : Symbols.draft),
///     ),
///   ],
/// )
/// ```
class GlassTree<T extends Object> extends StatefulWidget {
  /// Creates a tree of [controller]'s nodes.
  const GlassTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.brightness,
  });

  /// The nodes, which are open and which are chosen.
  final RawTreeController<T> controller;

  /// A node's words, which a screen reader says too.
  final String Function(T node) labelOf;

  /// A node's picture before its words, mostly an [Icon]; none when null or where it gives null.
  final Widget? Function(T node)? iconOf;

  /// Called with a node with nothing under it that is tapped, clicked or given Enter.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('controller', controller))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }

  @override
  State<GlassTree<T>> createState() => _GlassTreeState<T>();
}

// Rows going away under the row before them: they fade as the rows under them move up.
class _Going<T extends Object> {
  _Going(this.rows, this.motion, {required this.last});

  final List<RawTreeRow<T>> rows;
  final AnimationController motion;

  // Whether they ended the tree.
  final bool last;
}

class _GlassTreeState<T extends Object> extends State<GlassTree<T>>
    with TickerProviderStateMixin {
  // As a disclosure's rows: critically damped, 0.3 s.
  static final _spring = SpringDescription(
    mass: 1,
    stiffness: math.pow(2 * math.pi / .3, 2).toDouble(),
    damping: 2 * 2 * math.pi / .3,
  );
  static const _near = Tolerance(distance: .002, velocity: .02);

  late List<RawTreeRow<T>> _was = widget.controller.rows;
  // The rows that have just come, and those going under each row that stays.
  final _coming = <T>{};
  final _going = <T, _Going<T>>{};
  // Each shown node's place, for the rows' first and last.
  List<RawTreeRow<T>>? _indexed;
  var _at = <T, int>{};
  // Whether the keyboard is in the tree: a Mac's chosen node is on the accent then.
  bool _keys = false;
  // Whether anything may move, as known at the last build.
  bool _still = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(GlassTree<T> old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_changed);
    widget.controller.addListener(_changed);
    _was = widget.controller.rows;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    for (final g in _going.values) {
      g.motion.dispose();
    }
    super.dispose();
  }

  void _changed() {
    final now = widget.controller.rows;
    _coming.clear();
    if (_still) {
      _was = now;
      return;
    }
    final before = {for (final r in _was) r.node},
        after = {for (final r in now) r.node};
    for (final r in now) {
      if (!before.contains(r.node)) _coming.add(r.node);
    }
    T? anchor;
    var block = <RawTreeRow<T>>[];
    void flush({required bool last}) {
      final a = anchor;
      if (a != null && block.isNotEmpty) _go(a, block, last: last);
    }

    for (final r in _was) {
      if (after.contains(r.node)) {
        flush(last: false);
        anchor = r.node;
        block = [];
      } else {
        block.add(r);
      }
    }
    flush(last: true);
    _was = now;
  }

  void _go(T anchor, List<RawTreeRow<T>> rows, {required bool last}) {
    _going.remove(anchor)?.motion.dispose();
    final going = _Going<T>(
      rows,
      AnimationController(vsync: this, value: 1),
      last: last,
    );
    _going[anchor] = going;
    going.motion
        .animateWith(SpringSimulation(_spring, 1, 0, 0, tolerance: _near))
        .then((_) {
          if (!mounted || _going[anchor] != going) return;
          setState(() => _going.remove(anchor));
          going.motion.dispose();
        });
  }

  int _index(T node) {
    final rows = widget.controller.rows;
    if (!identical(rows, _indexed)) {
      _indexed = rows;
      _at = {for (final (i, r) in rows.indexed) r.node: i};
    }
    return _at[node] ?? 0;
  }

  // A Mac's press on a row: chosen, and handed on where nothing is under it.
  void _choose(T node) {
    final c = widget.controller;
    c.select(node);
    if (!c.hasChildren(node)) widget.onActivate?.call(node);
  }

  Widget _row(
    RawTreeRow<T> row, {
    required bool desk,
    required bool first,
    required bool last,
    Set<WidgetState> states = const {},
    bool live = true,
    bool ruled = true,
    VoidCallback? onTurn,
  }) {
    final c = widget.controller, node = row.node;
    final open = c.hasChildren(node) ? c.isExpanded(node) : null,
        icon = widget.iconOf?.call(node),
        label = widget.labelOf(node);
    if (desk) {
      return _DeskRow(
        depth: row.depth,
        label: label,
        icon: icon,
        open: open,
        selected: c.isSelected(node),
        keys: _keys,
        states: states,
        brightness: widget.brightness,
        onChoose: live ? () => _choose(node) : null,
        onTurn: open == null ? null : onTurn,
      );
    }
    return TreeListRow(
      first: first,
      last: last,
      depth: row.depth,
      title: Text(label),
      leading: icon,
      open: open,
      selected: c.isSelected(node),
      ruled: ruled,
      states: states,
      brightness: widget.brightness,
    );
  }

  @override
  Widget build(BuildContext context) {
    final desk = macSizesAt(context), c = widget.controller;
    _still = Moves.of(context) == Moves.none;
    final tree = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (on) {
        if (on != _keys) setState(() => _keys = on);
      },
      child: RawTree<T>(
        controller: c,
        labelOf: widget.labelOf,
        onActivate: widget.onActivate,
        semanticLabel: widget.semanticLabel,
        mouseCursor: SystemMouseCursors.click,
        rowBuilder: (context, item) {
          final node = item.row.node, i = _index(node);
          final going = _going[node];
          return _Motion(
            coming: _coming.contains(node),
            going: going?.motion,
            gone: going == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final r in going.rows)
                        _row(
                          r,
                          desk: desk,
                          first: false,
                          last: going.last && r == going.rows.last,
                          live: false,
                        ),
                    ],
                  ),
            child: _row(
              item.row,
              desk: desk,
              first: i == 0,
              last: i == c.rows.length - 1,
              states: item.states,
              onTurn: item.toggle,
              ruled:
                  i + 1 == c.rows.length || !c.isSelected(c.rows[i + 1].node),
            ),
          );
        },
      ),
    );
    return desk ? Padding(padding: treeRoomOf(context), child: tree) : tree;
  }
}

// A row that comes in fading as the rows under it move down, and, under it, the rows going away while they fade and those under them move
// up. Built the same way whether or not anything moves, so that the row keeps its state.
class _Motion extends StatefulWidget {
  const _Motion({
    required this.coming,
    required this.going,
    required this.gone,
    required this.child,
  });

  final bool coming;
  final Animation<double>? going;
  final Widget? gone;
  final Widget child;

  @override
  State<_Motion> createState() => _MotionState();
}

class _MotionState extends State<_Motion> with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    value: widget.coming ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.coming) {
      _in.animateWith(
        SpringSimulation(
          _GlassTreeState._spring,
          0,
          1,
          0,
          tolerance: _GlassTreeState._near,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  static Widget _shown(Animation<double> by, Widget child) => AnimatedBuilder(
    animation: by,
    child: child,
    builder: (context, child) {
      final shown = clampDouble(by.value, 0, 1);
      return ClipRect(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          heightFactor: shown,
          child: Opacity(opacity: shown, child: child),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final going = widget.going, gone = widget.gone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _shown(_in, widget.child),
        if (going != null && gone != null)
          ExcludeSemantics(child: IgnorePointer(child: _shown(going, gone))),
      ],
    );
  }
}

// AppKit's outline row: 24 high at 13 points; the chevron in a column of 13 that starts 12 in, the picture's column of 16 two after it,
// the words 6.5 after that, all of it 12 further in a level; the chosen node on a capsule 10 in from each side, of the accent with white
// words while the tree has the keyboard and grey with the ink while it hasn't. As AppKit's, a press chooses the row at once and only the
// chevron opens and closes it; the chosen row follows the keys.
class _DeskRow extends StatefulWidget {
  const _DeskRow({
    required this.depth,
    required this.label,
    required this.icon,
    required this.open,
    required this.selected,
    required this.keys,
    required this.states,
    required this.brightness,
    this.onChoose,
    this.onTurn,
  });

  // Chooses the row; null in rows going away.
  final VoidCallback? onChoose;

  // Opens or closes it; null in a row with nothing under it.
  final VoidCallback? onTurn;

  final int depth;
  final String label;
  final Widget? icon;
  final bool? open;
  final bool selected, keys;
  final Set<WidgetState> states;
  final Brightness? brightness;

  @override
  State<_DeskRow> createState() => _DeskRowState();
}

class _DeskRowState extends State<_DeskRow>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    value: widget.open ?? false ? 1 : 0,
  );

  // Whether the press going on began on the chevron.
  bool _onChevron = false;

  @override
  void didUpdateWidget(_DeskRow old) {
    super.didUpdateWidget(old);
    final focused = widget.states.contains(WidgetState.focused);
    if (focused &&
        !old.states.contains(WidgetState.focused) &&
        !widget.selected) {
      // The keys moved here: the row is chosen, as AppKit's outline moves its selection.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChoose?.call();
      });
    }
    final open = widget.open ?? false;
    if (open == (old.open ?? false)) return;
    if (Moves.of(context) == Moves.none) {
      _turn.value = open ? 1 : 0;
    } else {
      _turn.animateWith(
        SpringSimulation(
          _GlassTreeState._spring,
          _turn.value,
          open ? 1 : 0,
          _turn.velocity,
          tolerance: _GlassTreeState._near,
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body),
        rtl = Directionality.of(context) == TextDirection.rtl,
        icon = widget.icon;
    const shape = GlassRoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    );
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(const Color(0xFF000000), _white, dark)!,
            lit = widget.selected && widget.keys && !calmAt(context);
        // As AppKit's outline in a window's content, not a sidebar's: the chosen node lies on
        // the deeper accent of a list's row there, its words stay regular and the pictures are
        // grey until it is chosen.
        final fill = !widget.selected
            ? null
            : lit
            ? accentRow(context, dark, strong)
            : ink.withValues(alpha: dark > .5 ? .12 : .1);
        final words = lit ? _white : ink.withValues(alpha: .85),
            mark = lit ? _white : ink.withValues(alpha: .7);
        final chevron = AnimatedBuilder(
          animation: _turn,
          builder: (context, child) => Transform.rotate(
            angle: _turn.value * math.pi / 2 * (rtl ? -1 : 1),
            child: child,
          ),
          child: MenuChevron(
            way: AxisDirection.right,
            color: mark,
            height: 6.5,
            weight: 1.7,
          ),
        );
        final row = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: fill, shape: shape),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(24, size * 1.2 + 8),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 2 + 12.0 * widget.depth,
                  end: 8,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 13,
                      child: switch (widget.onTurn) {
                        null when widget.open == null => null,
                        null => Center(child: chevron),
                        final turn => Listener(
                          onPointerDown: (_) => _onChevron = true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: turn,
                            child: Center(child: chevron),
                          ),
                        ),
                      },
                    ),
                    const SizedBox(width: 2),
                    SizedBox(
                      width: 16,
                      child: icon == null
                          ? null
                          : Center(
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: 15,
                                  color: lit
                                      ? _white
                                      : ink.withValues(
                                          alpha: dark > .5 ? .55 : .5,
                                        ),
                                ),
                                child: RowPicture(child: icon),
                              ),
                            ),
                    ),
                    const SizedBox(width: 6.5),
                    Expanded(
                      child: CutWords(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: size,
                            height: 1.2,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: words,
                            fontWeight: FontWeight.w400,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final choose = widget.onChoose;
        if (choose == null) return row;
        // The press chooses the row as it goes down; the tap the button under it would take is kept here, so that only the chevron opens.
        return Builder(
          builder: (inner) => Listener(
            onPointerDown: (event) {
              if (_onChevron) {
                _onChevron = false;
              } else if (event.buttons == kPrimaryButton) {
                Focus.maybeOf(inner)?.requestFocus();
                choose();
              }
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: row,
            ),
          ),
        );
      },
    );
  }
}
