// Rows: what fills a well: tasks, links, places, key-value pairs and stats. A rule goes between rows, a selected row
// takes the highlight, and everything in it reads there by itself.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawListRow;

import 'press.dart';
import 'component_themes.dart';
import 'parts/face.dart';
import 'parts/caps.dart';

import 'glyphs.dart';

import 'controls.dart';
import 'heads.dart';
import 'holds_more.dart' show RetroDesktopTag;
import 'parts/layout.dart';
import 'pixels.dart';
import 'theme.dart';
import 'tokens.dart';
import 'parts/glyph.dart';
import 'parts/words.dart';
import 'first_row.dart';
import 'row_ground.dart';

/// A row's background and the line above it.
class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.kind,
    required this.child,
    this.isFirst = false,
    this.selected = false,
    this.enabled = true,
    this.onPressed,
    this.label,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });
  // The part it frames, which chooses whether to keep its group's corners.
  final Type kind;
  final Widget child;
  final bool isFirst, selected, enabled;
  final VoidCallback? onPressed;
  final String? label;
  final RetroDesktopStyle? style;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final top = isFirst || RetroDesktopFirstRow.here(context);
    final shape = retroDesktopRowShape(context, kind: kind);
    Widget draw(Set<WidgetState> states) {
      // Held, a row shows the press as the appearance's buttons do: Platinum a
      // darker fill, Chisel a sunken two-step bevel over the row, its words
      // unmoved. A chosen row keeps the highlight. In dark mode graphite's steps
      // sit close together, so the held fill steps away from what the row
      // stands on: on the window's lighter grey, past the buttons' pressed
      // grey toward the bevel's shade; on a list box's dark paper, the light
      // grey. Either reads as light mode's does.
      final held = states.contains(WidgetState.pressed) && !selected;
      Color nightHeld() {
        final ground = RetroDesktopRowGround.of(context) ?? c.platinumLight;
        final darker = Color.lerp(c.platinumDark, c.bevelDark, .5)!;
        final lighter = c.platinumLight;
        double away(Color fill) =>
            (fill.computeLuminance() - ground.computeLuminance()).abs();
        return away(lighter) > away(darker) ? lighter : darker;
      }

      final face = retroDesktopSurface(
        states: states,
        style: style,
        bevel: false,
        ringInside: true,
        padding: EdgeInsets.zero,
        component: t.listTileTheme.over(
          RetroDesktopStyle(
            backgroundColor: WidgetStatePropertyAll(
              selected
                  ? c.highlight
                  : held && !t.chisel
                  ? (c.brightness == Brightness.dark
                        ? nightHeld()
                        : c.platinumDark)
                  : const Color(0x00000000),
            ),
            side: const WidgetStatePropertyAll(BorderSide.none),
            shape: WidgetStatePropertyAll(shape),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: top
                ? null
                : Border(
                    top: BorderSide(
                      color: retroDesktopThemeHere(context).colors.divider,
                      width: t.strokes.hairline,
                    ),
                  ),
          ),
          child: RetroDesktopLitRow(lit: selected, child: child),
        ),
      );
      if (!t.chisel) return face;
      // The same box held and at rest, so what stands in the row keeps its
      // state under the press.
      return CustomPaint(
        foregroundPainter: held
            ? _SunkenRow(c, Directionality.of(context) == TextDirection.rtl)
            : null,
        child: face,
      );
    }

    if (onPressed == null) return draw({if (selected) WidgetState.selected});
    return RetroDesktopPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      // Disabled, the press dims the row as it dims a line button.
      onPressed: enabled ? onPressed : null,
      selected: selected,
      label: label,
      builder: (context, states) => draw(states),
    );
  }
}

/// Paints a row that is held, in the Chisel appearance.
class _SunkenRow extends CustomPainter {
  const _SunkenRow(this.c, this.rtl);
  final RetroDesktopColors c;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) => retroDesktopPaintChiselRect(
    canvas,
    Offset.zero & size,
    retroDesktopChiselEdge(c, sunken: true),
    litFromRight: rtl,
  );

  @override
  bool shouldRepaint(_SunkenRow old) => old.c != c || old.rtl != rtl;
}

/// Rows below each other, with lines between them.
///
/// For a very long list, build the rows in a `ListView.builder` instead.
///
/// ```dart
/// RetroDesktopWell(child: RetroDesktopList(children: rows))
/// ```
class RetroDesktopList extends StatelessWidget {
  /// A list of [children].
  const RetroDesktopList({
    super.key,
    required this.children,
    this.share = false,
  });

  /// The rows.
  final List<Widget> children;

  /// Whether the rows share the height of a window that is higher than they need.
  final bool share;
  @override
  Widget build(BuildContext context) {
    final desk = RetroDesktopTheme.of(context).desk;
    final outer = RetroDesktopRowPlace.maybeOf(context);
    Widget rowAt(int i, Widget row) => RetroDesktopRowPlace(
      first: (outer?.first ?? true) && i == 0,
      last: (outer?.last ?? true) && i == children.length - 1,
      child: i == 0 ? RetroDesktopFirstRow(child: row) : row,
    );
    return RetroDesktopColumn(
      children: [
        for (var i = 0; i < children.length; i++)
          if (share && desk)
            RetroDesktopGrow(child: rowAt(i, children[i]))
          else
            rowAt(i, children[i]),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('share', value: share, ifTrue: 'share'));
  }
}

/// A row of a list, with a title, texts and a button or a number.
///
/// Pressing it calls [onPressed]; [action] is a button of its own, below the texts on a phone.
///
/// ```dart
/// RetroDesktopListTile(title: Text('Port Linden'), subtitle: Text('Cloudy'), figure: Text('10°'), leading: const Icon(RetroDesktopGlyphs.cloud), onPressed: () {})
/// ```
class RetroDesktopListTile extends StatelessWidget {
  /// A row called [title].
  const RetroDesktopListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.semanticLabel,
    this.note,
    this.leading,
    this.trailing,
    this.figure,
    this.action,
    this.onPressed,
    this.isFirst = false,
    this.selected = false,
    this.enabled = true,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether it can be pressed. Without [onPressed] it is a row to read, and never dimmed.
  final bool enabled;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// A smaller text below that.
  final Widget? note;

  /// A large number at the end.
  final Widget? figure;

  /// The name for a screen reader; null reads [title] and [subtitle].
  final String? semanticLabel;

  /// What is before the title, such as an icon or a small picture.
  final Widget? leading;

  /// What is at the end, such as a number or a `RetroDesktopFlag`.
  final Widget? trailing;

  /// A button at the end.
  final Widget? action;

  /// Called when the row is pressed; null makes it a row to read.
  final VoidCallback? onPressed;

  /// Whether it has no line above it. In a `RetroDesktopList` the first row has none by itself.
  final bool isFirst;

  /// Whether it is selected.
  final bool selected;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  // What a trailing part says when the row is read with it: a tag's words, a figure's text.
  static String? _spoken(Widget? part) => switch (part) {
    RetroDesktopTag(:final label) => retroDesktopPlainText(label),
    Text(:final data?) => data,
    _ => null,
  };

  // A trailing part that only shows something: a tag, words, a glyph. Anything else is taken for a control.
  static bool _shows(Widget? part) =>
      part is RetroDesktopTag ||
      part is Text ||
      part is RichText ||
      part is Icon;

  @override
  Widget build(BuildContext context) {
    // A control at the end of a row that presses stands beside it, as an action does, so it keeps its own node and its
    // own press.
    if (onPressed != null && trailing != null && !_shows(trailing)) {
      return RetroDesktopListTile(
        focusNode: focusNode,
        autofocus: autofocus,
        title: title,
        semanticLabel: semanticLabel,
        subtitle: subtitle,
        note: note,
        leading: leading,
        figure: figure,
        onPressed: onPressed,
        style: style,
        isFirst: isFirst,
        selected: selected,
        enabled: enabled,
        action: action == null
            ? trailing
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  trailing!,
                  const SizedBox(width: RetroDesktopSpacing.s8),
                  action!,
                ],
              ),
      );
    }
    if (action != null && onPressed != null) {
      // The action stands on the row, whose rule, highlight and press run under it to the list's end.
      return RawListRow(
        control: action!,
        builder: (context, room) => _framed(
          context,
          action: null,
          around: (words) => Row(
            children: [
              Expanded(child: words),
              // The action may stand over the row's padding above and below; at the row's end it keeps it.
              SizedBox(height: 0, child: room),
              const SizedBox(width: RetroDesktopSpacing.s10),
            ],
          ),
        ),
      );
    }
    return _framed(context, action: action, around: (words) => words);
  }

  // The row in its frame: its words, with [action] among them, and what goes [around] them.
  Widget _framed(
    BuildContext context, {
    required Widget? action,
    required Widget Function(Widget words) around,
  }) {
    return _RowFrame(
      kind: RetroDesktopListTile,
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
      isFirst: isFirst,
      selected: selected,
      enabled: enabled,
      onPressed: onPressed,
      // A row's name reads its title, its subtitle and what a tag or words at its end say: "Piranesi, Susanna Clarke,
      // Read".
      label:
          semanticLabel ??
          [
            retroDesktopPlainText(title) ?? '',
            if (retroDesktopPlainText(subtitle) case final words?
                when words.isNotEmpty)
              words,
            ?_spoken(trailing),
          ].join(', '),
      child: Builder(
        builder: (context) {
          final t = retroDesktopThemeHere(context);
          final states = <WidgetState>{if (selected) WidgetState.selected};
          T? slot<T>(
            WidgetStateProperty<T?>? Function(RetroDesktopStyle) get,
          ) => RetroDesktopStyle.first([style, t.listTileTheme], get, states);
          final ink = slot((s) => s.foregroundColor);
          final appearance = slot((s) => s.textStyle);
          final titleStyle = t.textTheme
              .text(16, 22, weight: FontWeight.w600)
              .merge(appearance)
              .copyWith(color: ink);
          // A narrow pane at twice the text broke "Documents" in two: the
          // title's longest word keeps its line (the tile is already laid out
          // by its room, so this asks nothing more of a menu around it).
          final named = retroDesktopWholeWords(
            (retroDesktopPlainText(title) ?? ''),
            titleStyle,
            RetroDesktopText(
              (retroDesktopPlainText(title) ?? ''),
              style: titleStyle,
            ),
          );
          final words = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A title alone is the row's label: its capitals on the row's
              // middle, beside the leading glyph's.
              if (subtitle == null && note == null)
                RetroDesktopCaps(named)
              else
                named,
              if (subtitle != null)
                RetroDesktopText(
                  (retroDesktopPlainText(subtitle!) ?? ''),
                  style: t.textTheme.meta
                      .merge(appearance)
                      .copyWith(color: ink),
                ),
              if (note != null) ...[
                const SizedBox(height: RetroDesktopSpacing.s4),
                RetroDesktopText(
                  (retroDesktopPlainText(note!) ?? ''),
                  style: t.textTheme.meta
                      .merge(appearance)
                      .copyWith(color: ink),
                ),
              ],
            ],
          );
          final big = figure == null
              ? null
              : RetroDesktopSlotText(
                  figure!,
                  style: t.textTheme.pixel(28, 24),
                  maxLines: 1,
                  softWrap: false,
                );
          return around(
            Padding(
              padding: t.density.apply(
                const EdgeInsets.fromLTRB(
                  RetroDesktopSpacing.s10,
                  RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s10,
                  RetroDesktopSpacing.s8,
                ),
                Directionality.of(context),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final wide = c.maxWidth >= 520;
                  final side = trailing == null
                      ? null
                      : ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: c.maxWidth * (wide ? .3 : .4),
                          ),
                          child: trailing,
                        );
                  final mark = leading == null
                      ? const <Widget>[]
                      : <Widget>[
                          leading!,
                          const SizedBox(width: RetroDesktopSpacing.s10),
                        ];
                  if (wide) {
                    return Row(
                      children: [
                        ...mark,
                        Expanded(child: words),
                        if (side != null) ...[
                          const SizedBox(width: RetroDesktopSpacing.s10),
                          side,
                        ],
                        if (big != null) ...[
                          const SizedBox(width: RetroDesktopSpacing.s10),
                          big,
                        ],
                        if (action != null) ...[
                          const SizedBox(width: RetroDesktopSpacing.s10),
                          action,
                        ],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: action == null
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      ...mark,
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: words),
                                if (side != null) ...[
                                  const SizedBox(
                                    width: RetroDesktopSpacing.s10,
                                  ),
                                  side,
                                ],
                                if (big != null) ...[
                                  const SizedBox(
                                    width: RetroDesktopSpacing.s10,
                                  ),
                                  big,
                                ],
                              ],
                            ),
                            if (action != null) ...[
                              const SizedBox(height: RetroDesktopSpacing.s8),
                              action,
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('note', retroDesktopPlainText(note), defaultValue: null),
      )
      ..add(
        StringProperty(
          'figure',
          retroDesktopPlainText(figure),
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('isFirst', value: isFirst, ifTrue: 'isFirst'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A row for a task, with a checkbox, when it is due and how important it is.
///
/// ```dart
/// RetroDesktopTaskRow(title: Text('Renew the card'), subtitle: Text('Home · due Tue'), overdue: '1 day late', priority: 3, onChanged: (v) {})
/// ```
class RetroDesktopTaskRow extends StatelessWidget {
  /// A task called [title], done if [value].
  const RetroDesktopTaskRow({
    super.key,
    this.style,
    required this.title,
    this.subtitle,
    this.overdue,
    this.time,
    this.flexibleTime,
    this.bell = false,
    this.priority,
    this.value = false,
    this.selected = false,
    this.isFirst = false,
    this.onChanged,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// The task.
  final Widget title;

  /// The text below it.
  final Widget? subtitle;

  /// How late it is, such as "1 day late", on a black label; null if it isn't.
  final String? overdue;

  /// When it is due.
  final Widget? time;

  /// A text for a task without a fixed time, such as "Any time".
  final String? flexibleTime;

  /// Whether a bell is before [time], for a reminder.
  final bool bell;

  /// Whether it is done.
  final bool value;

  /// Whether it is selected.
  final bool selected;

  /// Whether it has no line above it.
  final bool isFirst;

  /// How important it is, from 1 to 3, with 1 the most; null shows nothing.
  final int? priority;

  /// Called when it is checked or unchecked; null disables the checkbox.
  final ValueChanged<bool>? onChanged;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).listTileTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    // The checkbox keeps its own face in the chosen row.
    final outer = RetroDesktopTheme.of(context);
    return _RowFrame(
      kind: RetroDesktopTaskRow,
      isFirst: isFirst,
      selected: selected,
      onPressed: onPressed,
      label: retroDesktopPlainText(title),
      child: Builder(
        builder: (context) {
          final t = retroDesktopThemeHere(context);
          final c = t.colors;
          final name = RetroDesktopText(
            (retroDesktopPlainText(title) ?? ''),
            style: value
                ? t.textTheme.body.copyWith(
                    color: c.textTertiary,
                    decoration: TextDecoration.lineThrough,
                    decorationThickness: 1,
                    decorationColor: c.textTertiary,
                  )
                : t.textTheme.row,
            maxLines: t.desk ? 1 : null,
            overflow: t.desk ? TextOverflow.ellipsis : null,
          );
          final metaLine = subtitle == null
              ? null
              : RetroDesktopSlotText(
                  subtitle!,
                  style: t.textTheme.meta,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                );
          final due = <Widget>[
            if (overdue != null)
              Flexible(child: RetroDesktopFlag(Text(overdue!))),
            if (bell)
              Icon(RetroDesktopGlyphs.bell, size: 13, color: c.textSecondary),
            if (bell && time != null)
              const SizedBox(width: RetroDesktopSpacing.s6),
            if (time != null)
              Flexible(
                child: RetroDesktopSlotText(
                  time!,
                  style: t.textTheme.mono(
                    12,
                    16,
                    weight: FontWeight.w600,
                    color: c.textSecondary,
                  ),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (flexibleTime != null)
              Flexible(
                child: Text(
                  flexibleTime!,
                  style: t.textTheme.caption.copyWith(color: c.textTertiary),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ];
          final Widget mid;
          if (t.desk) {
            mid = Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [name, ?metaLine],
                  ),
                ),
                if (due.isNotEmpty) ...[
                  const SizedBox(width: RetroDesktopSpacing.s12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Row(mainAxisSize: MainAxisSize.min, children: due),
                  ),
                ],
              ],
            );
          } else {
            mid = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                name,
                const SizedBox(height: RetroDesktopSpacing.s2),
                RetroDesktopFitRow(
                  fill: due.isEmpty ? 0 : 1,
                  gap: 8,
                  children: [
                    if (due.isNotEmpty)
                      Row(mainAxisSize: MainAxisSize.min, children: due),
                    metaLine ?? const SizedBox.shrink(),
                  ],
                ),
              ],
            );
          }
          // Where the box's reach is laid out across (a touch screen), its reach stands where the margin was: the box 4
          // lp further in, the words 6. Where it isn't (a narrow window on a desk), the row keeps its own margins.
          final reach =
              RetroDesktopReach.padsAcross(context) && onChanged != null;
          return Padding(
            padding: reach
                ? const EdgeInsetsDirectional.fromSTEB(
                    0,
                    RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                    RetroDesktopSpacing.s12,
                    RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                  )
                : EdgeInsetsDirectional.fromSTEB(
                    RetroDesktopSpacing.s10,
                    t.desk
                        ? RetroDesktopSpacing.s6 + RetroDesktopSpacing.px
                        : RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                    RetroDesktopSpacing.s12,
                    t.desk
                        ? RetroDesktopSpacing.s6 + RetroDesktopSpacing.px
                        : RetroDesktopSpacing.s8 + RetroDesktopSpacing.px,
                  ),
            child: LayoutBuilder(
              builder: (context, room) {
                final narrow = room.maxWidth < 160;
                final priorityView = SizedBox(
                  width: 18,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    heightFactor: 1,
                    child: priority == null
                        ? null
                        : RetroDesktopPriority(priority!),
                  ),
                );
                // The box 10 in, where other lists' leading parts stand.
                final box = RetroDesktopCheckbox(
                  focusNode: focusNode,
                  autofocus: autofocus,
                  value: value,
                  onChanged: onChanged == null
                      ? null
                      : (value) => onChanged!(value ?? false),
                  semanticLabel: (retroDesktopPlainText(title) ?? ''),
                );
                return Row(
                  children: [
                    // In the same boxes chosen or not: the box keeps its state.
                    RetroDesktopOffHighlight(data: outer, child: box),
                    SizedBox(width: reach ? 0 : 12),
                    Expanded(
                      child: narrow
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                mid,
                                if (priority != null) priorityView,
                              ],
                            )
                          : mid,
                    ),
                    if (!narrow) ...[
                      const SizedBox(width: RetroDesktopSpacing.s12),
                      priorityView,
                    ],
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      )
      ..add(StringProperty('overdue', overdue, defaultValue: null))
      ..add(
        StringProperty('time', retroDesktopPlainText(time), defaultValue: null),
      )
      ..add(StringProperty('flexibleTime', flexibleTime, defaultValue: null))
      ..add(FlagProperty('bell', value: bell, ifTrue: 'bell'))
      ..add(FlagProperty('value', value: value, ifTrue: 'value'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('isFirst', value: isFirst, ifTrue: 'isFirst'))
      ..add(IntProperty('priority', priority, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A label and a value in a [RetroDesktopDescriptionList].
class RetroDesktopFact {
  /// A row that says [label] and [value].
  const RetroDesktopFact(
    this.label,
    this.value, {
    this.icon,
    this.figures = false,
  });

  /// Its label.
  final String label;

  /// Its value.
  final String value;

  /// The icon before its label.
  final Widget? icon;

  /// Whether the value is in the font for numbers.
  final bool figures;
}

// At the reader's text size: measured at 1x, a label at twice the size had half its room and vanished.
double _lineWidth(String text, TextStyle style, TextScaler scaler) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final width = tp.width;
  tp.dispose();
  return width;
}

class _Dotted extends RetroDesktopPixelPainter {
  const _Dotted(this.color);
  final Color color;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    final y = s.height / 2;
    for (var x = 0.0; x < s.width; x += 2) {
      px.fill(Rect.fromLTWH(x, y, 1, 1), color);
    }
  }

  @override
  bool shouldRepaint(_Dotted o) => o.color != color;
}

/// Labels with their values, such as the details of a file.
///
/// ```dart
/// RetroDesktopDescriptionList(const [RetroDesktopFact('Wind', 'SW 24 km/h', icon: Icon(RetroDesktopGlyphs.wind))], leaders: true)
/// ```
class RetroDesktopDescriptionList extends StatelessWidget {
  /// A list of [facts].
  const RetroDesktopDescriptionList(
    this.facts, {
    super.key,
    this.style,
    this.leaders = false,
  });

  /// The labels and their values.
  final List<RetroDesktopFact> facts;

  /// Whether a dotted line leads from each label to its value at the end, for numbers to compare.
  final bool leaders;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    final label = t.textTheme.caption;
    if (leaders) {
      final scaler = MediaQuery.textScalerOf(context);
      var labels = 0.0, values = 0.0;
      for (final f in facts) {
        labels = math.max(
          labels,
          _lineWidth(f.label, label, scaler) + (f.icon == null ? 0 : 20),
        );
        values = math.max(
          values,
          _lineWidth(f.value, t.textTheme.figure, scaler),
        );
      }
      return LayoutBuilder(
        builder: (context, box) {
          // Stacked, label over value, where a label, a short leader and its value can't all stand whole on a line.
          if (box.maxWidth < 96 || labels + values + 40 > box.maxWidth) {
            return RetroDesktopColumn(
              gap: 7,
              children: [
                for (final fact in facts)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: RetroDesktopSpacing.s6,
                        runSpacing: RetroDesktopSpacing.s2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (fact.icon != null)
                            retroDesktopGlyph(
                              fact.icon,
                              size: 14,
                              color: c.textTertiary,
                            ),
                          Text(fact.label, style: label),
                        ],
                      ),
                      Text(fact.value, style: t.textTheme.figure),
                    ],
                  ),
              ],
            );
          }
          final labelW = math.min(labels.ceilToDouble(), box.maxWidth * .5);
          final valueW = math.min(
            values.ceilToDouble(),
            math.min(
              math.max(0.0, box.maxWidth - labelW - 20),
              math.max(box.maxWidth * .4, box.maxWidth - labelW - 30),
            ),
          );
          return RetroDesktopColumn(
            gap: 7,
            children: [
              for (final f in facts)
                Row(
                  children: [
                    // Each label at the start, its glyph on the column's
                    // edge, its leader running from its own last word to
                    // the value (end-aligned labels left a short one's glyph
                    // in from a long one's).
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: labelW),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (f.icon != null) ...[
                            retroDesktopGlyph(
                              f.icon,
                              size: 14,
                              color: c.textTertiary,
                            ),
                            const SizedBox(width: RetroDesktopSpacing.s6),
                          ],
                          Flexible(
                            child: Text(
                              f.label,
                              style: label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: RetroDesktopSpacing.s10),
                    Expanded(
                      child: SizedBox(
                        height: 3,
                        child: RetroDesktopPixelPaint(
                          painter: _Dotted(
                            c.brightness == Brightness.dark
                                ? c.bevelLight
                                : c.bevelDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: RetroDesktopSpacing.s10),
                    SizedBox(
                      width: valueW,
                      child: Text(
                        f.value,
                        style: t.textTheme.figure,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        var widest = 0.0;
        for (final f in facts) {
          final tp = TextPainter(
            text: TextSpan(text: f.label, style: label),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          widest = math.max(widest, tp.width + (f.icon == null ? 0 : 20));
          tp.dispose();
        }
        final col = math.min(widest.ceilToDouble(), box.maxWidth * .4);
        return RetroDesktopColumn(
          gap: 5,
          children: [
            for (final f in facts)
              RetroDesktopGrow(
                // The label and its value share a baseline: the label is smaller, so tops aligned left it below the
                // value.
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    SizedBox(
                      width: col,
                      // A fact's glyph stands at the column's start, the glyphs in one column down the list; its label
                      // stands against the values. A glyph beside each end-aligned label stepped in and out with the
                      // labels' lengths.
                      child: f.icon == null
                          ? Text(
                              f.label,
                              style: label,
                              textAlign: TextAlign.end,
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                retroDesktopGlyph(
                                  f.icon,
                                  size: 14,
                                  color: c.textTertiary,
                                ),
                                const SizedBox(width: RetroDesktopSpacing.s6),
                                Expanded(
                                  child: Text(
                                    f.label,
                                    style: label,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(width: RetroDesktopSpacing.s10),
                    // The value is what's read: in the reading size, never smaller than its label.
                    Expanded(
                      child: Text(
                        f.value,
                        style: f.figures
                            ? t.textTheme.mono(14, 18, weight: FontWeight.w600)
                            : t.textTheme.text(14, 18),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<RetroDesktopFact>('facts', facts))
      ..add(FlagProperty('leaders', value: leaders, ifTrue: 'leaders'));
  }
}

class _StatRule extends RetroDesktopPixelPainter {
  const _StatRule(this.c, this.across, {this.rtl = false});
  final RetroDesktopColors c;
  final bool across;

  /// Whether it is laid out from right to left.
  final bool rtl;
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    if (across) {
      px.ruleAcross(0, s.width, 0, c.bevelDark);
      px.ruleAcross(0, s.width, px.hair, c.bevelLight);
    } else {
      // A groove: its shade toward the light, the top start.
      final x = rtl ? s.width - 2 * px.hairX : 0.0;
      px.grooveDown(0, s.height, x, c.bevelDark, c.bevelLight);
    }
  }

  @override
  bool shouldRepaint(_StatRule o) =>
      o.c != c || o.across != across || o.rtl != rtl;
}

/// Three or four large numbers beside each other, each with a label below it.
///
/// Each is `(label, value, unit)`; the unit can be null.
///
/// ```dart
/// RetroDesktopStats(const [('Open tasks', '18', null), ('Rain today', '6.4', 'mm')])
/// ```
class RetroDesktopStats extends StatelessWidget {
  /// A row of [stats].
  const RetroDesktopStats(
    this.stats, {
    super.key,
    this.style,
    this.etched = true,
  });

  /// The numbers, each with its label and its unit.
  final List<(String, String, String?)> stats;

  /// Whether there is a line above them.
  final bool etched;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    Widget cell((String, String, String?) s) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s.$1,
          style: t.textTheme.caption.copyWith(color: c.textTertiary),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: RetroDesktopSpacing.s2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(
            TextSpan(
              text: s.$2,
              style: t.textTheme.big,
              children: [
                if (s.$3 != null)
                  TextSpan(
                    text: ' ${s.$3}',
                    style: t.textTheme.chrome.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ],
    );
    return RetroDesktopPixelPaint(
      painter: etched ? _StatRule(c, true) : const _Blank(),
      foreground: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: etched ? RetroDesktopSpacing.s10 + RetroDesktopSpacing.px : 0,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final n = stats.isEmpty ? 1 : stats.length;
            final holds =
                box.maxWidth / n >=
                _widestLine(
                  context,
                  [for (final s in stats) s.$1],
                  t.textTheme.caption,
                  74,
                );
            final columns = holds ? n : math.max(1, n ~/ 2);
            return RetroDesktopGridOf(
              columns: columns,
              gap: 0,
              runGap: 10,
              children: [
                for (final s in stats)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: RetroDesktopSpacing.s8,
                    ),
                    child: cell(s),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IterableProperty<(String, String, String?)>('stats', stats))
      ..add(FlagProperty('etched', value: etched, ifFalse: 'etched: false'));
  }
}

// The room a column of figures needs: [least], or its widest label whole at the reader's size and a gap (kept to 74,
// twice the text cut "Rain today" to "Rain t…" and "This week" to "This …").
double _widestLine(
  BuildContext context,
  Iterable<String> lines,
  TextStyle style,
  double least,
) {
  var widest = least;
  for (final line in lines) {
    final tp = TextPainter(
      text: TextSpan(text: line, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    widest = math.max(widest, tp.width + 12);
    tp.dispose();
  }
  return widest;
}

/// A few numbers beside each other with lines between them, such as wind and rain below a large temperature.
///
/// Each is `(label, value, unit)`; the unit can be null.
///
/// ```dart
/// RetroDesktopReadings(const [('High', '11°', null), ('Rain today', '6.4', 'mm')])
/// ```
class RetroDesktopReadings extends StatelessWidget {
  /// A row of [reads].
  const RetroDesktopReadings(this.reads, {super.key, this.style});

  /// The numbers, each with its label and its unit.
  final List<(String, String, String?)> reads;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final n = reads.isEmpty ? 1 : reads.length;
        final holds =
            box.maxWidth / n >=
            _widestLine(
              context,
              [for (final r in reads) r.$1],
              t.textTheme.caption,
              74,
            );
        final columns = holds ? n : math.max(1, n ~/ 2);
        return RetroDesktopGridOf(
          columns: columns,
          gap: 0,
          runGap: 10,
          children: [
            for (var i = 0; i < reads.length; i++)
              RetroDesktopPixelPaint(
                painter: i % columns == 0
                    ? const _Blank()
                    : _StatRule(
                        c,
                        false,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                      ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    i % columns == 0 ? 0 : 11,
                    0,
                    8,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        reads[i].$1,
                        style: t.textTheme.caption.copyWith(
                          color: c.textTertiary,
                        ),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: RetroDesktopSpacing.s2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text.rich(
                          TextSpan(
                            text: reads[i].$2,
                            style: t.textTheme.big,
                            children: [
                              if (reads[i].$3 != null)
                                TextSpan(
                                  text: ' ${reads[i].$3}',
                                  style: t.textTheme.pixel(
                                    16,
                                    16,
                                    color: c.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                      // A small unit on the line stands the line 4 lp taller, in every cell of the row.
                      if (reads.any((r) => r.$3 != null))
                        const SizedBox(height: RetroDesktopSpacing.s4),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties.add(IterableProperty<(String, String, String?)>('reads', reads));
  }
}

class _Blank extends RetroDesktopPixelPainter {
  const _Blank();
  @override
  void paint(RetroDesktopPixelGrid px, Size s) {}
  @override
  bool shouldRepaint(_Blank o) => false;
}

/// Makes the digits of a formula, such as O₃, small and low.
TextSpan _subscripted(String text, TextStyle style, TextStyle small) {
  final out = <InlineSpan>[];
  final run = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x2080 && rune <= 0x2089) {
      if (run.isNotEmpty) out.add(TextSpan(text: run.toString()));
      run.clear();
      out.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Transform.translate(
            offset: const Offset(1, 2),
            child: Text('${rune - 0x2080}', style: small),
          ),
        ),
      );
      // A placeholder is neutral to the bidi algorithm: in a right-to-left
      // paragraph the one ending "NO₂" took the paragraph's direction and
      // stood before the letters ("₂NO"). A left-to-right mark after it holds
      // it to the formula, which reads left to right in every language.
      out.add(const TextSpan(text: '‎'));
    } else {
      run.writeCharCode(rune);
    }
  }
  if (run.isNotEmpty) out.add(TextSpan(text: run.toString()));
  return TextSpan(style: style, children: out);
}

/// Labels with their numbers in small boxes, two in a row.
///
/// Each is `(label, value, unit)`; the unit can be null.
///
/// ```dart
/// RetroDesktopMeasures(const [('PM2.5', '6', 'µg/m³'), ('NO₂', '17', 'µg/m³')])
/// ```
class RetroDesktopMeasures extends StatelessWidget {
  /// The boxes for [items].
  const RetroDesktopMeasures(this.items, {super.key, this.style});

  /// The numbers, each with its label and its unit.
  final List<(String, String, String?)> items;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    final relief = style == null
        ? null
        : RetroDesktopStyle(depth: style!.depth, shadows: style!.shadows);
    // Two to a row while the widest reading stands whole in half the column; else one to a row (twice the text on a
    // phone cut every name and unit to a letter: "P… 6 µg…").
    double widthOf(String text, TextStyle style) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      return w;
    }

    var widest = 0.0;
    for (final m in items) {
      widest = math.max(
        widest,
        widthOf(m.$1, t.textTheme.text(13, 18, weight: FontWeight.w700)) +
            6 +
            widthOf(m.$2, t.textTheme.figure) +
            (m.$3 == null ? 0 : widthOf(' ${m.$3}', t.textTheme.mono(12, 16))) +
            16 +
            4,
      );
    }
    return LayoutBuilder(
      builder: (context, box) => RetroDesktopGridOf(
        columns: !box.hasBoundedWidth || 2 * widest + 6 <= box.maxWidth ? 2 : 1,
        gap: 6,
        runGap: 6,
        children: [
          for (final m in items)
            // A sunk cell in the family's control shape, its bevel following it,
            // framed as a well is: without its outline the bevel's light edges,
            // white on white paper, left the cell open at its foot and end.
            retroDesktopSurface(
              states: const {},
              sunken: true,
              component: t.wellTheme.over(
                RetroDesktopStyle(
                  backgroundColor: WidgetStatePropertyAll(c.paper),
                ),
              ),
              // The cells' relief is the style's: its depth and shadows.
              style: relief,
              padding: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
                  RetroDesktopSpacing.s8,
                  RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
                ),
                child: RetroDesktopFitRow(
                  fill: 0,
                  gap: 6,
                  align: RetroDesktopFitAlign.baseline,
                  fillShare: .35,
                  children: [
                    Text.rich(
                      _subscripted(
                        m.$1,
                        t.textTheme.text(13, 18, weight: FontWeight.w700),
                        t.textTheme.text(10, 10, weight: FontWeight.w700),
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text.rich(
                      TextSpan(
                        text: m.$2,
                        style: t.textTheme.figure,
                        children: [
                          if (m.$3 != null)
                            TextSpan(
                              // The micro sign (U+00B5) as its compatibility
                              // form, Greek mu, which the bundled faces carry.
                              text: ' ${m.$3!.replaceAll('\u00b5', '\u03bc')}',
                              style: t.textTheme.mono(
                                12,
                                16,
                                color: c.textTertiary,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties.add(IterableProperty<(String, String, String?)>('items', items));
  }
}

/// Widgets below each other in a window, with the same space between them.
///
/// In a window that is higher than they need, they are spread over its height.
///
/// ```dart
/// RetroDesktopSections(children: [const RetroDesktopSectionHeader(Text('Storage')), gauge, const RetroDesktopDivider.etched(), tree])
/// ```
class RetroDesktopSections extends StatelessWidget {
  /// A column of [children].
  const RetroDesktopSections({
    super.key,
    required this.children,
    this.gap = 12,
  });

  /// The widgets.
  final List<Widget> children;

  /// The space between them.
  final double gap;
  @override
  Widget build(BuildContext context) => RetroDesktopColumn(
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0)
          RetroDesktopGrow(
            most: gap * 2,
            child: SizedBox(height: gap),
          ),
        children[i],
      ],
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('gap', gap, defaultValue: 12));
  }
}
