/// The pane: a box-drawn frame with its title cut into the top line, the
/// look's card, window and group.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../primitives/box.dart';
import '../primitives/style_slots.dart';
import '../primitives/words.dart';
import '../primitives/snap.dart';
import '../primitives/spring.dart';

import 'package:ui_core/ui_core.dart' show RawStyleOf;

import '../style.dart';
import '../theme.dart';

/// A box-drawn frame round [child], one cell thick, with [title] cut into
/// its top line and [footer] into its bottom one: Terminal's card, group
/// and window.
///
/// The line is single at rest and doubles, in the accent, while the pane is
/// active: while focus is anywhere inside it, as the pane a terminal program
/// is typing into ([focused] null), or as [focused] says. The frame takes
/// whole cells: inside its line, the child stands one cell in from the
/// sides ([padding]) and starts on the line under the title.
///
/// ```dart
/// const TermPane(
///   title: Text('atlas-api'),
///   trailing: Text('main'),
///   child: Text('last deploy 4m ago'),
/// )
/// ```
///
/// For rows that run to the frame's line (a list, whose selected row is
/// filled edge to edge), use [TermPane.list].
class TermPane extends StatefulWidget {
  /// A frame round [child].
  const TermPane({
    super.key,
    this.title,
    this.trailing,
    this.trailingColor,
    this.footer,
    this.focused,
    this.raised = false,
    this.padding,
    this.style,
    required this.child,
  });

  /// A frame round [children], rows that run from line to line inside it:
  /// a list's rows, each holding its own one-cell inset.
  TermPane.list({
    super.key,
    this.title,
    this.trailing,
    this.trailingColor,
    this.footer,
    this.focused,
    this.raised = false,
    this.style,
    required List<Widget> children,
  }) : padding = EdgeInsets.zero,
       child = Column(
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.stretch,
         children: children,
       );

  /// The text cuts into the top line, at the start, in bold: what the pane
  /// holds. A screen reader hears them as the pane's heading.
  final Widget? title;

  /// The text cuts into the top line at the end, dim: a count, a branch, a
  /// state. Where they and [title] don't both fit on the top line, the
  /// title keeps it and these go to the bottom line's end.
  final Widget? trailing;

  /// The colour of [trailing] where it is a state to see at a glance (a run
  /// `failed` in the danger colour); null: dim.
  final Color? trailingColor;

  /// The text cuts into the bottom line at the start, dim: the keys that
  /// work here, a note. Keys mean nothing under touch: give them only where
  /// [termKeysShown] is true.
  final Widget? footer;

  /// Whether the line is doubled; null: while focus is inside the pane.
  final bool? focused;

  /// Whether the pane floats over the screen (a dialog, a menu, a toast):
  /// filled with the theme's surface. It casts no shade: the page under it
  /// is not on its lattice, so a shade would cut the page's lines through
  /// their middle; its line and its fill set it off.
  final bool raised;

  /// The space between the line and [child]; null: its style's `padding`,
  /// else one cell at each side. Whole cells and lines keep it on the grid:
  /// `context.termGrid.cells(2)`.
  final EdgeInsetsGeometry? padding;

  /// Overrides, over the theme's [TermComponentThemes.pane]: `edge` (the box
  /// lines; focused while the pane is active), `fill` (the background),
  /// `foreground` (the title), `padding` (the space inside the line, where
  /// [padding] is null), `textStyle` (the content's text), `side`,
  /// `shape`, `borderRadius` and `corners` (an outline drawn in place of
  /// the box's cells, the content clipped to it), `shadows` (cast under it)
  /// and `fixedSize`, `minimumSize` and `maximumSize` (its box). `depth`
  /// doesn't apply: a pane casts no shade of its own (see [raised]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle` and `shadows`.
  final TermStyle? style;

  /// What the pane holds.
  final Widget child;

  @override
  State<TermPane> createState() => _TermPaneState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('trailing', trailing, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('focused', focused, defaultValue: null))
      ..add(FlagProperty('raised', value: raised, ifTrue: 'raised'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

class _TermPaneState extends State<TermPane> {
  bool _within = false;

  // The laid-out widths of a title, trailing or footer given as a widget
  // other than words: the frame's gap is cut to them as it paints.
  final _titleWidth = ValueNotifier<double>(0);
  final _trailingWidth = ValueNotifier<double>(0);
  final _footerWidth = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    // Whether the trailing words move to the bottom line is decided at
    // build: a new width there builds again, after this frame.
    _titleWidth.addListener(_relayout);
    _trailingWidth.addListener(_relayout);
  }

  void _relayout() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _titleWidth.dispose();
    _trailingWidth.dispose();
    _footerWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final direction = Directionality.of(context);
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final resting = RawStyleOf([widget.style, theme.components.pane], const {});
    // The inset: the pane's own, else its style's, else none past the line.
    final pad =
        widget.padding?.resolve(direction) ??
        resting.padding(direction) ??
        grid.cells(1).resolve(direction);
    final stroke = theme.strokeWidth * grid.fontSize / theme.grid.fontSize;
    final active = widget.focused ?? _within;
    final own = RawStyleOf(
      [widget.style, theme.components.pane],
      {if (active) WidgetState.focused},
    );
    // An app's outline replaces the box's cells: drawn round the pane, the
    // fill and the content inside it. A pane nested in a framed one (a well)
    // takes the frame's corners less the inset to its own line, half a cell
    // in.
    final outline = termOutlineIn(
      context,
      own,
      widget.style,
      states: {if (active) WidgetState.focused},
      within: cw / 2,
    );
    final side = termSideGiven(own);
    final words = resting.textStyle;
    final title = widget.title;
    final trailing = widget.trailing;
    final trailingColor = widget.trailingColor;
    final footer = widget.footer;
    // Words in a border start two cells in (the line's cell and the cell
    // the child is inset by), so a title stands on its pane's keyline.
    final wordsAt = cw * 2;
    final half = cw / 2;
    // A border's width: its words' cells, or a widget's laid-out width.
    double widthOf(Widget label, ValueNotifier<double> laidOut) {
      final words = termTextOf(label);
      return words == null ? laidOut.value : grid.widthOf(words);
    }

    TermGap gapFor(Widget label, ValueNotifier<double> laidOut) =>
        (start: wordsAt - half, end: wordsAt + widthOf(label, laidOut) + half);

    // Each run of words is isolated (first strong isolate), so a path or a
    // command in a right-to-left app keeps its own order: `~/.config`, not
    // `config./~`.
    // Words longer than their room are cut to it with an ellipsis, so a
    // title never stops mid-letter at the frame's corner: in whole cells
    // where the face sets them on its grid, and by their drawn width where
    // it doesn't (a script the face lacks, set in a wider fallback). The
    // whole title is still read.
    // A widget other than words stands as laid out, clipped to the room.
    Widget border(
      Widget label,
      TextStyle style,
      ValueNotifier<double> laidOut,
    ) {
      final words = termTextOf(label);
      final own = label is Text ? label.style : null;
      final shown = own == null ? style : style.merge(own);
      if (words == null) {
        return SizedBox(
          height: lh,
          child: ClipRect(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              child: TermReportWidth(
                width: laidOut,
                child: termLabel(context, label, style: shown),
              ),
            ),
          ),
        );
      }
      return SizedBox(
        height: lh,
        child: LayoutBuilder(
          builder: (context, c) => Text(
            '\u2068${grid.fit(words, c.maxWidth)}\u2069',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: shown,
            semanticsLabel: words,
          ),
        ),
      );
    }

    final trailingStyle = trailingColor == null
        ? theme.dimStyle
        : theme.textStyle.copyWith(color: trailingColor);
    // Where the title and the trailing words don't both fit on the top line
    // (a phone, large text), the title keeps the line whole and the
    // trailing words go to the bottom line's end: `#1481 api` stays a name
    // rather than `#1481 a…`, and the state still shows.
    final need = title == null || trailing == null
        ? null
        : wordsAt * 2 +
              widthOf(title, _titleWidth) +
              cw +
              widthOf(trailing, _trailingWidth);
    bool below(double width) => need != null && width + 0.5 < need;
    final trailingRoom = trailing == null
        ? 0.0
        : widthOf(trailing, _trailingWidth) + cw;

    final body = Padding(
      padding: EdgeInsets.fromLTRB(
        cw + pad.left,
        lh + pad.top,
        cw + pad.right,
        lh + pad.bottom,
      ),
      child: TermPaneScope(
        active: active,
        // Rows and wells inside follow the outline, from its line (half a
        // cell in) to their edges.
        child: TermNest(
          outline: outline,
          inset: cw / 2 + math.min(pad.left, pad.right),
          child: words == null
              ? widget.child
              : DefaultTextStyle.merge(style: words, child: widget.child),
        ),
      ),
    );

    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        // The content takes whole cells and lines, and the frame and the
        // words in its lines stand round them, so they follow the content
        // as it grows and shrinks.
        TermSnap(
          grid: grid,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: 1,
            child: body,
          ),
        ),
        if (title != null || trailing != null)
          PositionedDirectional(
            top: 0,
            start: wordsAt,
            end: wordsAt,
            height: lh,
            child: LayoutBuilder(
              builder: (context, c) {
                final moved = below(c.maxWidth + wordsAt * 2);
                return Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Semantics(
                          container: true,
                          header: true,
                          child: border(
                            title,
                            theme.boldStyle.copyWith(
                              color: own.foregroundColor,
                            ),
                            _titleWidth,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (trailing != null && !moved) ...[
                      SizedBox(width: cw),
                      border(trailing, trailingStyle, _trailingWidth),
                    ],
                  ],
                );
              },
            ),
          ),
        if (footer != null || need != null)
          PositionedDirectional(
            bottom: 0,
            start: wordsAt,
            end: wordsAt,
            height: lh,
            child: LayoutBuilder(
              builder: (context, c) {
                final moved = below(c.maxWidth + wordsAt * 2);
                return Row(
                  children: [
                    if (footer != null)
                      Expanded(
                        child: border(footer, theme.dimStyle, _footerWidth),
                      )
                    else
                      const Spacer(),
                    if (moved) ...[
                      SizedBox(width: cw),
                      border(trailing!, trailingStyle, _trailingWidth),
                    ],
                  ],
                );
              },
            ),
          ),
      ],
    );

    final pane = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (value) => setState(() => _within = value),
      child: TermSpring(
        target: active ? 1 : 0,
        token: context.termTheme.motion.move,
        spatial: true,
        focus: true,
        builder: (context, t, child) {
          final color =
              side?.color ??
              Color.lerp(
                resting.sideColor ?? theme.rule,
                own.sideColor ?? theme.accent,
                t.clamp(0, 1),
              )!;
          final fill =
              own.backgroundColor ?? (widget.raised ? theme.surface : null);
          TermFramePainter frame({required bool moved}) => TermFramePainter(
            box: theme.box,
            glyphStyle: theme.textStyle,
            grid: grid,
            color: color,
            stroke: side == null
                ? stroke
                : side.style == BorderStyle.none
                ? 0
                : side.width,
            doubled: t,
            outline: outline,
            shadows: own.shadows,
            topGaps: [if (title != null) gapFor(title, _titleWidth)],
            topGapsEndInset: wordsAt + (moved ? 0 : trailingRoom) - half,
            topEndGaps: [
              if (trailing != null && !moved) gapFor(trailing, _trailingWidth),
            ],
            bottomGaps: [if (footer != null) gapFor(footer, _footerWidth)],
            bottomGapsEndInset: wordsAt + (moved ? trailingRoom : 0) - half,
            bottomEndGaps: [if (moved) gapFor(trailing!, _trailingWidth)],
            fill: fill,
            // Past the line, a border word's cell is the page's.
            textBackground: fill == null ? null : theme.background,
            textDirection: direction,
          );
          return CustomPaint(
            // Built as it paints, so a widget border's gap reads the width
            // it was laid out at in this frame.
            painter: _LivePainter(
              () => need == null
                  ? frame(moved: false)
                  : _MovingFramePainter(
                      need: need,
                      atRest: frame(moved: false),
                      moved: frame(moved: true),
                    ),
              repaint: Listenable.merge([
                _titleWidth,
                _trailingWidth,
                _footerWidth,
              ]),
            ),
            child: child,
          );
        },
        child: outline == null
            ? content
            : ClipPath(
                clipper: ShapeBorderClipper(
                  shape: outline,
                  textDirection: direction,
                ),
                child: content,
              ),
      ),
    );
    // A raised pane (a list, a palette, a dialog) stands over the page: it
    // repaints on its own, as its rows light, not with the page under it.
    return termSized(
      resting,
      widget.raised ? RepaintBoundary(child: pane) : pane,
    );
  }
}

/// A pane's frame whose top line breaks for the title and the trailing
/// text where both fit ([atRest]), and for the title alone, the trailing
/// text in the bottom line's end, where the pane is narrower than [need]
/// ([moved]).
class _MovingFramePainter extends CustomPainter {
  _MovingFramePainter({
    required this.need,
    required this.atRest,
    required this.moved,
  });

  final double need;
  final TermFramePainter atRest;
  final TermFramePainter moved;

  @override
  void paint(Canvas canvas, Size size) =>
      (size.width + 0.5 < need ? moved : atRest).paint(canvas, size);

  @override
  bool shouldRepaint(_MovingFramePainter old) =>
      old.need != need ||
      atRest.shouldRepaint(old.atRest) ||
      moved.shouldRepaint(old.moved);
}

/// Whether the pane round a part is the one with the keyboard: a list's
/// chosen row is in inverse video in the active pane and a faint shade in
/// the others, so one bright bar and one doubled line say where the keys
/// go. A part in no pane reads as active.
class TermPaneScope extends InheritedWidget {
  /// Says whether the pane round [child] is [active].
  const TermPaneScope({super.key, required this.active, required super.child});

  /// Whether the pane has the keyboard (or is drawn as having it).
  final bool active;

  /// Whether the pane round [context] is active; true outside any pane.
  static bool activeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermPaneScope>()?.active ??
      true;

  @override
  bool updateShouldNotify(TermPaneScope oldWidget) =>
      active != oldWidget.active;
}

// A painter built as it paints: [build] reads what layout left (a border
// widget's width) in the frame being painted.
class _LivePainter extends CustomPainter {
  _LivePainter(this.build, {super.repaint});

  final CustomPainter Function() build;

  @override
  void paint(Canvas canvas, Size size) => build().paint(canvas, size);

  @override
  bool shouldRepaint(_LivePainter old) => true;
}
