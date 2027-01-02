/// Sketch's list rows and groups, section headings, dividers, cards and stats.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart';
import 'icons.dart';
import 'parts/choice_faces.dart';
import 'parts/ink_layers.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'effects.dart';
import 'parts/words.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatGroup, RawStatTrend;

/// The heading of a section, with an optional [trailing] button at its end.
///
/// ```dart
/// const SketchSectionHeader(Text('Reading now'))
/// ```
///
/// {@category Lists and data}
class SketchSectionHeader extends StatelessWidget {
  /// A heading with [title].
  const SketchSectionHeader(this.title, {super.key, this.trailing, this.style});

  /// The heading, usually a [Text].
  final Widget title;

  /// A widget at the end, such as a "See all" button.
  final Widget? trailing;

  /// The style; it overrides [SketchThemeData.sectionHeaderStyle]. `side` is
  /// the line under the heading. It has no background, shape or shadow.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`. Also uses
  /// `alignment`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final rule = layered.side;
    final words = Semantics(
      header: true,
      child: CustomPaint(
        foregroundPainter: _UnderlinePainter(
          color: rule?.style == BorderStyle.none
              ? const Color(0x00000000)
              : rule?.color ?? layered.sideColor ?? theme.colors.pencil,
          width: rule?.width ?? 1.2,
          seed: sketchSeed('head${sketchStringOf(title)}'),
          rtl: Directionality.of(context) == TextDirection.rtl,
          effects: theme.effects,
        ),
        // Room under the words for the rule, clear of their descenders.
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: sketchSlotText(
            title,
            style: theme.textTheme.section
                .merge(layered.textStyle)
                .copyWith(color: layered.foregroundColor),
          ),
        ),
      ),
    );
    final header = sketchSized(
      layered,
      Padding(
        padding: sketchPadding(
          layered,
          context,
          const EdgeInsets.only(bottom: SketchSpacing.small),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Align(
                alignment:
                    layered.alignment ?? AlignmentDirectional.bottomStart,
                child: words,
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: SketchSpacing.regular),
              trailing!,
            ],
          ],
        ),
      ),
    );
    // For the contents of a page.
    final name = sketchStringOf(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.width,
    required this.seed,
    required this.rtl,
    required this.effects,
  });

  final Color color;
  final double width;
  final int seed;
  final bool rtl;
  final SketchEffects effects;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 1;
    final reach = size.width + 6;
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed),
      Offset(rtl ? size.width : 0, y),
      Offset(rtl ? size.width - reach : reach, y - 0.6),
      2.2 * effects.line,
      3 * effects.past,
    );
    SketchPencil.ink(
      canvas,
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color ||
      old.width != width ||
      old.seed != seed ||
      old.rtl != rtl ||
      old.effects != effects;
}

/// A line between rows or sections.
///
/// ```dart
/// const SketchDivider(indent: 16)
/// ```
///
/// {@category Lists and data}
class SketchDivider extends StatelessWidget {
  /// A line that begins [indent] after the start and ends [endIndent] before
  /// the end.
  const SketchDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.seed,
    this.style,
  });

  /// The space before the line.
  final double indent;

  /// The space after the line.
  final double endIndent;

  /// The number that decides how the line wobbles. Give each divider of a list
  /// its index, so that no two are the same.
  final int? seed;

  /// The style; it overrides [SketchThemeData.dividerStyle]. `side` is the
  /// line. `padding` counts only without [indent] and [endIndent].
  ///
  /// Uses only `sideColor`, `side`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final layered = RawStyleOf([style, theme.dividerStyle], const {});
    final side = layered.side;
    final own = EdgeInsetsDirectional.only(start: indent, end: endIndent);
    return Padding(
      padding: indent != 0 || endIndent != 0
          ? own
          : sketchPadding(layered, context, own),
      // One pixel in the layout; the line wanders up into the row before
      // (painted under it), never down under the row after, which would
      // cover its wander and leave it ruled.
      child: sketchSized(
        layered,
        LimitedBox(
          maxWidth: 0,
          child: SizedBox(
            height: 1,
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minHeight: 8,
              maxHeight: 8,
              child: SketchRule(
                color: side?.style == BorderStyle.none
                    ? const Color(0x00000000)
                    : side?.color ?? layered.sideColor ?? theme.colors.hairline,
                width: side?.width ?? 1,
                seed: seed ?? 0x6476,
                child: const SizedBox(height: 8, width: double.infinity),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A group of rows in one box, with lines between them, an optional [header]
/// above and a [footer] below.
///
/// ```dart
/// SketchListGroup(header: const Text('Reading'), children: [SketchSwitchListTile(title: const Text('Reminders'), value: on, onChanged: setOn)])
/// ```
///
/// {@category Lists and data}
class SketchListGroup extends StatelessWidget {
  /// A group of [children].
  const SketchListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The heading above the group, usually a [Text].
  final Widget? header;

  /// A note below the group.
  final Widget? footer;

  /// The style; it overrides [SketchThemeData.listGroupStyle].
  /// `foregroundColor` and `textStyle` are for the [footer].
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listGroupStyle], const {});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) SketchSectionHeader(header!),
        sketchSized(
          layered,
          SketchWallFrame(
            seed: sketchSeed(
              'group${sketchStringOf(header) ?? children.length}',
            ),
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.surface,
                edge: c.pencil,
                stroke: theme.stroke,
                wobbleScale: 1.1,
                drawnShadow: theme.shadow,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.medium),
                  const Size(320, 120),
                ),
              ),
              corners: const RawCorners.all(RawCorner.medium),
              size: const Size(320, 120),
            ),
            child: Padding(
              padding: sketchPadding(
                layered,
                context,
                const EdgeInsets.symmetric(vertical: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in children.indexed)
                    _Divided(
                      key: row.key == null ? null : ValueKey<Key>(row.key!),
                      seed: i,
                      child: row,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SketchSpacing.regular,
              top: SketchSpacing.small,
            ),
            child: sketchSlotText(
              footer!,
              style: theme.textTheme.bodySmall
                  .merge(layered.textStyle)
                  .copyWith(color: layered.foregroundColor),
            ),
          ),
      ],
    );
  }
}

// A group's row under the hairline that parts it from the one before
// (none over the first): the line is drawn over both rows, so a row's own
// paper (a swipe row's) never covers its wander.
class _Divided extends StatelessWidget {
  const _Divided({super.key, required this.seed, required this.child});

  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      Padding(
        padding: EdgeInsets.only(top: seed > 0 ? 1 : 0),
        child: child,
      ),
      if (seed > 0)
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: IgnorePointer(
            child: SketchDivider(indent: SketchSpacing.regular, seed: seed),
          ),
        ),
    ],
  );
}

/// A row of a list, with a [title] and optional widgets at both ends. With
/// [onTap] it can be pressed.
///
/// ```dart
/// SketchListTile(leading: const SketchIcon(SketchIcons.bookOpen), title: const Text('The Overstory'), subtitle: const Text('Richard Powers'), onTap: open)
/// ```
///
/// {@category Lists and data}
class SketchListTile extends StatelessWidget {
  /// A row with [title].
  const SketchListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.showChevron,
    this.focusNode,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// An icon or a small picture at the start.
  final Widget? leading;

  /// A widget at the end. If it is a button, a press on it doesn't press the
  /// row.
  final Widget? trailing;

  /// A short text at the end, such as "Daily". It goes below the title when the
  /// row is narrow.
  final String? value;

  /// The width below which [value] goes below the title, at the normal text
  /// size.
  static const double valueBesideWidth = 300;

  /// Called when the row is pressed; null for a row that isn't a button.
  final VoidCallback? onTap;

  /// Whether it is the selected row, such as the one whose details are beside
  /// the list.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// Whether an arrow at the end shows that the row opens something. Null shows
  /// it when there is an [onTap] and no [trailing].
  final bool? showChevron;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [SketchThemeData.listTileStyle]. A row has no
  /// outline: `side`, `shape`, `borderRadius`, `corners` and `shadows` do
  /// nothing.
  ///
  /// Doesn't use `sideColor` and `motion`.
  final SketchStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listTileStyle], states);
    final off = states.contains(WidgetState.disabled);
    final words = layered.foregroundColor ?? (off ? c.disabledText : c.text);
    final chevron = showChevron ?? (onTap != null && trailing == null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final chosen = selected && !off ? c.accent.withValues(alpha: 0.14) : null;
    final over = sketchChoiceOverlay(c, states);
    // The pointer's and a press's wash lie over the chosen row's, as
    // Material's state layers do: it stays the chosen one under either.
    final wash =
        layered.overlayColor?.resolve(states) ??
        (chosen == null || over == null
            ? over ?? chosen
            : Color.alphaBlend(over, chosen));
    final paper = layered.backgroundColor;
    final titleText = title is Text ? (title as Text).data : null;
    return sketchLayers(
      layered,
      states,
      ColoredBox(
        color: wash == null
            ? (paper ?? const Color(0x00000000))
            : paper == null
            ? wash
            : Color.alphaBlend(wash, paper),
        child: ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: theme.density.height(
              subtitle == null ? 52 : 64,
              least: subtitle == null ? 44 : 56,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: SketchSpacing.regular,
                  vertical: SketchSpacing.small + 2,
                ),
            child: LayoutBuilder(
              builder: (context, box) {
                // Under 300 dp a unit of text scale, the value goes under the title,
                // so neither is cut.
                final valueUnder =
                    box.maxWidth <
                    valueBesideWidth *
                        MediaQuery.textScalerOf(context).scale(16) /
                        16;
                return Row(
                  children: [
                    if (leading != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color:
                              layered.iconColor ??
                              (off
                                  ? c.disabledText
                                  : selected
                                  ? c.accent
                                  : c.textMuted),
                        ),
                        child: leading!,
                      ),
                      const SizedBox(width: SketchSpacing.medium + 2),
                    ],
                    Expanded(
                      child: RawBesideOrUnder(
                        spacing: SketchSpacing.medium,
                        // Clear of the focus zigzag under the words above it.
                        underSpacing: 6,
                        end: value == null || valueUnder
                            ? null
                            : Text(value!, style: theme.textTheme.bodySmall),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _underLast(
                            shown: states.contains(WidgetState.focused),
                            seed: sketchSeed(titleText),
                            [
                              DefaultTextStyle(
                                style: theme.textTheme.body
                                    .merge(layered.textStyle)
                                    .copyWith(color: words),
                                child: title,
                              ),
                              if (subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.bodySmall.copyWith(
                                      color: off ? c.disabledText : null,
                                    ),
                                    child: subtitle!,
                                  ),
                                ),
                              if (value != null && valueUnder)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    value!,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: SketchSpacing.medium),
                      trailing!,
                    ],
                    if (chevron) ...[
                      const SizedBox(width: SketchSpacing.small),
                      // The chevron as it reads left to right, mirrored right to left.
                      Transform.flip(
                        flipX: rtl,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: sketchGlyph(
                            context,
                            RawGlyph.chevronEnd,
                            size: layered.iconSize ?? 18,
                            color:
                                layered.iconColor ??
                                (off ? c.disabledText : c.textMuted),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return MergeSemantics(
        child: Builder(
          builder: (context) =>
              _face(context, {if (!enabled) WidgetState.disabled}),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap : null,
      focusNode: focusNode,
      selected: selected,
      semanticSelected: selected ? true : null,
      // A control at the row's end (its menu, a switch) keeps a node of its
      // own, which a screen reader reaches apart from the row; the row's
      // words still name the row.
      mergeSemantics: trailing == null,
      mouseCursor: sketchCursor([style, SketchTheme.of(context).listTileStyle]),
      builder: (context, states, _) => _face(context, states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('tappable', value: onTap != null, ifTrue: 'tappable'));
  }
}

/// A row of a list with a switch at its end. A press anywhere on the row turns
/// it on or off.
///
/// ```dart
/// SketchSwitchListTile(title: const Text('Reminders'), value: on, onChanged: (v) => setState(() => on = v))
/// ```
///
/// {@category Forms}
class SketchSwitchListTile extends StatelessWidget {
  /// A row with [title] and a switch.
  const SketchSwitchListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.style,
    this.switchStyle,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// A second line below the title.
  final Widget? subtitle;

  /// An icon at the start.
  final Widget? leading;

  /// The style; it overrides [SketchThemeData.listTileStyle]. The switch has
  /// [switchStyle]. A row has no outline: `side`, `shape`, `borderRadius`,
  /// `corners` and `shadows` do nothing.
  final SketchStyle? style;

  /// The style of the switch; it overrides [SketchThemeData.switchStyle].
  final SketchStyle? switchStyle;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      role: RawButtonRole.toggleSwitch,
      checked: value,
      mergeSemantics: true,
      mouseCursor: sketchCursor([style, SketchTheme.of(context).listTileStyle]),
      builder: (context, states, _) {
        final theme = SketchTheme.of(context);
        final c = theme.colors;
        final layered = RawStyleOf([style, theme.listTileStyle], states);
        final off = states.contains(WidgetState.disabled);
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final paper = layered.backgroundColor;
        return sketchLayers(
          layered,
          states,
          ColoredBox(
            color: wash == null
                ? (paper ?? const Color(0x00000000))
                : paper == null
                ? wash
                : Color.alphaBlend(wash, paper),
            child: ConstrainedBox(
              constraints: sketchConstraints(
                layered,
                minHeight: theme.density.height(
                  subtitle == null ? 52 : 64,
                  least: subtitle == null ? 44 : 56,
                ),
              ),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  // A row's sides, so the switch ends where another row's
                  // trailing control does.
                  const EdgeInsetsDirectional.only(
                    start: SketchSpacing.regular,
                    end: SketchSpacing.regular,
                    top: 6,
                    bottom: 6,
                  ),
                ),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color:
                              layered.iconColor ??
                              (off ? c.disabledText : c.textMuted),
                        ),
                        child: leading!,
                      ),
                      const SizedBox(width: SketchSpacing.medium + 2),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _underLast(
                          shown: states.contains(WidgetState.focused),
                          [
                            DefaultTextStyle(
                              style: theme.textTheme.body
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color:
                                        layered.foregroundColor ??
                                        (off ? c.disabledText : c.text),
                                  ),
                              child: title,
                            ),
                            if (subtitle != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: DefaultTextStyle(
                                  style: theme.textTheme.bodySmall,
                                  child: subtitle!,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: SketchSpacing.medium),
                    // The row is the target; the face shows its state and the
                    // title's zigzag the focus.
                    ExcludeSemantics(
                      child: SketchSwitchIndicator(
                        states: states,
                        value: value,
                        onChanged: onChanged,
                        showsFocus: false,
                        style: switchStyle,
                        seed: sketchSeed(
                          title is Text ? (title as Text).data : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'),
    );
  }
}

/// A card: a box with an outline round its [child]. With [onTap] it can be
/// pressed.
///
/// ```dart
/// SketchCard(child: Text('Started Nov 12, 2026', style: SketchTheme.of(context).textTheme.bodySmall))
/// ```
///
/// {@category Lists and data}
class SketchCard extends StatelessWidget {
  /// A card with [child].
  const SketchCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.featured = false,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The space between the card's edge and [child]; null uses the style's, or
  /// else 16. With [EdgeInsets.zero] a picture or rows fill the card and take
  /// its corners.
  final EdgeInsetsGeometry? padding;

  /// Called when it is pressed; null for a card that isn't a button.
  final VoidCallback? onTap;

  /// Whether it stands out, with a stronger outline.
  final bool featured;

  /// The name for a screen reader. Used only with [onTap].
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.cardStyle]. [padding] comes
  /// before its `padding`.
  ///
  /// Also uses `alignment`.
  final SketchStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], states);
    final wash =
        layered.overlayColor?.resolve(states) ??
        (states.contains(WidgetState.pressed)
            ? c.pressOverlay
            : states.contains(WidgetState.hovered)
            ? c.hoverOverlay
            : null);
    final direction = Directionality.of(context);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        fill: c.raised,
        edge: featured ? c.textMuted : c.pencil,
        stroke: theme.stroke,
        emphasis: featured ? 1 : 0,
        overlay: wash,
        wobbleScale: 1.1,
        drawnShadow: theme.shadow,
        radii: theme.radiiFor(
          const RawCorners.all(RawCorner.medium),
          const Size(320, 160),
        ),
      ),
      corners: const RawCorners.all(RawCorner.medium),
      size: const Size(320, 160),
    );
    final room =
        padding ??
        sketchPadding(
          layered,
          context,
          const EdgeInsets.all(SketchSpacing.regular),
        );
    final inside = _InsideFrame(ink, direction);
    final flush = inside.cuts(room.resolve(direction));
    return SketchScribble(
      shown: states.contains(WidgetState.focused),
      width: 40,
      gap: 3,
      seed: sketchSeed(semanticLabel),
      child: sketchSized(
        layered,
        sketchLayers(
          layered,
          states,
          SketchFrame(
            seed: sketchSeed('card${semanticLabel ?? featured}'),
            spring: sketchSpring(layered),
            decoration: ink,
            child: ClipPath(
              clipper: flush ? inside : null,
              clipBehavior: flush ? Clip.antiAlias : Clip.none,
              child: Padding(
                padding: room,
                child: sketchContent(
                  layered,
                  child: sketchAligned(layered, child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Builder(builder: (context) => _face(context, const {}));
    }
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      mouseCursor: sketchCursor([style, SketchTheme.of(context).cardStyle]),
      builder: (context, states, _) => _face(context, states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('featured', value: featured, ifTrue: 'featured'))
      ..add(FlagProperty('tappable', value: onTap != null, ifTrue: 'tappable'));
  }
}

// A clip inside a card's drawn line, as far from it as a [SketchMedia]'s
// picture stands: what a card with little room round it holds, a picture or
// rows, leaves the line and its corners whole.
class _InsideFrame extends CustomClipper<Path> {
  const _InsideFrame(this.decoration, this.direction);

  final SketchDecoration decoration;
  final TextDirection direction;

  static const double _inset = 3;

  Path _of(Rect box) => sketchDecorationOutline(
    sketchNested(decoration, _inset, direction),
    box.deflate(_inset),
    direction,
  );

  // Whether a box of content with [room] round it runs past the outline.
  bool cuts(EdgeInsets room) {
    const box = Rect.fromLTWH(0, 0, 1000, 1000);
    final content = room.deflateRect(box);
    final outline = _of(box);
    return !outline.contains(content.topLeft) ||
        !outline.contains(content.topRight) ||
        !outline.contains(content.bottomLeft) ||
        !outline.contains(content.bottomRight);
  }

  @override
  Path getClip(Size size) => _of(Offset.zero & size);

  @override
  bool shouldReclip(_InsideFrame old) =>
      old.decoration != decoration || old.direction != direction;
}

/// A number that matters, in a card, with its name, how much it changed, a
/// small line chart and a note.
///
/// Set [increaseIsPositive] to false where a rise is bad, such as for costs. If
/// [label] or [value] isn't a [Text], set [semanticLabel] and [semanticValue];
/// without them the [change] doesn't show.
///
/// Put a [RawStatGroup] round stats that are side by side, so that their
/// numbers have the same size.
///
/// ```dart
/// const SketchStat(value: Text('14'), label: Text('Books this year'))
/// ```
///
/// {@category Lists and data}
class SketchStat extends StatelessWidget {
  /// A stat with [value], called [label].
  const SketchStat({
    super.key,
    required this.value,
    required this.label,
    this.note,
    this.style,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.footnote,
    this.history,
    this.historySummary,
    this.semanticLabel,
    this.semanticValue,
    this.valueParts,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// The number, usually a [Text].
  final Widget value;

  /// What the number is.
  final Widget label;

  /// A note below the number, such as "4 more than last year". With a [change]
  /// it is after that, such as "vs last year".
  final Widget? note;

  /// The style; it overrides [SketchThemeData.statStyle] and
  /// [SketchThemeData.cardStyle]. `foregroundColor` and `textStyle` are for the
  /// number.
  ///
  /// Also uses `alignment`.
  final SketchStyle? style;

  /// How much the number changed, as text without a sign, such as "12%". Needs
  /// a [trend].
  final String? change;

  /// Whether the number went up, went down or stayed.
  final RawStatTrend? trend;

  /// Whether a rise is good, as for sales, or bad, as for costs. It decides the
  /// colour of the [change].
  final bool increaseIsPositive;

  /// A note at the bottom of the card, such as "Updated 5 min ago".
  final String? footnote;

  /// Earlier values for a small line chart, the oldest first.
  final List<double>? history;

  /// What the line chart shows, for a screen reader, such as "rising all week";
  /// null says nothing.
  final String? historySummary;

  /// The name for a screen reader. Needed if [label] isn't a [Text].
  final String? semanticLabel;

  /// The number for a screen reader. Needed if [value] isn't a [Text].
  final String? semanticValue;

  /// The number in pieces, so that its units can be smaller, such as
  /// `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`; null shows
  /// [value]. A screen reader still reads [value].
  final List<RawStatValuePart>? valueParts;

  @override
  Widget build(BuildContext context) {
    final name = semanticLabel ?? sketchStringOf(label);
    final figure = semanticValue ?? sketchStringOf(value);
    if (name == null || figure == null) {
      return MergeSemantics(child: _card(context, null));
    }
    return RawStat(
      label: name,
      value: figure,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: sketchStringOf(note),
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      valueParts: valueParts,
      builder: _card,
    );
  }

  Widget _card(BuildContext context, RawStatDetails? d) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final own = style?.merge(theme.statStyle) ?? theme.statStyle;
    final layered = RawStyleOf([own], const {});
    final figureStyle = type.figure
        .copyWith(fontSize: 28, height: 36 / 28, fontWeight: FontWeight.w700)
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor);
    final parts = valueParts;
    final Widget figure = RawCapCenter(
      capHeightFactor: type.textCapHeightFactor,
      // Numbers and units: the units smaller, in the muted ink, on the
      // figure's baseline.
      child: parts == null
          ? sketchSlotText(value, style: figureStyle)
          : Text.rich(
              TextSpan(
                children: [
                  for (final part in parts)
                    TextSpan(
                      text: part.text,
                      style: part.isUnit
                          ? TextStyle(
                              fontSize: (figureStyle.fontSize ?? 28) * 0.6,
                              color: c.textMuted,
                            )
                          : null,
                    ),
                ],
              ),
              style: figureStyle,
            ),
    );
    final signed = d?.signedChange;
    final tone = switch (d?.sentiment) {
      RawStatSentiment.positive => c.success,
      RawStatSentiment.negative => c.danger,
      _ => c.textMuted,
    };
    final series = d?.history ?? history ?? const <double>[];
    final foot = d?.footnote ?? footnote;
    return SketchCard(
      style: own,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sketchSlotText(label, style: type.label.copyWith(color: c.textMuted)),
          const SizedBox(height: SketchSpacing.tight),
          if (d == null) figure else RawStatValue(fit: true, child: figure),
          if (signed != null) ...[
            const SizedBox(height: SketchSpacing.tight),
            // The change, then the note; at large text the note goes under it.
            Wrap(
              spacing: SketchSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (d!.trend != RawStatTrend.flat) ...[
                      SketchIcon(
                        d.trend == RawStatTrend.up
                            ? SketchIcons.arrowUp
                            : SketchIcons.arrowDown,
                        size: 16,
                        color: tone,
                      ),
                      const SizedBox(width: SketchSpacing.tight),
                    ],
                    Flexible(
                      child: Text(
                        signed,
                        style: type.strong.copyWith(color: tone),
                      ),
                    ),
                  ],
                ),
                if (note != null) sketchSlotText(note!, style: type.bodySmall),
              ],
            ),
          ] else if (note != null) ...[
            const SizedBox(height: SketchSpacing.tight),
            sketchSlotText(note!, style: type.bodySmall),
          ],
          if (series.length > 1) ...[
            const SizedBox(height: SketchSpacing.small),
            LayoutBuilder(
              builder: (context, box) => SketchSparkline(
                values: series,
                semanticLabel: d?.label ?? '',
                width: box.maxWidth,
                height: 32,
              ),
            ),
          ],
          if (foot != null) ...[
            const SizedBox(height: SketchSpacing.small),
            Text(foot, style: type.labelSmall.copyWith(color: c.textMuted)),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'increase is negative',
        ),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      );
  }
}

/// The lines of a row, with the line for the keyboard focus under the last one.
List<Widget> _underLast(List<Widget> lines, {required bool shown, int? seed}) =>
    [
      ...lines.take(lines.length - 1),
      SketchScribble(shown: shown, seed: seed, child: lines.last),
    ];
