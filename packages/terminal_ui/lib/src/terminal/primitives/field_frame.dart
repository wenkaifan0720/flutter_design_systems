/// The frames a text field and a select share: three lines, the label cut
/// into the top one and the help or the error into the bottom one; or one
/// line, the label before the value in brackets.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import 'frame_edge.dart';
import 'list_open.dart';
import '../theme.dart';
import 'box.dart';
import 'control.dart';
import 'spring.dart';
import 'style_slots.dart';
import 'words.dart';

/// Frames a field's [child] (its one line) with [parts]' label and note.
///
/// The line goes heavy in the accent while [active], twice its stroke (as
/// Material's outline goes from 1 to 2 px), and stays one line: the input's
/// own cursor says where the keys are, and a doubled line is a pane's, for
/// the pane the keys are in. It draws in the danger colour while there is an
/// error. While the list the field opens is up, the
/// field stands on the list's raised background, its whole cells, so the two
/// read as one block. A note too long for the bottom line drops under the
/// frame, wrapped.
class TermFieldFrame extends StatefulWidget {
  /// A frame for [parts] round [child].
  const TermFieldFrame({
    super.key,
    required this.parts,
    required this.active,
    this.edge,
    this.lines = 1,
    this.grows = false,
    this.label,
    this.helper,
    this.error,
    this.style,
    required this.child,
  });

  /// The field's resolved style: its `shape`, `borderRadius` or `corners`
  /// drawn in place of the frame's corners, its `side` the line (thicker
  /// while focused, as Terminal's is), its size slots the frame's box and
  /// its `padding` the input's inset. Null: Terminal's frame.
  final RawStyleOf? style;

  /// The label shown in place of [parts]' text: a [Text]'s text is cut to
  /// the top line as the label's are; any other widget stands in the top
  /// line as laid out, the line cut round it.
  final Widget? label;

  /// The help shown in place of [parts]' text: a [Text] goes into the bottom
  /// line while it fits; any other widget stands under the frame.
  final Widget? helper;

  /// The error shown in place of [parts]' text, after the `✗`, as [helper]
  /// is.
  final Widget? error;

  /// The field's label, help and error, from a `RawInputDecorator`.
  final RawInputDecoratorDetails parts;

  /// Whether the field is the one being worked: focused, or its menu open.
  final bool active;

  /// The line's colour in place of the look's.
  final Color? edge;

  /// The lines of text inside the frame: one for a field, more for a
  /// text area.
  final int lines;

  /// Whether [child] may wrap onto more lines than [lines] (a date-time
  /// field's time under its day, the day broken at large text): the frame
  /// then grows by whole lines to hold it. Else [child] is held to [lines].
  final bool grows;

  /// The field's line: the input, or the chosen value.
  final Widget child;

  @override
  State<TermFieldFrame> createState() => _TermFieldFrameState();
}

class _TermFieldFrameState extends State<TermFieldFrame> {
  // A widget label's laid-out width, for the top line's cut round it.
  final _labelWidth = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _labelWidth.addListener(_relayout);
  }

  void _relayout() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _labelWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = widget.parts;
    final active = widget.active;
    final edge = widget.edge;
    final lines = widget.lines;
    final child = widget.child;
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    final direction = Directionality.of(context);
    final enabled = parts.enabled;
    final hasError = parts.hasError || widget.error != null && parts.isError;
    final raised = TermListOpen.of(context);
    final ownLabel = widget.label;
    final ownStyle = widget.style;
    final outline = ownStyle == null ? null : termOutlineOf(ownStyle);
    // The app's line read with the field's error and while it is off: a
    // plain one keeps the state's ink at its width ([termKeepsStateInk]).
    final line = ownStyle == null ? null : _lineStyle(ownStyle, parts);
    final side = line == null ? null : termSideGiven(line);
    final kept = line != null && termKeepsStateColor(line);
    final labelWords = ownLabel == null
        ? parts.labelText
        : termTextOf(ownLabel);
    final errorWords = widget.error == null
        ? parts.errorText
        : termTextOf(widget.error);
    final helperWords = widget.helper == null
        ? parts.helperText
        : termTextOf(widget.helper);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cw = grid.cellWidth;
        final lh = grid.lineHeight;
        // As wide as it is given, as a pane is: a field's frame ends on the
        // line its pane's, a banner's and a list's end on, never a part of
        // a cell short of them.
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : grid.cols(40);
        // Words in the frame's lines start two cells in and end two cells
        // before the far side.
        final room = math.max(0.0, width - cw * 4);
        final note = hasError
            ? errorWords == null
                  ? null
                  : '${context.termGlyphs.cross} $errorWords'
            : helperWords;
        final noteFits = note != null && grid.widthOf(note) <= room;
        TermGap gapOf(double words) => (
          start: cw * 1.5,
          end: math.min(cw * 2 + words + cw / 2, width - cw * 1.5),
        );
        TermGap gap(String text) => gapOf(grid.widthOf(text));
        // A label longer than the frame is cut to it with an ellipsis.
        final label = labelWords == null ? null : grid.fit(labelWords, room);
        // A widget label: laid out as given, the line cut round its width.
        final widgetLabel = ownLabel != null && labelWords == null;
        // The frame's box: as wide as it is given and the lines' height, or
        // the app's size; the input two cells in each side, or its padding.
        final box = ownStyle == null
            ? Size(width, lh * (lines + 2))
            : termControlSize(ownStyle, Size(width, lh * (lines + 2)));
        final inset = widget.style?.padding(direction);

        Widget line(Widget child, TextStyle style) => SizedBox(
          height: lh,
          child: DefaultTextStyle(
            style: style,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            child: child,
          ),
        );

        // The error ui_core announces, in the app's text style where it gave
        // a Text; any other widget, announced as it appears.
        final noteStyle = hasError
            ? theme.textStyle.copyWith(color: theme.danger)
            : theme.dimStyle;
        final Widget? error = switch (widget.error) {
          null => parts.error,
          final Text own when parts.error != null => DefaultTextStyle.merge(
            style: own.style,
            child: parts.error!,
          ),
          final own => Semantics(
            liveRegion: true,
            child: termLabel(context, own, style: noteStyle),
          ),
        };
        final noteWidget = hasError && error != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                // The mark on the note's first line, where a wrapped note
                // starts, as a terminal prints it.
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Text('${context.termGlyphs.cross} ')),
                  Flexible(child: error),
                ],
              )
            : widget.helper == null
            ? parts.helper
            : termLabel(context, widget.helper!, style: noteStyle);

        final frame = TermSpring(
          target: active ? 1 : 0,
          token: context.termTheme.motion.move,
          focus: true,
          builder: (context, t, child) => Stack(
            children: [
              // While the list is up, the field stands on its ground out to
              // where the list's frame has its outer edge, so the two read
              // as one block, edge on edge; its frame stays drawn on it.
              if (raised)
                Positioned(
                  left: termRaisedEdge(grid, stroke),
                  right: termRaisedEdge(grid, stroke),
                  top: lh / 2,
                  bottom: lh / 2,
                  child: termFrameBackground(
                    theme.surface,
                    rounded: theme.box.isRounded,
                    grid: grid,
                    inset: termRaisedEdge(grid, stroke),
                    outline: outline,
                  ),
                ),
              CustomPaint(
                painter: TermFramePainter(
                  box: theme.box,
                  glyphStyle: theme.textStyle,
                  grid: grid,
                  color: kept
                      ? _edgeColor(theme, parts, null, t)
                      : side?.color ?? _edgeColor(theme, parts, edge, t),
                  stroke:
                      (side == null
                          ? stroke
                          : side.style == BorderStyle.none
                          ? 0
                          : side.width) *
                      (1 + t.clamp(0.0, 1.0)),
                  outline: outline,
                  topGaps: [
                    if (label != null) gap(label),
                    if (widgetLabel && _labelWidth.value > 0)
                      gapOf(_labelWidth.value),
                  ],
                  bottomGaps: [if (noteFits) gap(note)],
                  textDirection: direction,
                ),
                child: child,
              ),
            ],
          ),
          child: SizedBox(
            width: box.width,
            height: widget.grows ? null : box.height,
            child: Stack(
              children: [
                // The label is words only: the control carries its name.
                if (label != null)
                  PositionedDirectional(
                    top: 0,
                    start: cw * 2,
                    end: cw * 2,
                    child: line(
                      ExcludeSemantics(
                        child: Text(
                          label,
                          style: ownLabel is Text ? ownLabel.style : null,
                        ),
                      ),
                      theme.textStyle.copyWith(
                        color: enabled ? theme.foreground : theme.rule,
                      ),
                    ),
                  ),
                if (widgetLabel)
                  PositionedDirectional(
                    top: 0,
                    start: cw * 2,
                    end: cw * 2,
                    height: lh,
                    child: ClipRect(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TermReportWidth(
                          width: _labelWidth,
                          child: termLabel(
                            context,
                            ownLabel,
                            style: theme.textStyle.copyWith(
                              color: enabled ? theme.foreground : theme.rule,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (noteFits && noteWidget != null)
                  PositionedDirectional(
                    bottom: 0,
                    start: cw * 2,
                    end: cw * 2,
                    child: line(noteWidget, noteStyle),
                  ),
                // The input over the whole frame, its words on the middle
                // line: a tap anywhere in the frame reaches it (three lines,
                // over a finger's floor), and a screen reader outlines the
                // frame.
                if (widget.grows)
                  _TermLinesFit(
                    key: _inputSlot,
                    minHeight: box.height,
                    lineHeight: lh,
                    // The frame's top and bottom lines round the input's.
                    margin: inset == null ? lh * 2 : 0,
                    child: Padding(
                      padding:
                          inset ??
                          EdgeInsetsDirectional.symmetric(horizontal: cw * 2),
                      child: child,
                    ),
                  )
                else if (inset == null)
                  PositionedDirectional(
                    key: _inputSlot,
                    top: 0,
                    bottom: 0,
                    start: cw * 2,
                    end: cw * 2,
                    child: child,
                  )
                else
                  Positioned(
                    key: _inputSlot,
                    top: inset.top,
                    bottom: inset.bottom,
                    left: inset.left,
                    right: inset.right,
                    child: child,
                  ),
              ],
            ),
          ),
        );
        // An app's size or target: what a tap reaches keeps the floor.
        final reach =
            ownStyle != null &&
                (termSizes(ownStyle) || ownStyle.tapTargetSize != null)
            ? TermTapTarget(
                alignment: AlignmentDirectional.topStart,
                size: ownStyle.tapTargetSize,
                child: frame,
              )
            : frame;
        // From the start, under a parent that sets the width too; a note
        // longer than the frame's foot under it. One shape with the note or
        // without, as with the note in the foot: the input in it stays where
        // it is.
        return Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          widthFactor: ownStyle != null && termSizes(ownStyle) ? 1 : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reach,
              if (!noteFits && noteWidget != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: cw * 2,
                    end: cw * 2,
                  ),
                  child: DefaultTextStyle(style: noteStyle, child: noteWidget),
                ),
            ],
          ),
        );
      },
    );
  }
}

// The input's place in the frame, kept as a label or a note comes and goes
// before it: on the web a screen reader's input is the field's node, and a
// field moved anew is a new one, which drops the focus and the keys typed.
const _inputSlot = ValueKey<String>('input');

/// [child] at its own height and [margin], rounded up to whole lines of
/// [lineHeight] and at least [minHeight]; laid out again at that height, so
/// what it holds centres in it as in a frame of fixed lines.
class _TermLinesFit extends SingleChildRenderObjectWidget {
  const _TermLinesFit({
    super.key,
    required this.minHeight,
    required this.lineHeight,
    required this.margin,
    required super.child,
  });

  final double minHeight;
  final double lineHeight;
  final double margin;

  @override
  _RenderTermLinesFit createRenderObject(BuildContext context) =>
      _RenderTermLinesFit(minHeight, lineHeight, margin);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTermLinesFit renderObject,
  ) => renderObject
    ..minHeight = minHeight
    ..lineHeight = lineHeight
    ..margin = margin;
}

class _RenderTermLinesFit extends RenderProxyBox {
  _RenderTermLinesFit(this._minHeight, this._lineHeight, this._margin);

  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  double _lineHeight;
  set lineHeight(double value) {
    if (value == _lineHeight) return;
    _lineHeight = value;
    markNeedsLayout();
  }

  double _margin;
  set margin(double value) {
    if (value == _margin) return;
    _margin = value;
    markNeedsLayout();
  }

  double _heightFor(double own) => math.max(
    _minHeight,
    math.max(0, ((own + _margin) / _lineHeight - 1e-6).ceil()) * _lineHeight,
  );

  Size _sizeFor(BoxConstraints constraints, double own) =>
      constraints.constrain(Size(constraints.maxWidth, _heightFor(own)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    return _sizeFor(constraints, child?.getDryLayout(loose).height ?? 0);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _sizeFor(constraints, 0);
      return;
    }
    child.layout(
      BoxConstraints(maxWidth: constraints.maxWidth),
      parentUsesSize: true,
    );
    size = _sizeFor(constraints, child.size.height);
    child.layout(BoxConstraints.tight(size));
  }
}

/// [own] read with [parts]' error and while the field is off, as its line
/// shows them.
RawStyleOf _lineStyle(RawStyleOf own, RawInputDecoratorDetails parts) =>
    own.at({
      ...own.states,
      if (!parts.enabled) WidgetState.disabled,
      if (parts.isError) WidgetState.error,
    });

/// A field's line colour: [edge] if given, else faded while disabled, the
/// danger colour with an error, else from the rule to the accent as [t] (the
/// focus) comes.
Color _edgeColor(
  TermThemeData theme,
  RawInputDecoratorDetails parts,
  Color? edge,
  double t,
) =>
    edge ??
    (!parts.enabled
        ? theme.rule.withValues(alpha: 0.6)
        : parts.isError
        ? theme.danger
        : Color.lerp(theme.rule, theme.accent, t.clamp(0, 1))!);

/// A field on one line, as a config file or a terminal program's form lays
/// one out: [parts]' label, then the value in brackets, `[ value ]`, and
/// the help or the error on the line under the value.
///
/// [labelCols] gives the label a width in cells, so that the brackets of
/// the fields above and below line up; without it the label takes its own
/// width. When the line has fewer than twelve cells left for the value, the
/// label stands on a line of its own above it. The brackets go heavy in the
/// accent while [active], and stand on the list's raised background while the
/// list the field opens is up; the line is as tall as the tap target's
/// minimum. [control] puts the field's control round the brackets alone (a
/// select's press, its menu hung from them), so the label is the line's
/// text, not the control's.
class TermFieldLine extends StatelessWidget {
  /// A one-line field for [parts] round [child].
  const TermFieldLine({
    super.key,
    required this.parts,
    required this.active,
    this.edge,
    this.labelCols,
    this.control,
    this.label,
    this.helper,
    this.error,
    required this.child,
    this.style,
  });

  /// The label shown in place of [parts]' text. A widget that is not a
  /// [Text] takes [labelCols] cells before the brackets, or else a line of
  /// its own above them.
  final Widget? label;

  /// The help shown in place of [parts]' text.
  final Widget? helper;

  /// The error shown in place of [parts]' text, after the `✗`.
  final Widget? error;

  /// Puts the control round the brackets: given `brackets`, which draws
  /// them for the control's `active` and `edge`, the control's widget. Null:
  /// the brackets drawn for [active] and [edge], the control round the whole
  /// line.
  final Widget Function(Widget Function(bool active, Color? edge) brackets)?
  control;

  /// The field's label, help and error, from a `RawInputDecorator`.
  final RawInputDecoratorDetails parts;

  /// Whether the field is the one being worked: focused, or its menu open.
  final bool active;

  /// The field's resolved style at rest: its `shape`, `borderRadius` or
  /// `corners` drawn round the box in place of the brackets, its `side`
  /// the line, its size slots the box and its `padding` the input's inset.
  final RawStyleOf? style;

  /// The brackets' colour in place of the look's.
  final Color? edge;

  /// The label's width in cells, or null for the label's own.
  final int? labelCols;

  /// The value: the input, or the chosen value.
  final Widget child;

  /// How far from the start the brackets stand on a line [width] wide,
  /// for a label [labelText] [labelCols] wide: zero when the label stands
  /// above. A select's menu starts there.
  ///
  /// [hasLabel]: a label that is a widget with no text to measure, whose
  /// brackets stand [labelCols] cells in, or under it with no [labelCols].
  static double indentOf(
    TermGrid grid,
    double width,
    String? labelText,
    int? labelCols, {
    bool hasLabel = false,
  }) {
    final cols = width.isFinite ? grid.colsIn(width) : 60;
    if (labelText == null) {
      if (!hasLabel || labelCols == null) return 0;
      return cols - labelCols - 1 < 12 ? 0 : grid.cols(labelCols + 1);
    }
    final key = labelCols ?? (grid.widthOf(labelText) / grid.cellWidth).ceil();
    return cols - key - 1 < 12 ? 0 : grid.cols(key + 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final height = math.max(lh, termMinTapTargetSize(context).height);
    final own = label;
    final labelText = own == null ? parts.labelText : termTextOf(own);
    final widgetLabel = own != null && labelText == null;
    final raised = TermListOpen.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth.isFinite
            ? grid.colsIn(constraints.maxWidth)
            : 60;
        final indent = indentOf(
          grid,
          constraints.maxWidth,
          labelText,
          labelCols,
          hasLabel: widgetLabel,
        );
        final stacked = (labelText != null || widgetLabel) && indent == 0;
        final boxWidth = grid.cols(cols) - indent;
        final labelStyle = theme.textStyle.copyWith(
          color: parts.enabled ? theme.foreground : theme.rule,
        );

        // The label is words only: the control carries its name.
        Widget? label;
        if (labelText != null) {
          label = ExcludeSemantics(
            child: Text(
              labelText,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: own is Text ? labelStyle.merge(own.style) : labelStyle,
            ),
          );
        } else if (widgetLabel) {
          label = ExcludeSemantics(
            child: termLabel(context, own, style: labelStyle),
          );
        }

        // While the list is up, the field stands on its ground out to where
        // the list's frame (a raised pane's double line) has its outer edge,
        // so the two read as one block, and its brackets stay drawn on it.
        final groundInset = termRaisedEdge(grid, stroke);
        final ownStyle = style;
        final outline = ownStyle == null ? null : termOutlineOf(ownStyle);
        // A plain line from the app keeps the state's ink at its width.
        final line = ownStyle == null ? null : _lineStyle(ownStyle, parts);
        final side = line == null ? null : termSideGiven(line);
        final kept = line != null && termKeepsStateColor(line);
        final lineBox = ownStyle == null
            ? Size(boxWidth, height)
            : termControlSize(ownStyle, Size(boxWidth, height));
        final direction = Directionality.of(context);
        Widget brackets(bool active, Color? edge) => TermSpring(
          target: active ? 1 : 0,
          token: context.termTheme.motion.move,
          focus: true,
          builder: (context, t, child) => CustomPaint(
            foregroundPainter: TermBracketPainter(
              brackets: theme.brackets.cell,
              glyphStyle: theme.textStyle,
              cursorShape: theme.cursor.shape,
              grid: grid,
              color: kept
                  ? _edgeColor(theme, parts, null, t)
                  : side?.color ?? _edgeColor(theme, parts, edge, t),
              stroke:
                  (side == null
                      ? stroke
                      : side.style == BorderStyle.none
                      ? 0
                      : side.width) *
                  (1 + t.clamp(0.0, 1.0)),
              spansHeight: outline != null || lineBox.height != height,
              outline: outline,
              textDirection: direction,
            ),
            child: child,
          ),
          child: SizedBox(
            width: lineBox.width,
            height: lineBox.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (raised)
                  Positioned.fill(
                    left: groundInset,
                    right: groundInset,
                    child: outline == null
                        ? ColoredBox(color: theme.surface)
                        : DecoratedBox(
                            decoration: ShapeDecoration(
                              color: theme.surface,
                              shape: outline,
                            ),
                          ),
                  ),
                Padding(
                  padding:
                      style?.padding(direction) ??
                      EdgeInsetsDirectional.symmetric(horizontal: cw * 2),
                  child: child,
                ),
              ],
            ),
          ),
        );
        final faced = control?.call(brackets) ?? brackets(active, edge);
        // An app's size or target: what a tap reaches keeps the floor.
        final box =
            ownStyle != null &&
                (termSizes(ownStyle) || ownStyle.tapTargetSize != null)
            ? TermTapTarget(
                alignment: AlignmentDirectional.centerStart,
                size: ownStyle.tapTargetSize,
                child: faced,
              )
            : faced;

        final hasError = parts.hasError || this.error != null && parts.isError;
        final noteStyle = hasError
            ? theme.textStyle.copyWith(color: theme.danger)
            : theme.dimStyle;
        final Widget? error = switch (this.error) {
          null => parts.error,
          final Text own when parts.error != null => DefaultTextStyle.merge(
            style: own.style,
            child: parts.error!,
          ),
          final own => Semantics(
            liveRegion: true,
            child: termLabel(context, own, style: noteStyle),
          ),
        };
        final note = hasError && error != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                // The mark on the note's first line, where a wrapped note
                // starts, as a terminal prints it.
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: Text('${context.termGlyphs.cross} ')),
                  Flexible(child: error),
                ],
              )
            : helper == null
            ? parts.helper
            : termLabel(context, helper!, style: noteStyle);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stacked && label != null) SizedBox(height: lh, child: label),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!stacked && label != null) ...[
                  SizedBox(
                    width: indent - cw,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: label,
                    ),
                  ),
                  SizedBox(width: cw),
                ],
                box,
              ],
            ),
            if (note != null)
              Padding(
                padding: EdgeInsetsDirectional.only(start: indent + cw * 2),
                child: DefaultTextStyle(style: noteStyle, child: note),
              ),
          ],
        );
      },
    );
  }
}
