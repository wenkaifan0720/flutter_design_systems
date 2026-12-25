/// Clay's lists: a section's header, a raised slab of rows, a row, a card,
/// and the small tinted ball a row's glyph sits in.
library;

import 'choices.dart' show ClayCheckMark;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// A section's header over a group: its [label] in the label style, the
/// secondary text colour, on the rows' keyline; a [trailing] action (a text button)
/// at its end.
///
/// ```dart
/// const ClaySectionHeader(Text('Morning'))
/// ```
class ClaySectionHeader extends StatelessWidget {
  /// A header reading [label].
  const ClaySectionHeader(this.label, {super.key, this.trailing, this.style});

  /// The text.
  final Widget label;

  /// An action at its end.
  final Widget? trailing;

  /// This header's own style, over [ClayThemeData.sectionHeaderStyle].
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final words = theme.textTheme.label
        .copyWith(
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w600,
          fontVariations: clayWeight(FontWeight.w600),
          color: layered.foregroundColor ?? theme.colors.textSecondary,
        )
        .merge(layered.textStyle);
    return Semantics(
      header: true,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsetsDirectional.only(
              start: ClayListTile.inset,
              end: ClaySpacing.small,
              top: ClaySpacing.regular,
              bottom: ClaySpacing.small,
            ),
        child: trailing == null
            ? claySlot(label, words, (w, s) => Text(w, style: s))
            : Row(
                children: [
                  Expanded(
                    child: claySlot(label, words, (w, s) => Text(w, style: s)),
                  ),
                  trailing!,
                ],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// A group of rows on one raised slab of white clay at the large step, a faint
/// groove between rows, with an optional [header] above and [footer] under.
///
/// ```dart
/// ClayGroup(header: const Text('Reminders'), children: [ClayListTile(title: const Text('Morning check-in'), trailingText: '8:00')])
/// ```
class ClayGroup extends StatelessWidget {
  /// A slab holding [children].
  const ClayGroup({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.footer,
    this.dividerIndent,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// A header over the slab.
  final Widget? header;

  /// An action at the header's end.
  final Widget? headerTrailing;

  /// A note under the slab.
  final Widget? footer;

  /// Where the grooves between rows start; by default the first row's words.
  final double? dividerIndent;

  /// This group's own style, over [ClayThemeData.groupStyle]: `fill` the
  /// slab, `corners` its corners (its rows' plates keep concentric with
  /// them). The rows stand to the slab's edge and are clipped at its round
  /// outline, so a row with a fill of its own, or an open [ClaySwipeRow],
  /// keeps to its corners.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.groupStyle], const {});
    final first = children.isEmpty ? null : children.first;
    final indent =
        dividerIndent ??
        (first is ClayListTile && first.leading != null
            ? ClayListTile.leadingExtent - 36 + first.leadingSize
            : ClayListTile.inset);
    final radius = clayCornerRadius(theme, layered, RawCorner.large);
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      theme,
      layered,
      RawCorner.large,
    );
    // Room round the rows, when the style gives it: the rows then keep to
    // the slab's corners less it (family rule 8).
    final pad = layered.padding(Directionality.of(context));
    final inner = pad == null
        ? slab
        : clayNestedIn(ClaySurfaceDecoration.raised(c), slab, pad);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          ClaySectionHeader(header!, trailing: headerTrailing),
        ClaySurface(
          decoration: slab,
          // The rows stand to the slab's edge and are clipped at its round
          // outline: an open swipe row's words and actions stay on it.
          child: Padding(
            padding: pad ?? EdgeInsets.zero,
            child: ClaySlabCorner(
              radius: inner.radius,
              shape: inner.shape,
              child: ClayCornerClip(
                radius: inner.radius,
                shape: inner.shape,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, row) in children.indexed) ...[
                      // Inset at both ends, so no groove runs into the slab's
                      // rounded edge.
                      if (i > 0)
                        ClayGroove(
                          indent: indent,
                          endIndent: ClayListTile.inset,
                        ),
                      row,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: ClayListTile.inset,
              end: ClayListTile.inset,
              top: ClaySpacing.small,
            ),
            child: claySlot(
              footer!,
              theme.textTheme.secondary.merge(layered.textStyle),
              (w, s) => Text(w, style: s),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null))
      ..add(IntProperty('rows', children.length));
  }
}

/// The faint groove between two rows on a slab: a 1 px line of the well's
/// colour from [indent] to [endIndent], pressed into the clay rather than
/// drawn on it. Its lower lip catches the light, as a well's lit edge does,
/// so it reads as a cut on the background as well as on a slab, in light and
/// dark mode.
///
/// ```dart
/// const ClayGroove(indent: ClayListTile.inset)
/// ```
class ClayGroove extends StatelessWidget {
  /// A groove from [indent] to [endIndent].
  const ClayGroove({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// Where it starts.
  final double indent;

  /// How far before the end it stops.
  final double endIndent;

  /// Its own style, over [ClayThemeData.grooveStyle]: `side` its colour
  /// and thickness (or `edge` its colour alone), `padding` its indents,
  /// `depth` its lit lip (none at 0) and `shadows` in place of the lip.
  /// `shape`, `borderRadius` and `corners` don't apply: a groove is a
  /// line, with no corners.
  ///
  /// Reads only `edge`, `side`, `padding`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final layered = RawStyleOf([style, theme.grooveStyle], const {});
    final side = layered.side;
    // A cut whose lower lip catches the light: by day as a well's lit edge,
    // by night faintly, where a dark line alone would sink into the ground.
    final lip = side == null && layered.sideColor == null;
    // The lip as deep as the style's depth (none at 0), or its own shadows.
    final depth = layered.depth ?? 1;
    return Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: Container(
        height: side?.width ?? 1,
        decoration: BoxDecoration(
          color:
              side?.color ??
              layered.sideColor ??
              (night ? c.well.withValues(alpha: 0.7) : c.well),
          boxShadow:
              layered.shadows ??
              (lip && depth > 0
                  ? [
                      BoxShadow(
                        color: c.light.withValues(
                          alpha: math.min(1.0, (night ? 0.08 : 0.75) * depth),
                        ),
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('indent', indent))
      ..add(DoubleProperty('endIndent', endIndent));
  }
}

/// A row: [title], a [subtitle] under it, a [leading] glyph or badge, and at
/// its end a [trailingText] value, a [trailing] control or a chevron when it
/// opens something. A press opens a soft well under the row, inset 6 px all
/// round; [selected] warms that plate toward the accent and keeps it.
///
/// ```dart
/// ClayListTile(title: const Text('Reminders'), subtitle: const Text('Every day at 8:00'), onTap: () {})
/// ```
class ClayListTile extends StatelessWidget {
  /// A row titled [title].
  const ClayListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.leadingSize = 36,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.selected = false,
    this.checked,
    this.toggled,
    this.showChevron,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The row's words.
  final Widget title;

  /// A second line under them.
  final Widget? subtitle;

  /// A glyph, an avatar or a swatch before the text. It is decoration and
  /// stays out of what a screen reader hears for the row (an avatar's
  /// monogram would say the title again); words that matter go in [title]
  /// or [subtitle].
  final Widget? leading;

  /// The width of the [leading] slot: 36, a glyph's badge; a file's or
  /// a photo's thumbnail takes more (48) to be made out. The words start
  /// this much further in, and a [ClayGroup] led by the row starts its
  /// dividers with them.
  final double leadingSize;

  /// A control at the row's end (a switch, a checkbox, a key). On a row
  /// that opens something it keeps a node of its own, which a screen reader
  /// reaches apart from the row; on a row that is itself a checkbox or a
  /// switch ([checked], [toggled]) it is the row's.
  final Widget? trailing;

  /// A value at the row's end.
  final String? trailingText;

  /// Called when the row is pressed; null: the row is not a control.
  final VoidCallback? onTap;

  /// Whether the row is the chosen one: the one shown beside the list (a
  /// list beside its detail), or the choice in force (a palette in a list of
  /// them). A screen reader hears it selected.
  final bool selected;

  /// Whether the row is itself a checkbox (a trailing `ClayCheckbox` its
  /// press ticks), and ticked: a screen reader hears a checkbox and its
  /// state, not a button. Null: an ordinary row.
  final bool? checked;

  /// Whether the row is itself a switch (a trailing `ClaySwitch` its press
  /// turns), and on: a screen reader hears a switch and its state, not a
  /// button. Null: an ordinary row.
  final bool? toggled;

  /// Whether a chevron shows at the end; by default when [onTap] is set and
  /// no [trailing] control is. On a checkbox row ([checked]) the end mark is
  /// its tick: false leaves the check to the row's own [leading], as a to-do
  /// list draws it at the start.
  final bool? showChevron;

  /// Whether the row destroys something: its text in the danger text colour.
  final bool isDestructiveAction;

  /// Whether the row is on.
  final bool enabled;

  /// What a screen reader says for the row, when not its text.
  final String? semanticLabel;

  /// This row's own style, over [ClayThemeData.listTileStyle].
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final ClayStyle? style;

  /// Where a row's contents start and end inside it: what else shares a
  /// card with rows (a ring, a heading) stands this far in, on their line.
  static const double inset = ClaySpacing.regular;

  /// Where a row's words start when it has a leading glyph: the margin, a
  /// 36 px badge and the gap after it.
  static const double leadingExtent = inset + 36 + ClaySpacing.medium;

  /// The inset a row's plate keeps from the row's edges, all round.
  static const double plateInset = ClaySpacing.tight;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    Widget body(Set<WidgetState> states) {
      final layered = RawStyleOf(
        [style, theme.listTileStyle],
        {...states, if (selected) WidgetState.selected},
      );
      final disabled = !enabled;
      final pressed = states.contains(WidgetState.pressed);
      final focused = states.contains(WidgetState.focused);
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.textDisabled
              : isDestructiveAction
              ? c.dangerText
              : c.text);
      final chosen = selected && !disabled;
      // A chosen row's second words stand on its warm plate.
      final muted = disabled
          ? c.textDisabled
          : chosen
          ? c.chosenTextSecondary
          : c.textSecondary;
      // A checkbox row with no control of its own at its end draws its
      // tick there, where another row's chevron stands, unless it shows its
      // check at its start itself (showChevron: false).
      final ticks = checked != null && trailing == null && showChevron != false;
      final chevron =
          ticks || (showChevron ?? (onTap != null && trailing == null));
      final rowHeight = subtitle == null
          ? theme.rowHeight
          : theme.rowHeight + 12;
      final largeText = MediaQuery.textScalerOf(context).scale(10) >= 15;
      // The plate keeps to the slab's corners less its inset (family rule
      // 8), unless the row's own style gives it an outline.
      final onSlab = claySlabFor(context, ClayListTile);
      final nested = clayNestedIn(
        ClaySurfaceDecoration.well(c),
        ClaySurfaceDecoration.well(
          c,
          radius: onSlab?.radius ?? theme.shapeScheme.corners.large,
        ).copyWith(shape: onSlab?.shape),
        const EdgeInsets.all(plateInset),
      );
      final plateRadius = nested.radius;
      final ClaySurfaceDecoration plate;
      if (chosen && !pressed) {
        // The chosen row's plate: the clay warmed toward the accent, level
        // with the slab.
        plate =
            ClaySurfaceDecoration.flat(
              c,
              color: clayChosenFill(c),
              radius: plateRadius,
            ).copyWith(
              elevation: 0,
              shadowOpacity: 0,
              // By night the light stays faint, so the ink still reads beside
              // the plate's lit edge.
              lightOpacity: c.brightness == Brightness.dark ? 0.16 : 0.5,
            );
      } else {
        // At rest no plate; under the pointer or the keys the row's clay
        // comes up as a low mound, and a press sinks it into a well.
        plate = clayMound(c, {
          ...states,
          if (focused) WidgetState.hovered,
        }, radius: plateRadius);
      }
      final shown = clayStyledDecoration(
        plate.copyWith(shape: nested.shape),
        theme,
        layered,
        RawCorner.large,
      ).copyWith(focus: focused ? 1 : 0, focusColor: c.focus);
      return Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(plateInset),
              child: AnimatedClaySurface(decoration: shown),
            ),
          ),
          ConstrainedBox(
            constraints: layered.boxOf(BoxConstraints(minHeight: rowHeight)),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: inset,
                    vertical: ClaySpacing.small + 2,
                  ),
              child: LayoutBuilder(
                builder: (context, box) {
                  final titleStyle = theme.textTheme.body
                      .copyWith(
                        color: ink,
                        fontWeight: FontWeight.w500,
                        fontVariations: clayWeight(FontWeight.w500),
                      )
                      .merge(layered.textStyle);
                  final heading = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color: muted,
                          ),
                          // Decoration: it stays out of the row's name.
                          child: ExcludeSemantics(
                            child: SizedBox(
                              width: leadingSize,
                              child: Center(child: leading),
                            ),
                          ),
                        ),
                        const SizedBox(width: ClaySpacing.medium),
                      ],
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            claySlot(
                              title,
                              titleStyle,
                              (w, s) => RawCapCenter(
                                capHeightFactor: ClayTheme.of(context)
                                    .capHeightFactor,
                                child: Text(w, style: s),
                              ),
                            ),
                            if (subtitle != null)
                              claySlot(
                                subtitle!,
                                theme.textTheme.secondary.copyWith(
                                  color: muted,
                                ),
                                (w, s) => Text(w, style: s),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                  double titleFloorOf(double width) {
                    final painter = TextPainter(
                      text: TextSpan(
                        text: clayTextOf(title) ?? '',
                        style: titleStyle,
                      ),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    final w = painter.width;
                    painter.dispose();
                    final lead = leading == null
                        ? 0
                        : leadingSize + ClaySpacing.medium;
                    return math.min(lead + w + 1, width / 2);
                  }

                  final chevronMark = ticks
                      ? ClayCheckMark(
                          value: checked,
                          // The row shows the keys' focus itself.
                          states: {
                            for (final s in states)
                              if (s != WidgetState.focused) s,
                          },
                        )
                      : Transform.flip(
                          flipX:
                              Directionality.of(context) == TextDirection.rtl,
                          child: SizedBox(
                            width: 8,
                            height: 14,
                            child: CustomPaint(
                              painter: ClayChevronRightPainter(muted),
                            ),
                          ),
                        );
                  final valueStyle = theme.textTheme.body.copyWith(
                    color: muted,
                  );
                  // Under large text, on a row narrower than sixteen of its
                  // words' ems (a phone's, at one and a half times the text
                  // and up), the row's end (its value, its control) stands
                  // under its words, the value where they start and the
                  // control at the row's end, as list rows stack at large
                  // text: the words keep the row's width rather than
                  // break a word a line beside it. A list's rows share their
                  // width, so they all stack or none do. On a wider row (a
                  // desk's pane) the end stays beside its words, which wrap
                  // beside it, and goes under them only when it would leave
                  // them less than half the row: that turns on the end's
                  // width, so rows with the same end agree. The chevron
                  // stays beside.
                  final scaler = MediaQuery.textScalerOf(context);
                  final em = scaler.scale(titleStyle.fontSize ?? 16);
                  final narrow = box.maxWidth < 16 * em;
                  if (largeText &&
                      narrow &&
                      (trailing != null || trailingText != null)) {
                    final value = trailingText;
                    // A value starts where the title does; a control keeps
                    // the row's end.
                    final under = value == null
                        ? Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: trailing,
                          )
                        : Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: leading == null
                                  ? 0
                                  : leadingSize + ClaySpacing.medium,
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(value, style: valueStyle)),
                                if (trailing != null) ...[
                                  const SizedBox(width: ClaySpacing.medium),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: box.maxWidth / 2,
                                    ),
                                    child: trailing,
                                  ),
                                ],
                              ],
                            ),
                          );
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              heading,
                              const SizedBox(height: ClaySpacing.small),
                              under,
                            ],
                          ),
                        ),
                        if (chevron) ...[
                          const SizedBox(width: ClaySpacing.small),
                          chevronMark,
                        ],
                      ],
                    );
                  }
                  final end = [
                    if (trailingText != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: box.maxWidth.isFinite
                              ? box.maxWidth * 0.45
                              : double.infinity,
                        ),
                        child: Text(
                          trailingText!,
                          textAlign: TextAlign.end,
                          maxLines: largeText ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: valueStyle,
                        ),
                      ),
                    if (trailing != null) ...[
                      if (trailingText != null)
                        const SizedBox(width: ClaySpacing.medium),
                      // Under large text it may take a line of its own: it
                      // is bounded by the row's width, never its natural one.
                      if (largeText)
                        Flexible(child: trailing!)
                      else
                        // The title keeps its one line beside it (up to half
                        // the row): a wide part shrinks rather than crush the
                        // title into a column of letters.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.max(
                              0,
                              box.maxWidth -
                                  titleFloorOf(box.maxWidth) -
                                  ClaySpacing.medium -
                                  (chevron ? ClaySpacing.regular : 0),
                            ),
                          ),
                          child: trailing,
                        ),
                    ],
                    if (chevron) ...[
                      if (trailingText != null || trailing != null)
                        const SizedBox(width: ClaySpacing.small),
                      chevronMark,
                    ],
                  ];
                  if (largeText && trailing != null) {
                    return _HeadingAndEnd(
                      heading: heading,
                      end: Row(mainAxisSize: MainAxisSize.min, children: end),
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: heading),
                      if (end.isNotEmpty)
                        SizedBox(
                          width: trailing != null || trailingText != null
                              ? ClaySpacing.medium
                              : ClaySpacing.small,
                        ),
                      ...end,
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    if (onTap == null) {
      return Semantics(
        container: true,
        selected: selected ? true : null,
        label: semanticLabel,
        child: body({if (!enabled) WidgetState.disabled}),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      role: toggled != null
          ? RawButtonRole.toggleSwitch
          : checked != null
          ? RawButtonRole.checkbox
          : RawButtonRole.button,
      checked: toggled ?? checked,
      semanticLabel: semanticLabel,
      // A control at the end keeps a node of its own, reached apart from
      // the row, unless the row is that control (a checkbox or switch row).
      mergeSemantics: trailing == null || checked != null || toggled != null,
      builder: (context, states, _) => body(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DoubleProperty('leadingSize', leadingSize, defaultValue: 36))
      ..add(StringProperty('trailingText', trailingText, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

/// A rounded chevron pointing to the end (a row that opens something).
class ClayChevronRightPainter extends CustomPainter {
  /// A chevron of [color].
  ClayChevronRightPainter(this.color);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.2, size.height * 0.12)
        ..lineTo(size.width * 0.8, size.height * 0.5)
        ..lineTo(size.width * 0.2, size.height * 0.88),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(ClayChevronRightPainter old) => old.color != color;
}

/// A small ball of tinted clay holding a glyph: a habit's mark, a setting's
/// kind, an app's brand. [tint] picks one of the look's pastels; with none it
/// takes its palette's own ([ClayColors.paletteTint]), so tiles follow the
/// palette a reader chooses. In dark mode the pastels are deep.
///
/// ```dart
/// const ClayIconTile(tint: ClayTint.mint, child: Icon(IconData(0x41)))
/// ```
class ClayIconTile extends StatelessWidget {
  /// A tile of [tint] holding [child].
  const ClayIconTile({
    super.key,
    required this.child,
    this._tint,
    this.color,
    this.size = 36,
    this.style,
  });

  /// The glyph.
  final Widget child;

  final ClayTint? _tint;

  /// Which pastel it was given. A tile given none reads lilac here and is
  /// moulded in its palette's own pastel ([ClayColors.paletteTint]), lilac in
  /// Clay's own.
  ClayTint get tint => _tint ?? ClayTint.lilac;

  /// A colour of its own instead of [tint].
  final Color? color;

  /// Its side.
  final double size;

  /// This tile's own style, over [ClayThemeData.iconTileStyle]: `fill` the
  /// ball (over [tint] and [color]), `foreground` the glyph.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`
  /// and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.iconTileStyle], const {});
    final fill =
        layered.backgroundColor ?? color ?? c.tint(_tint ?? c.paletteTint);
    final side = layered.squareOf(size);
    return SizedBox.square(
      dimension: side,
      child: ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.raised(c, color: fill, radius: side * 0.36),
          theme,
          layered,
          RawCorner.medium,
        ),
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(
              size: layered.iconSize ?? side * 0.5,
              color: layered.foregroundColor ?? c.onColor(fill),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ClayTint>('tint', _tint, defaultValue: null))
      ..add(DoubleProperty('size', size));
  }
}

/// A Clay card: a raised slab of white clay at the large step, padded 20,
/// holding [child]. With [onTap] it is a control: a press squashes it in.
///
/// ```dart
/// ClayCard(onTap: () {}, child: const Text('Drink water'))
/// ```
class ClayCard extends StatelessWidget {
  /// A card holding [child].
  const ClayCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(ClaySpacing.roomy),
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// What the card holds.
  final Widget child;

  /// Called when the card is pressed; null: it is not a control.
  final VoidCallback? onTap;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// Its clay's colour (a pastel); white clay by default.
  final Color? color;

  /// What a screen reader says for a pressable card.
  final String? semanticLabel;

  /// This card's own style, over [ClayThemeData.cardStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    Widget face(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.cardStyle], states);
      final fill = color ?? layered.backgroundColor ?? c.clay;
      final radius = clayCornerRadius(theme, layered, RawCorner.large);
      return AnimatedClaySurface(
        decoration:
            clayStyledDecoration(
              ClaySurfaceDecoration.raised(c, color: fill, radius: radius),
              theme,
              layered,
              RawCorner.large,
            ).copyWith(
              press: states.contains(WidgetState.pressed) ? 0.6 : 0,
              lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
              focus: states.contains(WidgetState.focused) ? 1 : 0,
            ),
        child: Padding(
          padding: layered.padding(Directionality.of(context)) ?? padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: c.onColor(fill)).merge(layered.textStyle),
            child: child,
          ),
        ),
      );
    }

    if (onTap == null) return face(const {});
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => face(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
    );
  }
}

/// A row's heading at its start and its end part at its end: beside it
/// while the end leaves the heading half the row and its longest word (the
/// heading wraps in what is left), else under it, still at the end. The
/// heading keeps its start either way, and the choice turns on the end's
/// width alone, so a list's rows with the same end make the same one.
class _HeadingAndEnd extends MultiChildRenderObjectWidget {
  _HeadingAndEnd({required Widget heading, required Widget end})
    : super(children: [heading, end]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeadingAndEnd(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeadingAndEnd renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _HeadingAndEndData extends ContainerBoxParentData<RenderBox> {}

class _RenderHeadingAndEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeadingAndEndData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeadingAndEndData> {
  _RenderHeadingAndEnd(this._textDirection);

  // Between the heading and the part beside it, and above the part under it.
  static const double _gap = ClaySpacing.medium;
  static const double _runGap = ClaySpacing.small;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeadingAndEndData) {
      child.parentData = _HeadingAndEndData();
    }
  }

  RenderBox get _heading => firstChild!;
  RenderBox get _end => lastChild!;

  // Lays the two out (or measures them dry) and says where each goes.
  (Size, Offset, Offset) _arrange(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) size,
  ) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final end = size(_end, loose);
    // Unbounded, the two stand side by side at their own widths. Bounded,
    // the end stays beside while it leaves the words half the row and their
    // longest word, and the words wrap in what it leaves them.
    final bounded = constraints.hasBoundedWidth;
    final room = constraints.maxWidth - _gap - end.width;
    final beside =
        !bounded ||
        room >=
            math.max(
              constraints.maxWidth / 2,
              _heading.getMinIntrinsicWidth(double.infinity),
            );
    final heading = size(
      _heading,
      beside && bounded ? BoxConstraints(maxWidth: room) : loose,
    );
    final width = bounded
        ? constraints.maxWidth
        : heading.width + _gap + end.width;
    final rtl = _textDirection == TextDirection.rtl;
    double startOf(double w) => rtl ? width - w : 0;
    double endOf(double w) => rtl ? 0 : width - w;
    if (beside) {
      final height = math.max(heading.height, end.height);
      return (
        constraints.constrain(Size(width, height)),
        Offset(startOf(heading.width), (height - heading.height) / 2),
        Offset(endOf(end.width), (height - end.height) / 2),
      );
    }
    return (
      constraints.constrain(Size(width, heading.height + _runGap + end.height)),
      Offset(startOf(heading.width), 0),
      Offset(endOf(end.width), heading.height + _runGap),
    );
  }

  @override
  void performLayout() {
    final (box, heading, end) = _arrange(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    size = box;
    (_heading.parentData! as _HeadingAndEndData).offset = heading;
    (_end.parentData! as _HeadingAndEndData).offset = end;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, (child, c) => child.getDryLayout(c)).$1;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _heading.getMinIntrinsicWidth(height),
    _end.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _heading.getMaxIntrinsicWidth(height) +
      _gap +
      _end.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _arrange(
    BoxConstraints(maxWidth: width),
    (child, c) => child.getDryLayout(c),
  ).$1.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
