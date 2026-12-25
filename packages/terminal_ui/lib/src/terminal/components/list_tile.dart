/// Rows: a list's line, chosen in inverse video, and the header that heads
/// a run of them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/face_align.dart';
import '../primitives/words.dart';
import '../primitives/menu_marks.dart';
import '../primitives/on_ink.dart';
import '../primitives/shell_face.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/spring.dart';
import '../primitives/style_slots.dart';
import '../cursor.dart';
import '../style.dart';
import '../theme.dart';
import 'containers.dart';
import 'pane.dart';

/// A row of a list, as a terminal program lists things: [title] in the
/// text colour, [subtitle] dim, [leading] (a status glyph) before them and
/// [trailing] (a time, a count, a key) at the end.
///
/// From [besideCols] cells wide (a desk's pane) it is one line, [subtitle]
/// beside [title] as a column (where it starts: [titleCols]); narrower (a
/// phone, a narrow window or pane, whatever the pointer) it is two lines,
/// [subtitle] under [title]. Under a finger it is two lines tall either way,
/// its minimum. [trailing] takes at most half the row; in a two-line row with
/// a [subtitle] it stands at the end of the second line, in every row, and
/// where the subtitle and it don't both fit (an author on a phone at large
/// text), on a third line of its own, at the end, as it goes under the
/// title of a row without a subtitle. An end of plain `Text`, a
/// [TermAvatar] or a [TermAvatarGroup] is measured for this; another stays
/// beside the subtitle. In a narrow row a [title] or
/// [subtitle] of plain `Text` longer than its line wraps at whole words, a
/// line more for each, and keeps its line breaks, as Material's `ListTile`
/// does; a word longer than
/// the line is cut after its last whole letter, with `…`, and a screen
/// reader hears the text whole. Where the text wraps, [trailing] stands at
/// the end of their last line if it fits there, else on a line of its own.
/// The
/// row runs from edge to edge (put rows in a [TermPane.list]) and keeps a
/// one-cell gutter at each end. The keyboard's focus is the cursor over the
/// whole row, a pair of brackets cut out of its gutters (on a chosen row,
/// hollow). [selected] draws the row in inverse video, and a screen reader
/// hears it selected; a press fills it the same way. An [action] (the
/// row's menu key) stands at its end, on the chosen bar, on the title's
/// first line.
///
/// ```dart
/// TermListTile(
///   leading: const Text('✓'),
///   title: const Text('atlas-api'),
///   subtitle: const Text('main · 2m 14s'),
///   trailing: const Text('4m'),
///   selected: true,
///   onTap: () {},
/// )
/// ```
///
/// Reads [TermStyle]'s `fill` (the row's background), `foreground` (the
/// text), `edge` (the focus block) and `textStyle`.
class TermListTile extends StatelessWidget {
  /// The cells from which a row stands on one line, its [subtitle] a
  /// column beside its [title].
  static const int besideCols = 56;

  /// A list row.
  const TermListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
    this.titleCols,
    this.option = false,
    this.action,
  });

  /// Before the text: a status glyph, a marker, a [TermAvatar]. A narrow
  /// row's words wrap in the room after it; another widget counts a cell.
  final Widget? leading;

  /// What the row is.
  final Widget title;

  /// More about it, dim: beside [title] under a pointer, under it under a
  /// finger.
  final Widget? subtitle;

  /// At the end: a time, a count, a key.
  final Widget? trailing;

  /// A control after the row's end (the row's menu key). It stands on the
  /// chosen row's bar, drawn in inverse video with it, but is its own
  /// target and its own node, apart from the row's press and the text
  /// reads with it. In a row of more than one line it stands on the title's
  /// first line.
  ///
  /// ```dart
  /// TermListTile(
  ///   title: const Text('atlas-api'),
  ///   selected: true,
  ///   onTap: open,
  ///   action: TermIconButton(
  ///     glyph: Text('⋯'),
  ///     semanticLabel: 'actions',
  ///     onPressed: menu,
  ///   ),
  /// )
  /// ```
  final Widget? action;

  /// The cells [leading] and [title] take on a row whose [subtitle] stands
  /// beside them; null: three fifths of the row. Give a list's rows one
  /// number, so their subtitles start in one column: a list of short names
  /// with long messages gives the messages the space.
  final int? titleCols;

  /// Called on a press, Return or Space; null: the row only shows.
  final VoidCallback? onTap;

  /// Whether the row is the chosen one, drawn in inverse video.
  final bool selected;

  /// Whether the row is an option in a list a field opens (a
  /// [TermSelect]'s): the pointer over it marks it as the keys on it do,
  /// its text in the accent, so the row a press would take shows before
  /// the press, apart from the chosen one's bar; the keys add the cursor. A
  /// row in a page's list keeps its text, and only the keys mark it.
  /// In a list the pointer opened, the keys' mark waits for a key
  /// ([TermMenuMarks]).
  final bool option;

  /// Whether it takes presses; a disabled row is drawn in the rule's colour.
  final bool enabled;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// What a screen reader says in place of the row's text.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.listTile]: `fill`
  /// (selected or pressed), `foreground` (the text), `edge` (the
  /// keyboard's cursor) and `textStyle` (the title's colour and weight).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final interactive = onTap != null && enabled;
    // Chosen in a pane without the keyboard: a faint shade, not the bright
    // bar the active pane's row has.
    final active = TermPaneScope.activeOf(context);
    // In a list the pointer opened, the keys are not shown until a key.
    final keysShown = !option || (TermMenuMarks.shownOf(context) ?? true);

    // The row in its states. With an action, [around] puts the action's room beside its words.
    Widget row(
      Set<WidgetState> pressable, [
      Widget Function(Widget words)? around,
    ]) {
      final states = keysShown
          ? pressable
          : {...pressable}.difference(const {WidgetState.focused});
      final disabled = !enabled;
      final own = RawStyleOf([style, theme.components.listTile], states);
      // An option the keys are on, or the pointer: its words in the accent.
      // Only the keys add the block, so the two never read as one mark.
      final marked =
          option &&
          !disabled &&
          (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered));
      // Under the pointer, an option's chosen bar takes the accent.
      final pointer =
          option && !disabled && states.contains(WidgetState.hovered);
      // A row that takes a press: under the pointer its title takes the
      // accent, as a control's brackets do.
      final over =
          !option &&
          interactive &&
          !selected &&
          states.contains(WidgetState.hovered);
      // An app's outline: the row's ground and its bar inside it; in a
      // framed pane, the frame's corners less the inset.
      return termShapedAs(
        termOutlineIn(context, own, style, states: states),
        termSideGiven(own),
        Directionality.of(context),
        TermStateSprings(
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          builder: (context, press, focus) => TermSpring(
            target: marked ? 1 : 0,
            token: context.termTheme.motion.move,
            builder: (context, mark, _) => TermSpring(
              target: selected ? 1 : 0,
              token: context.termTheme.motion.press,
              builder: (context, chosen, _) {
                final inverse = ((active ? chosen : 0.0) + press).clamp(
                  0.0,
                  1.0,
                );
                // With an action the chosen bar stands under the row and its
                // action both (_ActionRow); the row paints its press.
                final under = action == null ? chosen : 0.0;
                final filled = ((active ? under : 0.0) + press).clamp(0.0, 1.0);
                // The keys' cursor: a block of the accent over the row, a
                // pair of brackets cut out of its end cells; on the chosen
                // bar it goes hollow, the bar cleared under it.
                final hollow = active && selected;
                final cursor = disabled ? 0.0 : focus;
                final shade = termRowShade(theme);
                // The pointer over a row that takes a press: its title in the
                // accent. Over an option: its words take the accent, or its
                // chosen bar does. The cells' ground stays as it was.
                final bar =
                    own.backgroundColor ??
                    Color.lerp(
                      Color.lerp(
                        shade.withValues(alpha: 0),
                        shade,
                        active ? 0.0 : under,
                      ),
                      pointer ? theme.accent : theme.foreground,
                      filled,
                    )!;
                final ground = hollow
                    ? bar.withValues(alpha: bar.a * (1 - cursor))
                    : bar;
                final ink =
                    own.foregroundColor ??
                    (disabled
                        ? theme.rule
                        : termCursorTextColor(
                            theme,
                            Color.lerp(
                              // An option's marked words take the accent, off the
                              // chosen bar.
                              option
                                  ? Color.lerp(
                                      theme.foreground,
                                      theme.accent,
                                      mark,
                                    )!
                                  : over
                                  ? theme.accent
                                  : theme.foreground,
                              theme.background,
                              inverse,
                            )!,
                            cursor,
                            hollow: hollow,
                          ));
                // On the chosen bar of a pane without the keyboard, the dim
                // words take the theme's for a shade.
                final dimOnBar = Color.lerp(
                  theme.dim,
                  theme.dimOnShade,
                  active ? 0.0 : chosen,
                )!;
                final dim = disabled
                    ? theme.rule
                    : termCursorTextColor(
                        theme,
                        Color.lerp(dimOnBar, theme.background, inverse)!,
                        cursor,
                        hollow: hollow,
                      );
                final words = theme.textStyle
                    .merge(own.textStyle)
                    .copyWith(color: ink);
                final faint = theme.textStyle
                    .merge(own.textStyle)
                    .copyWith(color: dim);
                // What stands at the row's ends (a tag, a tick, a swatch) is in
                // inverse video with the words; under the cleared bar of the
                // keys' cursor, as it was.
                final turned = inverse * (hollow ? 1 - cursor : 1);
                final ends = turned == 0
                    ? theme
                    : TermThemeData.lerp(
                        theme,
                        _inverseOf(
                          theme,
                          own.backgroundColor ??
                              (pointer ? theme.accent : null),
                        ),
                        turned,
                      );
                Widget slot(Widget child, TextStyle style) => DefaultTextStyle(
                  style: style,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  child: child,
                );
                final lead = [
                  if (leading != null) ...[
                    TermTheme(data: ends, child: slot(leading!, words)),
                    SizedBox(width: cw),
                  ],
                ];
                // The end's words take at most half the row they share: a long
                // one ellipsizes rather than push the title off. On a line of
                // their own ([alone]) they may take all of it.
                List<Widget> endIn(
                  double width, {
                  double? room,
                  bool alone = false,
                }) => [
                  if (trailing != null) ...[
                    SizedBox(width: cw),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(
                          0,
                          alone
                              ? width - cw
                              : math.min(width / 2, room ?? width),
                        ),
                      ),
                      child: TermTheme(
                        data: ends,
                        child: slot(trailing!, faint),
                      ),
                    ),
                  ],
                ];
                // Under the title, not under the glyph.
                final indent = [
                  if (leading != null) ...[
                    Opacity(
                      opacity: 0,
                      child: ExcludeSemantics(child: slot(leading!, words)),
                    ),
                    SizedBox(width: cw),
                  ],
                ];
                // The words of a line of a wrapped [text]: the [i]th of [lines],
                // one line tall; the first line says the whole text to a
                // screen reader, the others nothing.
                Widget part(
                  Text text,
                  List<String> lines,
                  int i,
                  TextStyle style,
                ) {
                  final shown = slot(
                    Text(
                      lines[i],
                      style: text.style,
                      textDirection: text.textDirection,
                      locale: text.locale,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                    ),
                    style,
                  );
                  return i == 0
                      ? Semantics(
                          label: text.semanticsLabel ?? text.data,
                          child: ExcludeSemantics(child: shown),
                        )
                      : ExcludeSemantics(child: shown);
                }

                Widget line(List<Widget> children) => SizedBox(
                  height: lh,
                  child: Row(children: children),
                );

                Widget body(bool stacked, double width, _Stack plan) {
                  if (stacked) {
                    // A narrow row stands its words in lines: the title's (a
                    // long one wrapped at whole words), then the subtitle's,
                    // the words at the end beside the subtitle's line, in
                    // every row, so a list's ends keep one column, where both
                    // fit whole; else on a line of their own, at the end.
                    // Without a subtitle they stand on the title's line,
                    // going under it where both don't fit (a phone at large
                    // text).
                    final first = Row(
                      children: [
                        ...lead,
                        Expanded(child: slot(title, words)),
                        if (plan.beside) ...endIn(width),
                      ],
                    );
                    if (plan.beside) {
                      // One line of words, centred in the finger's two.
                      return first;
                    }
                    final rows = <Widget>[];
                    final titles = plan.title;
                    if (titles == null) {
                      rows.add(SizedBox(height: lh, child: first));
                    } else {
                      for (var i = 0; i < titles.length; i++) {
                        rows.add(
                          line([
                            ...(i == 0 ? lead : indent),
                            Expanded(
                              child: part(title as Text, titles, i, words),
                            ),
                            if (plan.endAfter && i == titles.length - 1)
                              ...endIn(width),
                          ]),
                        );
                      }
                    }
                    final more = subtitle;
                    if (more != null) {
                      final subtitles = plan.subtitle;
                      final endHere = !plan.endOwn;
                      if (subtitles == null) {
                        rows.add(
                          line([
                            ...indent,
                            Expanded(child: slot(more, faint)),
                            if (endHere) ...endIn(width),
                          ]),
                        );
                      } else {
                        for (var i = 0; i < subtitles.length; i++) {
                          rows.add(
                            line([
                              ...indent,
                              Expanded(
                                child: part(more as Text, subtitles, i, faint),
                              ),
                              if (endHere && i == subtitles.length - 1)
                                ...endIn(width),
                            ]),
                          );
                        }
                      }
                      if (plan.endOwn && plan.end == null) {
                        rows.add(
                          line([const Spacer(), ...endIn(width, alone: true)]),
                        );
                      }
                    } else if (trailing != null &&
                        !plan.endAfter &&
                        plan.end == null) {
                      rows.add(
                        line([
                          ...indent,
                          const Spacer(),
                          ...endIn(width - _leadOf(context, grid), alone: true),
                        ]),
                      );
                    }
                    // Words at the end too long for a line of their own
                    // start under the title's.
                    if (plan.end case final ending?) {
                      for (var i = 0; i < ending.length; i++) {
                        rows.add(
                          line([
                            ...indent,
                            Expanded(
                              child: TermTheme(
                                data: ends,
                                child: part(
                                  trailing! as Text,
                                  ending,
                                  i,
                                  faint,
                                ),
                              ),
                            ),
                          ]),
                        );
                      }
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: rows,
                    );
                  }
                  // The glyph and title take three fifths of the row's cells,
                  // counted from the row's own width, so the subtitles of a
                  // list start in one column whatever stands at the end.
                  return subtitle == null
                      ? Row(
                          children: [
                            ...lead,
                            Expanded(child: slot(title, words)),
                            ...endIn(width),
                          ],
                        )
                      : LayoutBuilder(
                          builder: (context, c) {
                            final cols = grid.colsIn(c.maxWidth);
                            final start = titleCols == null
                                ? (cols - 1) * 3 ~/ 5
                                : titleCols!.clamp(0, cols - 1);
                            return Row(
                              children: [
                                SizedBox(
                                  width: grid.cols(start),
                                  child: Row(
                                    children: [
                                      ...lead,
                                      Expanded(child: slot(title, words)),
                                    ],
                                  ),
                                ),
                                SizedBox(width: cw),
                                Expanded(child: slot(subtitle!, faint)),
                                ...endIn(
                                  width,
                                  room: c.maxWidth - grid.cols(start) - 2 * cw,
                                ),
                              ],
                            );
                          },
                        );
                }

                final lines = LayoutBuilder(
                  builder: (context, box) {
                    // The row's width decides its lines, whatever the
                    // pointer: a narrow one stacks; a finger's is two lines
                    // tall either way, its floor.
                    final stacked =
                        box.hasBoundedWidth &&
                        box.maxWidth < grid.cols(besideCols);
                    final width = box.maxWidth - 2 * cw;
                    final plan = stacked
                        ? _stack(context, grid, width)
                        : const _Stack(lines: 1);
                    // A line for each line of words; a finger's floor is two.
                    final lines = math.max(
                      stacked ? plan.lines : 1,
                      touch ? 2 : 1,
                    );
                    return SizedBox(
                      height: termControlSize(own, Size(0, lh * lines)).height,
                      child: Padding(
                        padding:
                            own.padding(Directionality.of(context)) ??
                            EdgeInsetsDirectional.only(start: cw, end: cw),
                        child: body(stacked, width, plan),
                      ),
                    );
                  },
                );
                return CustomPaint(
                  painter: _RowPainter(
                    ground: ground,
                    cursor: TermCursorPainter(
                      shape: theme.cursor.shape,
                      brackets: theme.brackets.cell,
                      glyphStyle: theme.textStyle,
                      grid: grid,
                      amount: cursor,
                      color: own.sideColor ?? theme.cursorColor,
                      knockout: theme.onAccent,
                      stroke: termStrokeWidth(theme, grid),
                      hollow: hollow,
                    ),
                  ),
                  child: around == null ? lines : around(lines),
                );
              },
            ),
          ),
        ),
      );
    }

    // A shell's destination: the shell presses it and speaks for it; the
    // row paints in its states.
    final given = onTap == null ? TermPressableStates.maybeOf(context) : null;
    if (given != null) return row(given);
    Widget tile(
      WidgetStatesController? states, [
      Widget Function(Widget words)? around,
    ]) => MergeSemantics(
      child: interactive
          ? RawButton(
              onPressed: onTap,
              focusNode: focusNode,
              autofocus: autofocus,
              selected: selected,
              semanticSelected: selected,
              semanticLabel: semanticLabel,
              excludeSemantics: semanticLabel != null,
              mouseCursor: termMouseCursor([
                style,
                TermTheme.of(context).components.listTile,
              ]),
              statesController: states,
              builder: (context, states, _) => row(states, around),
            )
          : Semantics(
              container: true,
              selected: selected ? true : null,
              label: semanticLabel,
              enabled: enabled ? null : false,
              child: row({if (!enabled) WidgetState.disabled}, around),
            ),
    );
    final control = action;
    if (control == null) return tile(null);
    return _ActionRow(
      tile: tile,
      manyLines: (width) => _manyLines(context, context.termGrid, width),
      action: control,
      selected: selected,
      enabled: enabled,
      active: active,
      style: style,
    );
  }

  // The room a row's [leading] takes with the cell after it: a glyph's
  // words, an avatar's block (four cells, or the app's size for it), any
  // other widget a cell.
  double _leadOf(BuildContext context, TermGrid grid) {
    final lead = leading;
    if (lead == null) return 0;
    return (_widthOf(context, grid, lead) ?? grid.cellWidth) + grid.cellWidth;
  }

  // The end's width, where it is read before layout ([_widthOf]).
  double? _endOf(BuildContext context, TermGrid grid) {
    final end = trailing;
    return end == null ? null : _widthOf(context, grid, end);
  }

  // [child]'s width where it is read before layout: plain text, an avatar
  // or a group of them. Null for another widget.
  static double? _widthOf(BuildContext context, TermGrid grid, Widget child) {
    final words = _plain(child);
    return switch (child) {
      _ when words != null => grid.widthOf(words),
      TermAvatar(:final style, :final lines) => termControlSize(
        RawStyleOf([style, TermTheme.of(context).components.avatar], const {}),
        Size(grid.cols(4), grid.lines(lines)),
      ).width,
      TermAvatarGroup() => termAvatarGroupWidth(context, child),
      _ => null,
    };
  }

  // How a narrow row [width] wide (its gutters aside) stands its words: the
  // title's lines and the subtitle's where they wrap, and where the words at
  // the end go.
  _Stack _stack(BuildContext context, TermGrid grid, double width) {
    final glyph = _leadOf(context, grid);
    final room = width - glyph;
    final titles = _wrapped(grid, title, room);
    final t = titles?.length ?? 1;
    final more = subtitle;
    if (more == null) {
      final beside = t == 1 && _fitsBeside(context, grid, width);
      // A wrapped title's last line takes the end's words where they fit.
      final endAfter =
          titles != null && _fitsAfter(context, grid, titles.last, room, width);
      final alone = trailing != null && !beside && !endAfter;
      final ending = alone ? _broken(grid, trailing, room) : null;
      return _Stack(
        title: titles,
        end: ending,
        beside: beside,
        endAfter: endAfter,
        lines: beside ? 1 : t + (alone ? ending?.length ?? 1 : 0),
      );
    }
    final own = _endOwnLine(context, grid, width);
    // Beside the words at the end the subtitle fits whole (or keeps its one
    // line, as it did, where their width isn't read); else it wraps, and
    // its last line takes the end's words where they fit.
    final subtitles = trailing != null && !own
        ? null
        : _wrapped(grid, more, room);
    final endOwn =
        own &&
        !(subtitles != null &&
            _fitsAfter(context, grid, subtitles.last, room, width));
    // Off the title's indent, the end's line is the whole row's.
    final ending =
        endOwn && (_endOf(context, grid) ?? 0) + grid.cellWidth > width + 0.5
        ? _broken(grid, trailing, room)
        : null;
    return _Stack(
      title: titles,
      subtitle: subtitles,
      end: ending,
      endOwn: endOwn,
      lines: t + (subtitles?.length ?? 1) + (endOwn ? ending?.length ?? 1 : 0),
    );
  }

  // Whether the row stands its words on more than one line at [width]
  // (its gutters counted): a narrow row whose words don't share one line.
  bool _manyLines(BuildContext context, TermGrid grid, double width) =>
      width < grid.cols(besideCols) &&
      _stack(context, grid, width - 2 * grid.cellWidth).lines > 1;

  // [words]' lines where it is plain `Text` that doesn't stand whole on one
  // line [room] wide or breaks its lines: each of its lines broken between
  // words, a word longer than the line cut after its last whole letter that
  // fits, with "…". Null where it keeps one line as it is.
  static List<String>? _wrapped(TermGrid grid, Widget words, double room) {
    if (words is! Text) return null;
    final text = words.data;
    if (text == null || room < grid.cols(2)) return null;
    final breaks = text.contains('\n');
    if (!breaks && grid.widthOf(text) <= room + 0.5) return null;
    final lines = <String>[];
    // A line break stays one, as Material's ListTile keeps it.
    for (final given in text.split('\n')) {
      lines.addAll(_wrappedLine(grid, given, room));
    }
    return lines.isEmpty ? null : lines;
  }

  // One line of words [text] broken between words to lines [room] wide.
  static List<String> _wrappedLine(TermGrid grid, String text, double room) {
    final lines = <String>[];
    var line = '';
    for (final word in text.split(RegExp('[ \t]+'))) {
      if (word.isEmpty) continue;
      final next = line.isEmpty ? word : '$line $word';
      if (grid.widthOf(next) <= room + 0.5) {
        line = next;
        continue;
      }
      if (line.isNotEmpty) lines.add(line);
      line = '';
      if (grid.widthOf(word) <= room + 0.5) {
        line = word;
      } else {
        var kept = '';
        for (final letter in word.characters) {
          if (grid.widthOf('$kept$letter…') > room + 0.5) break;
          kept += letter;
        }
        lines.add('$kept…');
      }
    }
    if (line.isNotEmpty) lines.add(line);
    return lines;
  }

  // The lines of an [end] on its own that is too long for one line [room]
  // wide: plain `Text` broken between words, and in a word longer than the
  // line, after a hyphen or a slash where it has one, so none of it is cut.
  // Null where it fits on one line, or isn't read.
  static List<String>? _broken(TermGrid grid, Widget? end, double room) {
    if (end is! Text) return null;
    final text = end.data;
    if (text == null || room < grid.cols(2)) return null;
    bool fits(String words) => grid.widthOf(words) <= room + 0.5;
    if (!text.contains('\n') && fits('$text ')) return null;
    final lines = <String>[];
    for (final given in text.split('\n')) {
      var line = '';
      for (final word in given.split(RegExp('[ \t]+'))) {
        final next = line.isEmpty ? word : '$line $word';
        if (fits(next)) {
          line = next;
          continue;
        }
        if (line.isNotEmpty) lines.add(line);
        line = word;
        while (!fits(line)) {
          var kept = '';
          for (final letter in line.characters) {
            if (kept.isNotEmpty && !fits('$kept$letter')) break;
            kept += letter;
          }
          final after = kept.lastIndexOf(RegExp('[-/]')) + 1;
          if (after > 0) kept = kept.substring(0, after);
          lines.add(_piece(word, kept));
          line = line.substring(kept.length);
        }
        if (line.length < word.length) {
          // The word's rest stays a piece of it: words after it go on below.
          lines.add(_piece(word, line));
          line = '';
        }
      }
      if (line.isNotEmpty) lines.add(line);
    }
    return lines;
  }

  // A [piece] of a [word] broken over lines, each a text of its own, reads the
  // way the word does: a hyphen at the piece's end keeps its side in a page
  // that reads the other way.
  static String _piece(String word, String piece) {
    final mark =
        word.contains(RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]'))
        ? '\u200F'
        : '\u200E';
    return '$mark$piece$mark';
  }

  // Whether the title and the end fit on one line [width] wide, read from
  // the title's words and the end's width ([_endOf]) (after the room the leading
  // takes); else they share the line, as they always did.
  bool _fitsBeside(BuildContext context, TermGrid grid, double width) {
    final words = _plain(title);
    final end = _endOf(context, grid);
    if (words == null || end == null) return true;
    return _leadOf(context, grid) +
            grid.widthOf(words) +
            grid.cellWidth +
            end <=
        width + 0.5;
  }

  // Whether the end, where its width is read ([_endOf]), fits after [line]
  // (the last line of wrapped words) in [room], taking at most half the
  // row [width], as they do on a line they share.
  bool _fitsAfter(
    BuildContext context,
    TermGrid grid,
    String line,
    double room,
    double width,
  ) {
    final ends = _endOf(context, grid);
    if (ends == null) return false;
    return ends <= width / 2 + 0.5 &&
        grid.widthOf(line) + grid.cellWidth + ends <= room + 0.5;
  }

  // Whether a narrow row's end goes to a line of its own: where its
  // subtitle and it don't both fit whole on its second line [width] wide
  // (after the glyph's indent), read from the subtitle's words and the
  // end's width ([_endOf]), as a row without a subtitle moves it under its
  // title.
  bool _endOwnLine(BuildContext context, TermGrid grid, double width) {
    if (subtitle == null || trailing == null) return false;
    final words = _plain(subtitle!);
    final end = _endOf(context, grid);
    if (words == null || end == null) return false;
    return _leadOf(context, grid) + grid.widthOf(words) + grid.cellWidth + end >
        width + 0.5;
  }

  static String? _plain(Widget w) => switch (w) {
    Text(:final data?) => data,
    Text(:final textSpan?) => textSpan.toPlainText(),
    _ => null,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('option', value: option, ifTrue: 'option'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('titleCols', titleCols, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null));
  }
}

// How a narrow row stands its words: [title], [subtitle] and the [end] line by
// line where they wrap (null where each keeps its one line), whether the words at
// the end stand [beside] the title, the row one line, after a wrapped
// title's last line ([endAfter]), or on a line of their own after the
// subtitle ([endOwn]), and the [lines] the words take.
class _Stack {
  const _Stack({
    this.title,
    this.subtitle,
    this.end,
    this.beside = false,
    this.endAfter = false,
    this.endOwn = false,
    required this.lines,
  });

  final List<String>? title;
  final List<String>? subtitle;
  final List<String>? end;
  final bool beside;
  final bool endAfter;
  final bool endOwn;
  final int lines;
}

// The inverse-video themes already worked out ([_inverseOf]), each with its
// bar's own colour: a frame of the springs works out none again.
final _inverses = Expando<(Color?, TermThemeData)>();

// [theme] in inverse video on the chosen bar ([ground], or the words' ink):
// the words' ink and the ground swapped, and each colour that says something
// (the accent of a tick, of a held or a pointed bracket and of the cursor; a
// status) at the tone of its hue that reads as words there.
TermThemeData _inverseOf(TermThemeData theme, Color? ground) {
  if (_inverses[theme] case (final on, final inverse) when on == ground) {
    return inverse;
  }
  final bar = Color.alphaBlend(ground ?? theme.foreground, theme.background);
  Color reads(Color role, [Color? tint]) =>
      RawPalette.readableTone(role, on: [bar, ?tint], ratio: 4.5);
  // A status stands on the bar and on a tag's ground, which is a wash of the
  // status itself over the bar: its tone settles in a few turns.
  Color status(Color role) {
    var ink = reads(role);
    for (var turn = 0; turn < 6; turn++) {
      ink = reads(role, termTagGround(ink, theme.foreground));
    }
    return ink;
  }

  // A line stands halfway to the words; nearer the bar where a neutral tag's
  // words would not read on its ground, a wash of the line.
  var rule = Color.lerp(theme.rule, theme.background, 0.5)!;
  final neutral = termNeutralTagGround(rule, theme.foreground);
  if (RawPalette.contrastRatio(theme.background, neutral) < 4.5) {
    rule = RawPalette.readableTone(theme.rule, on: [bar], ratio: 3);
  }
  final accent = reads(theme.accent);
  final inverse = theme.copyWith(
    foreground: theme.background,
    background: theme.foreground,
    surface: theme.foreground,
    dim: theme.background,
    dimOnShade: theme.background,
    dimOnFill: theme.background,
    rule: rule,
    accent: accent,
    onAccent: RawPalette.mostReadable(
      [theme.foreground, theme.background],
      on: [accent],
    ),
    success: status(theme.success),
    danger: status(theme.danger),
    warning: status(theme.warning),
    info: status(theme.info),
  );
  _inverses[theme] = (ground, inverse);
  return inverse;
}

// A row and the control at its end on one bar, chosen, held or under the
// keys' cursor: the control stands on the row, outside its press and its
// merged node, and is drawn in inverse video where the bar is. The keys'
// cursor on the chosen row clears the bar under both, as it clears a row's
// own.
class _ActionRow extends StatefulWidget {
  const _ActionRow({
    required this.tile,
    required this.manyLines,
    required this.action,
    required this.selected,
    required this.enabled,
    required this.active,
    required this.style,
  });

  final Widget Function(
    WidgetStatesController states,
    Widget Function(Widget words) around,
  )
  tile;
  // Whether the row stands its words on more than one line at a width.
  final bool Function(double width) manyLines;
  final Widget action;
  final bool selected;
  final bool enabled;
  final bool active;
  final TermStyle? style;

  @override
  State<_ActionRow> createState() => _ActionRowState();
}

class _ActionRowState extends State<_ActionRow> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, box) {
        // The action's width: its tap target's floor, or a bracketed
        // glyph's three cells. In a row of more than one line it stands on
        // the title's line, its face at the top of its target.
        final floor = termMinTapTargetSize(context);
        final room =
            box.maxWidth - math.max(floor.width, grid.cols(3)) - grid.cellWidth;
        final top = box.hasBoundedWidth && widget.manyLines(room);
        return _bar(context, theme, grid, top);
      },
    );
  }

  Widget _bar(
    BuildContext context,
    TermThemeData theme,
    TermGrid grid,
    bool top,
  ) {
    final active = widget.active;
    return ListenableBuilder(
      listenable: _states,
      builder: (context, _) => TermStateSprings(
        pressed: _states.value.contains(WidgetState.pressed),
        focused: _states.value.contains(WidgetState.focused),
        builder: (context, press, focus) => TermSpring(
          target: widget.selected ? 1 : 0,
          token: context.termTheme.motion.press,
          builder: (context, chosen, _) {
            final own = RawStyleOf(
              [widget.style, theme.components.listTile],
              {if (widget.selected) WidgetState.selected},
            );
            final shade = termRowShade(theme);
            final inverse = active ? chosen : 0.0;
            final bar =
                own.backgroundColor ??
                Color.lerp(
                  Color.lerp(
                    shade.withValues(alpha: 0),
                    shade,
                    active ? 0.0 : chosen,
                  ),
                  theme.foreground,
                  inverse,
                )!;
            final cursor = widget.enabled ? focus : 0.0;
            final ground = active && widget.selected
                ? bar.withValues(alpha: bar.a * (1 - cursor))
                : bar;
            // The held row's bar, which it paints itself, is as bright.
            final turned = math.max(
              inverse * (1 - cursor),
              press.clamp(0.0, 1.0),
            );
            // The keys' cursor is a block of the accent under the control,
            // but on the chosen bar, which it clears.
            final block =
                theme.cursor.shape == TermCursorShape.block &&
                !(active && widget.selected);
            var ink = turned == 0
                ? theme
                : TermThemeData.lerp(
                    theme,
                    _inverseOf(theme, own.backgroundColor),
                    turned,
                  );
            if (block && cursor > 0) {
              ink = TermThemeData.lerp(
                ink,
                _inverseOf(theme, own.sideColor ?? theme.cursorColor),
                cursor,
              );
            }
            return ColoredBox(
              color: ground,
              child: RawListRow(
                // A menu it opens stands on the page, not on the bar.
                control: TermInkScope(
                  page: theme,
                  child: TermTheme(
                    data: ink,
                    child: TermTapTargetAlign(
                      alignment: top
                          ? AlignmentDirectional.topCenter
                          : AlignmentDirectional.center,
                      child: widget.action,
                    ),
                  ),
                ),
                builder: (context, room) => widget.tile(
                  _states,
                  (words) => Row(
                    crossAxisAlignment: top
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Expanded(child: words),
                      room,
                      SizedBox(width: grid.cellWidth),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RowPainter extends CustomPainter {
  const _RowPainter({required this.ground, required this.cursor});

  final Color ground;
  final TermCursorPainter cursor;

  @override
  void paint(Canvas canvas, Size size) {
    if (ground.a > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    }
    cursor.paint(canvas, size);
  }

  @override
  bool shouldRepaint(_RowPainter old) =>
      old.ground != ground || cursor.shouldRepaint(old.cursor);
}

/// The heading over a run of rows: [title] in bold, then a rule to the end
/// of the line, then [trailing] dim (a count, a key), as `runs ──── 12`.
/// A screen reader hears [title] as a heading.
///
/// ```dart
/// const TermSectionHeader(title: Text('recent runs'), trailing: Text('12'))
/// ```
class TermSectionHeader extends StatelessWidget {
  /// A heading with a rule.
  const TermSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// Overrides, over the theme's [TermComponentThemes.sectionHeader]:
  /// `foreground` (the title) and `edge` (the rule).
  ///
  /// Reads only `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
  final TermStyle? style;

  /// What the rows below are.
  final Widget title;

  /// Dim text at the line's end.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final cw = grid.cellWidth;
    final own = RawStyleOf([style, theme.components.sectionHeader], const {});
    return termSized(
      own,
      SizedBox(
        height: grid.lineHeight,
        child: CustomMultiChildLayout(
          delegate: _TermHeaderLayout(
            cell: cw,
            textDirection: Directionality.of(context),
          ),
          children: [
            LayoutId(
              id: _TermHeaderSlot.title,
              child: Semantics(
                container: true,
                header: true,
                child: termLabel(
                  context,
                  title,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.boldStyle
                      .merge(own.textStyle)
                      .copyWith(color: own.foregroundColor),
                ),
              ),
            ),
            LayoutId(
              id: _TermHeaderSlot.rule,
              child: CustomPaint(
                painter: TermRulePainter(
                  box: theme.box,
                  grid: grid,
                  glyphStyle: theme.textStyle,
                  color: own.sideColor ?? theme.rule,
                  stroke: termStrokeWidth(theme, grid),
                  gaps: const [],
                ),
                child: SizedBox(height: grid.lineHeight),
              ),
            ),
            if (trailing != null)
              LayoutId(
                id: _TermHeaderSlot.trailing,
                child: termLabel(
                  context,
                  trailing!,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.dimStyle.merge(own.textStyle),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('trailing', trailing, defaultValue: null),
      );
  }
}

enum _TermHeaderSlot { title, rule, trailing }

// A section header's line: the title keeps its words up to all but three
// cells of it, the trailing words take up to half where both do not fit, and
// the rule runs between them, at least a cell of it.
class _TermHeaderLayout extends MultiChildLayoutDelegate {
  _TermHeaderLayout({required this.cell, required this.textDirection});

  final double cell;
  final TextDirection textDirection;

  @override
  void performLayout(Size size) {
    void place(_TermHeaderSlot slot, double start, Size child) => positionChild(
      slot,
      Offset(
        textDirection == TextDirection.ltr
            ? start
            : size.width - start - child.width,
        (size.height - child.height) / 2,
      ),
    );

    Size line(_TermHeaderSlot slot, double width) => layoutChild(
      slot,
      BoxConstraints(maxWidth: math.max(0, width), maxHeight: size.height),
    );

    var end = size.width;
    if (hasChild(_TermHeaderSlot.trailing)) {
      final trailing = line(
        _TermHeaderSlot.trailing,
        ((size.width / cell / 2).floor() - 1) * cell,
      );
      end -= trailing.width;
      place(_TermHeaderSlot.trailing, end, trailing);
      end -= cell;
    }
    final title = line(_TermHeaderSlot.title, end - 2 * cell);
    place(_TermHeaderSlot.title, 0, title);
    final start = title.width + cell;
    final rule = layoutChild(
      _TermHeaderSlot.rule,
      BoxConstraints.tight(Size(math.max(0, end - start), size.height)),
    );
    place(_TermHeaderSlot.rule, start, rule);
  }

  @override
  bool shouldRelayout(_TermHeaderLayout old) =>
      old.cell != cell || old.textDirection != textDirection;
}
