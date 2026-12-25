/// Sketch's lists and cards: a box drawn round a group of rows, hand
/// hairlines between them, section heads in the hand underlined once, and
/// cards.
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

export 'package:ui_core/ui_core.dart' show RawStatTrend;

/// A section's head: its name in the hand, underlined once in pencil, with
/// an optional [trailing] key at its end. A screen reader hears a heading.
///
/// ```dart
/// const SketchSectionHeader(Text('Reading now'))
/// ```
///
/// {@category Lists and data}
class SketchSectionHeader extends StatelessWidget {
  /// A section head.
  const SketchSectionHeader(this.title, {super.key, this.trailing, this.style});

  /// The section's name (a [Text] takes the section hand).
  final Widget title;

  /// A key at its end ("See all").
  final Widget? trailing;

  /// Overrides, over [SketchThemeData.sectionHeaderStyle]: the name's text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the rule's colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor]), the space under it
  /// ([RawStyle.padding]), its box's size and where the name stands in it
  /// ([RawStyle.alignment]). `fill`, `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows` don't apply: a heading has no surface of its own.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment` and `textStyle`.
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
    return sketchSized(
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
    canvas.drawPath(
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

/// A hairline between rows, drawn by hand, [indent] from its start.
///
/// ```dart
/// const SketchDivider(indent: 16)
/// ```
///
/// {@category Lists and data}
class SketchDivider extends StatelessWidget {
  /// A hairline.
  const SketchDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.seed,
    this.style,
  });

  /// Its start's inset.
  final double indent;

  /// Its end's inset.
  final double endIndent;

  /// The seed its line is drawn from: dividers in one list pass their
  /// index, so no two lines match.
  final int? seed;

  /// Overrides, over [SketchThemeData.dividerStyle]: the line's colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor]), the space at its ends
  /// ([RawStyle.padding], when no [indent] or [endIndent] is given) and its
  /// box's height. `fill`, `shape`, `borderRadius`, `corners`, `depth`
  /// and `shadows` don't apply: a rule has no surface.
  ///
  /// Reads only `edge`, `side`, `padding`, `minimumSize`, `maximumSize` and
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
        SizedBox(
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
    );
  }
}

/// A group of rows in one box drawn round them, hand hairlines between
/// them, an optional [header] over it and a [footer] note under it. The
/// rows stand inside the line, which is drawn over them: a
/// [SketchSwipeRow] slides inside the wall, its actions cut at the line,
/// and the line runs whole past every row.
///
/// ```dart
/// SketchListGroup(header: const Text('Reading'), children: [SketchSwitchListTile(title: const Text('Reminders'), value: on, onChanged: setOn)])
/// ```
///
/// {@category Lists and data}
class SketchListGroup extends StatelessWidget {
  /// A group of rows.
  const SketchListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The group's name, as a section head over it.
  final Widget? header;

  /// A note under it (a [Text] takes the small reading hand).
  final Widget? footer;

  /// Overrides, over [SketchThemeData.listGroupStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], the space round its rows
  /// ([RawStyle.padding]), its size, and its note's text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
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

/// A row: an optional [leading] glyph, its [title] and [subtitle], and a
/// [trailing] widget or [value] text at its end. With [onTap] the whole
/// row is a key, a chevron at its end (unless [trailing] stands there);
/// focus after a key scribbles a zigzag under its title. [selected] overlays
/// it in the accent.
///
/// ```dart
/// SketchListTile(leading: const SketchIcon(SketchIcons.bookOpen), title: const Text('The Overstory'), subtitle: const Text('Richard Powers'), onTap: open)
/// ```
///
/// {@category Lists and data}
class SketchListTile extends StatelessWidget {
  /// A row.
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
    this.style,
  });

  /// What the row is.
  final Widget title;

  /// A line under it.
  final Widget? subtitle;

  /// A glyph (or a small picture) at its start.
  final Widget? leading;

  /// A widget at its end.
  /// On a row that presses, a control there keeps a node of its own: a screen
  /// reader reaches it apart from the row, and its press runs it, not the row.
  final Widget? trailing;

  /// Words at its end, before the chevron ("Daily"), or under the title where
  /// they leave it no room for its longest word.
  final String? value;

  /// Below this many dp per unit of text scale, [value] stands under the
  /// title instead of at the row's end.
  static const double valueBesideWidth = 300;

  /// Called on a press; the row is a key when given.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it takes presses.
  final bool enabled;

  /// Whether a chevron stands at its end; a row that opens a page shows
  /// one by default.
  final bool? showChevron;

  /// Overrides, over [SketchThemeData.listTileStyle]: the row's paper
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer, a press or a choice
  /// ([RawStyle.overlayColor]), the title's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the leading glyph and the chevron
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the space inside it, its
  /// size, its cursor and the layers under and over it. `side`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows` don't apply: a row
  /// has no line of its own (its group's wall draws it).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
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

/// A row with a switch at its end; the whole row is the switch. Focus
/// after a key: the pencil zigzag under its title.
///
/// ```dart
/// SketchSwitchListTile(title: const Text('Reminders'), value: on, onChanged: (v) => setState(() => on = v))
/// ```
///
/// {@category Forms}
class SketchSwitchListTile extends StatelessWidget {
  /// A switch row.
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

  /// What it turns on.
  final Widget title;

  /// On or off.
  final bool value;

  /// Called with the next value; null turns it off.
  final ValueChanged<bool>? onChanged;

  /// A line under the title.
  final Widget? subtitle;

  /// A glyph at its start.
  final Widget? leading;

  /// Overrides, over [SketchThemeData.listTileStyle]: the row's paper
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer or a press
  /// ([RawStyle.overlayColor]), the title's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the leading glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the space inside it, its size, its cursor and the
  /// layers under and over it. The switch at its end takes [switchStyle].
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a row has no line of its own.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the switch at its end, over
  /// [SketchThemeData.switchStyle], as [SketchSwitchIndicator.style] reads them.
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

/// A card: a box drawn round its [child] on raised paper. [featured]
/// draws it in a darker pencil, twice. With [onTap] it is a key: an overlay
/// under a pointer or a finger, and after a key a zigzag along its foot
/// from its start.
///
/// ```dart
/// SketchCard(child: Text('Started Nov 12, 2026', style: SketchTheme.of(context).textTheme.bodySmall))
/// ```
///
/// {@category Lists and data}
class SketchCard extends StatelessWidget {
  /// A card.
  const SketchCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.featured = false,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The space inside its line; [RawStyle.padding], else 16 on each side,
  /// when null.
  final EdgeInsetsGeometry? padding;

  /// Called on a press; it is a key when given.
  final VoidCallback? onTap;

  /// Whether it is the one to look at first.
  final bool featured;

  /// Its name for a screen reader, when it is a key.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.cardStyle]: its paper
  /// ([RawStyle.backgroundColor]) and its overlay under a pointer or a press
  /// ([RawStyle.overlayColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape], [RawStyle.borderRadius],
  /// or [RawStyle.corners], each corner's step: the two top corners rounder
  /// than the foot, say), [RawStyle.shadows], the text and glyphs in it,
  /// the space inside its line, its size, its cursor, the spring its overlay
  /// runs on and the layers under and over it.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
            decoration: sketchDecoration(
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
            ),
            child: Padding(
              padding:
                  padding ??
                  sketchPadding(
                    layered,
                    context,
                    const EdgeInsets.all(SketchSpacing.regular),
                  ),
              child: sketchContent(
                layered,
                child: sketchAligned(layered, child),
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

/// A number with its name under it, in a card: a figure for an overview.
///
/// With a [change] it says how the figure moved: a pencilled arrow the way
/// it went and the signed change in the success or the danger ink (by
/// [increaseIsPositive]), with [note] after it as what it is measured
/// against. [history] draws a sparkline under it and [footnote] a quiet
/// line at the card's foot.
///
/// A screen reader hears one node: [label]'s words as its name, and the
/// figure, the change, [note], [historySummary] and [footnote] as its value.
/// When [label] or [value] is not a [Text], give its words as
/// [semanticLabel] and [semanticValue]; without them the card's text is
/// merged as before and the change is not drawn.
///
/// [valueParts] splits the figure into its numbers and units ("15" "h"
/// "45" "m"): the units are drawn smaller in the muted ink on the figure's
/// baseline, and the figure is still heard as [value] says it.
///
/// ```dart
/// const SketchStat(value: Text('14'), label: Text('Books this year'))
/// ```
///
/// {@category Lists and data}
class SketchStat extends StatelessWidget {
  /// A figure.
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

  /// The figure (a [Text] takes the figure hand, large).
  final Widget value;

  /// What it counts.
  final Widget label;

  /// A line under it ("4 more than last year"); with a [change], what the
  /// change is measured against ("vs last year"), after it.
  final Widget? note;

  /// Overrides, over [SketchThemeData.statStyle] (then
  /// [SketchThemeData.cardStyle]): its card's paper, line, outline,
  /// shadows, space and size, as [SketchCard.style] reads them, and the
  /// figure's text ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// How much the figure moved, unsigned ("12%", "4"): drawn signed after
  /// the [trend]'s arrow. Needs a [trend].
  final String? change;

  /// Which way the figure moved.
  final RawStatTrend? trend;

  /// Whether a rise is good news: true for revenue, false for refunds or a
  /// response time. Picks the success or the danger ink for the [change].
  final bool increaseIsPositive;

  /// A quiet line at the card's foot ("Updated 5 min ago").
  final String? footnote;

  /// Recent values, oldest first: a sparkline under the figure.
  final List<double>? history;

  /// What a screen reader hears for [history] ("rising all week"); null
  /// leaves the line unsaid.
  final String? historySummary;

  /// The figure's name for a screen reader, when [label] is not a [Text].
  final String? semanticLabel;

  /// The figure as a screen reader says it, when [value] is not a [Text].
  final String? semanticValue;

  /// The figure in runs of numbers and units, drawn in place of [value]:
  /// `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`. Null draws
  /// [value].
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

/// A row's lines of text, the focus zigzag under the last one and as wide
/// as it: clear of the lines above, and under no empty space.
List<Widget> _underLast(List<Widget> lines, {required bool shown, int? seed}) =>
    [
      ...lines.take(lines.length - 1),
      SketchScribble(shown: shown, seed: seed, child: lines.last),
    ];
