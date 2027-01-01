/// Claymorphism's lists: section headers, groups, rows, cards and the small
/// icons in rows.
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

/// The heading of a section, with a [trailing] button at its end.
///
/// ```dart
/// const ClaySectionHeader(Text('Morning'))
/// ```
class ClaySectionHeader extends StatelessWidget {
  /// A heading with [label].
  const ClaySectionHeader(this.label, {super.key, this.trailing, this.style});

  /// The heading.
  final Widget label;

  /// A widget at the end, such as a "See all" button.
  final Widget? trailing;

  /// The style; it overrides [ClayThemeData.sectionHeaderStyle]. Uses only
  /// `foregroundColor`, `padding` and `textStyle`.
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
    final header = Semantics(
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
    // For the contents of a page.
    final name = clayTextOf(label);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// Rows of a list together on one card, with lines between them, such as
/// [ClayListTile]s. It can have a [header] above and a [footer] below.
///
/// ```dart
/// ClayGroup(header: const Text('Reminders'), children: [ClayListTile(title: const Text('Morning check-in'), trailingText: '8:00')])
/// ```
class ClayGroup extends StatelessWidget {
  /// A group with the rows [children].
  const ClayGroup({
    super.key,
    required this.children,
    this.header,
    this.headerTrailing,
    this.footer,
    this.dividerIndent,
    this.style,
  });

  /// The rows, in order.
  final List<Widget> children;

  /// The heading above the card.
  final Widget? header;

  /// A widget at the end of the [header], such as a button.
  final Widget? headerTrailing;

  /// A text below the card.
  final Widget? footer;

  /// The space before the lines between the rows; null begins them at the text
  /// of the first row.
  final double? dividerIndent;

  /// The style; it overrides [ClayThemeData.groupStyle]. It is for the card,
  /// which clips the rows at its corners.
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `iconSize`.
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
            padding:
                (pad ?? EdgeInsets.zero) +
                EdgeInsets.only(
                  bottom: claySeamUnder(context, depth: layered.depth),
                ),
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

/// A line between two rows on a card.
///
/// ```dart
/// const ClayGroove(indent: ClayListTile.inset)
/// ```
class ClayGroove extends StatelessWidget {
  /// A line from [indent] to [endIndent].
  const ClayGroove({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// The style; it overrides [ClayThemeData.grooveStyle]. `side` is the line,
  /// `padding` the space round it, and `depth` 0 leaves out its light edge.
  /// Uses only `sideColor`, `side`, `padding`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final layered = RawStyleOf([style, theme.grooveStyle], const {});
    final side = layered.side;
    // A cut whose lower lip catches the light: in light mode as a well's lit
    // edge, in dark mode faintly, where a dark line alone would sink into the
    // ground.
    final lip = side == null && layered.sideColor == null;
    // The lip as deep as the style's depth (none at 0), or its own shadows.
    final depth = layered.depth ?? 1;
    return Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: Container(
        height: side?.width ?? 1,
        decoration: RawBoxDecoration(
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

/// A row of a list, with a [title], a [subtitle] below it and optional widgets
/// at both ends. With [onTap] it can be pressed.
///
/// ```dart
/// ClayListTile(title: const Text('Reminders'), subtitle: const Text('Every day at 8:00'), onTap: () {})
/// ```
class ClayListTile extends StatelessWidget {
  /// A row with [title].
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
    this.focusNode,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// An icon, an avatar or a small picture at the start. A screen reader
  /// doesn't read it.
  final Widget? leading;

  /// The width of [leading]: 36 by default, or more for a picture. The text of
  /// the row and the lines of its [ClayGroup] begin after it.
  final double leadingSize;

  /// A widget at the end, such as a switch or a button. A screen reader reads
  /// it apart from the row, unless the row is a checkbox or a switch itself;
  /// see [checked] and [toggled].
  final Widget? trailing;

  /// A value as text at the end.
  final String? trailingText;

  /// Called when the row is pressed; null for a row that isn't a button.
  final VoidCallback? onTap;

  /// Whether it is the selected row, such as the one whose details are beside
  /// the list.
  final bool selected;

  /// Whether the row is a checkbox that is checked; null for an ordinary row. A
  /// press on the row then changes it, in your [onTap].
  final bool? checked;

  /// Whether the row is a switch that is on; null for an ordinary row. A press
  /// on the row then changes it, in your [onTap].
  final bool? toggled;

  /// Whether an arrow at the end shows that the row opens something. Null shows
  /// it when there is an [onTap] and no [trailing]. In a row with [checked],
  /// false leaves out the check mark at the end.
  final bool? showChevron;

  /// Whether the row destroys something. Its text is then red.
  final bool isDestructiveAction;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null reads the texts of the row.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The style; it overrides [ClayThemeData.listTileStyle].
  ///
  /// Doesn't use `backgroundColor`.
  final ClayStyle? style;

  /// The space between the edge of a row and its content. Use it for other
  /// widgets on the same card, so that they are in line with the rows.
  static const double inset = ClaySpacing.regular;

  /// How far from the start the title begins in a row with a [leading] icon.
  static const double leadingExtent = inset + 36 + ClaySpacing.medium;

  /// The space between the edge of a row and the surface that shows when it is
  /// pressed.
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
      final slabRadius = onSlab?.radius ?? theme.shapeScheme.corners.large;
      final around = EdgeInsets.all(
        onSlab == null
            ? plateInset
            : clayPlateInset(slabRadius, theme.rowHeight),
      );
      final nested = clayNestedIn(
        ClaySurfaceDecoration.well(c),
        ClaySurfaceDecoration.well(
          c,
          radius: slabRadius,
        ).copyWith(shape: onSlab?.shape),
        around,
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
              // In dark mode the light stays faint, so the ink still reads
              // beside the plate's lit edge.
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
              padding: around,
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
      focusNode: focusNode,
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

/// Draws an arrow that points to the right.
class ClayChevronRightPainter extends CustomPainter {
  /// An arrow in [color].
  ClayChevronRightPainter(this.color);

  /// The colour.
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

/// An icon on a small coloured circle, such as for a setting at the start of
/// its row.
///
/// ```dart
/// const ClayIconTile(tint: ClayTint.mint, child: Icon(IconData(0x41)))
/// ```
class ClayIconTile extends StatelessWidget {
  /// An icon, [child], on a circle.
  const ClayIconTile({
    super.key,
    required this.child,
    this._tint,
    this.color,
    this.size = 36,
    this.style,
  });

  /// The icon.
  final Widget child;

  final ClayTint? _tint;

  /// The pastel colour of the circle. If none is given, the circle has the
  /// colour of its palette, [ClayColors.paletteTint].
  ClayTint get tint => _tint ?? ClayTint.lilac;

  /// A colour of your own in place of [tint].
  final Color? color;

  /// The width and height.
  final double size;

  /// The style; it overrides [ClayThemeData.iconTileStyle]. `backgroundColor`
  /// is for the circle, in place of [tint] and [color], and `foregroundColor`
  /// for the icon.
  ///
  /// Doesn't use `padding` and `textStyle`.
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
          ClaySurfaceDecoration.raised(
            c,
            color: fill,
            radius: clayHeldCorner(theme, side * 0.36),
          ),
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

/// A card: a raised surface with [child] on it. With [onTap] the whole card can
/// be pressed.
///
/// ```dart
/// ClayCard(onTap: () {}, child: const Text('Drink water'))
/// ```
class ClayCard extends StatelessWidget {
  /// A card with [child].
  const ClayCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(ClaySpacing.roomy),
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// Called when it is pressed; null for a card that isn't a button.
  final VoidCallback? onTap;

  /// The space between the card's edge and [child].
  final EdgeInsetsGeometry padding;

  /// The colour of the card, such as a pastel colour; null uses that of the
  /// theme.
  final Color? color;

  /// The name for a screen reader. Used only with [onTap].
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.cardStyle].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    Widget face(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.cardStyle], states);
      final fill = color ?? layered.backgroundColor ?? c.clay;
      final radius = clayCornerRadius(theme, layered, RawCorner.large);
      final room =
          layered.padding(Directionality.of(context)) ??
          padding.resolve(Directionality.of(context));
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
          // A picture that fills the card to its edge covers its foot too.
          padding: room.bottom > 0
              ? room +
                    EdgeInsets.only(
                      bottom: claySeamUnder(context, depth: layered.depth),
                    )
              : room,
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

/// The title of a row with a widget at its end, or below it if the title would
/// get less than half the row.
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
