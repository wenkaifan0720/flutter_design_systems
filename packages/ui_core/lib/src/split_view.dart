/// A resizable split, headless: two panes and a divider between them that a
/// drag, the arrows (a [RawValueHandle]) and a screen reader's slider
/// move, and Enter collapses the first pane and brings it back. Nest one
/// in another for three or more panes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'value_handle.dart';

/// Builds a split view's divider for its [states] (focused while the
/// keyboard is on it, hovered, pressed while dragged).
///
/// {@category Layout}
typedef RawDividerBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Axis axis,
);

/// [first] and [second] side by side (or stacked, [axis] vertical), split
/// at [fraction] of the room (the first pane's share).
///
/// ```dart
/// RawSplitView(
///   first: const SizedBox(),
///   second: const SizedBox(),
///   dividerBuilder: (context, states, axis) =>
///       const ColoredBox(color: Color(0xFFDDDDDD)),
/// )
/// ```
///
/// {@category Layout}
class RawSplitView extends StatefulWidget {
  /// A split of [first] and [second].
  const RawSplitView({
    super.key,
    required this.first,
    required this.second,
    required this.dividerBuilder,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.dividerThickness = 1,
    this.hitExtent = 12,
    this.step = 0.02,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(fraction == null || (fraction >= 0 && fraction <= 1)),
       assert(initialFraction >= 0 && initialFraction <= 1),
       assert(minFirst >= 0 && minSecond >= 0),
       assert(dividerThickness >= 0 && hitExtent >= 0),
       assert(step > 0);

  /// The first pane (the start side, or the top).
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Paints the divider (its [dividerThickness] across the run).
  final RawDividerBuilder dividerBuilder;

  /// Side by side ([Axis.horizontal]) or stacked.
  final Axis axis;

  /// The first pane's share, when the app holds it; null: the view holds
  /// it, from [initialFraction].
  final double? fraction;

  /// Where a view that holds its own share starts.
  final double initialFraction;

  /// A drag's, a key's or a screen reader's new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least size.
  final double minFirst;

  /// The second pane's least size.
  final double minSecond;

  /// The divider's thickness in the layout.
  final double dividerThickness;

  /// The divider's pointer target across the run (over both panes' edges).
  final double hitExtent;

  /// An arrow's change in share.
  final double step;

  /// What a screen reader calls the divider; null:
  /// [RawWidgetsLocalizations.splitViewHandleLabel].
  final String? semanticLabel;

  /// The divider's focus.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the divider takes focus when it first appears.
  final bool autofocus;

  @override
  State<RawSplitView> createState() => _RawSplitViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawDividerBuilder>.has(
          'dividerBuilder',
          dividerBuilder,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: 0.5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(
        DoubleProperty('dividerThickness', dividerThickness, defaultValue: 1),
      )
      ..add(DoubleProperty('hitExtent', hitExtent, defaultValue: 12))
      ..add(DoubleProperty('step', step, defaultValue: 0.02))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawSplitViewState extends State<RawSplitView> {
  late double _own = widget.initialFraction;
  double? _restore;
  bool _dragging = false;

  double get _fraction => widget.fraction ?? _own;

  void _set(double f) {
    if (widget.fraction == null) setState(() => _own = f);
    widget.onChanged?.call(f);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.axis == Axis.horizontal;
    final rtl = horizontal && Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final total =
            (horizontal ? box.maxWidth : box.maxHeight) -
            widget.dividerThickness;
        final lo = total <= 0 ? 0.0 : (widget.minFirst / total).clamp(0.0, 1.0);
        final hi = total <= 0
            ? 1.0
            : (1 - widget.minSecond / total).clamp(lo, 1.0);
        final f = _fraction.clamp(lo, hi);
        final a = total * f;
        final d = widget.dividerThickness;
        final hit = widget.hitExtent < d ? d : widget.hitExtent;

        // Places a child along the run from [start] for [extent] (mirrored
        // right to left).
        Widget place(double start, double extent, Widget child) {
          final from = rtl ? total + d - start - extent : start;
          return horizontal
              ? Positioned(
                  left: from,
                  width: extent,
                  top: 0,
                  bottom: 0,
                  child: child,
                )
              : Positioned(
                  top: start,
                  height: extent,
                  left: 0,
                  right: 0,
                  child: child,
                );
        }

        void drag(DragUpdateDetails details) {
          if (total <= 0) return;
          var delta = details.primaryDelta ?? 0;
          if (rtl) delta = -delta;
          _set((_fraction.clamp(lo, hi) + delta / total).clamp(lo, hi));
        }

        final resize = horizontal
            ? SystemMouseCursors.resizeLeftRight
            : SystemMouseCursors.resizeUpDown;
        final handle = RawValueHandle(
          value: f,
          min: lo,
          max: hi,
          step: widget.step,
          axis: widget.axis,
          growsToward: VerticalDirection.down,
          dragging: _dragging,
          minimumSize: Size.zero,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          // A divider resizes the panes: the resize cursor along its axis.
          mouseCursor: resize,
          semanticLabel:
              widget.semanticLabel ??
              RawWidgetsLocalizations.of(context).splitViewHandleLabel,
          onChanged: (v) {
            _restore = null;
            _set(v);
          },
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent ||
                event.logicalKey != LogicalKeyboardKey.enter) {
              return KeyEventResult.ignored;
            }
            final back = _restore;
            if (back != null) {
              _restore = null;
              _set(back.clamp(lo, hi));
            } else if (f > lo) {
              _restore = f;
              _set(lo);
            }
            return KeyEventResult.handled;
          },
          builder: (context, states) => SizedBox.expand(
            child: Center(
              child: SizedBox(
                width: horizontal ? d : null,
                height: horizontal ? null : d,
                child: widget.dividerBuilder(context, states, widget.axis),
              ),
            ),
          ),
        );

        return Stack(
          children: [
            place(0, a, widget.first),
            place(a + d, total - a, widget.second),
            place(
              a + d / 2 - hit / 2,
              hit,
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: horizontal
                    ? (_) => setState(() => _dragging = true)
                    : null,
                onHorizontalDragUpdate: horizontal ? drag : null,
                onHorizontalDragEnd: horizontal
                    ? (_) => setState(() => _dragging = false)
                    : null,
                onHorizontalDragCancel: horizontal
                    ? () => setState(() => _dragging = false)
                    : null,
                onVerticalDragStart: horizontal
                    ? null
                    : (_) => setState(() => _dragging = true),
                onVerticalDragUpdate: horizontal ? null : drag,
                onVerticalDragEnd: horizontal
                    ? null
                    : (_) => setState(() => _dragging = false),
                onVerticalDragCancel: horizontal
                    ? null
                    : () => setState(() => _dragging = false),
                child: handle,
              ),
            ),
            // While the divider is dragged, the resize cursor over both
            // panes too: a quick hand is past the divider until a frame
            // brings it, and the cursor holds, as RawRangeSlider's track
            // holds grabbing. Letting the pointer through; deferring at
            // rest.
            Positioned.fill(
              child: MouseRegion(
                opaque: false,
                cursor: _dragging ? resize : MouseCursor.defer,
              ),
            ),
          ],
        );
      },
    );
  }
}
