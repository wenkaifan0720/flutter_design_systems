/// Sketch's lists and cards: a box drawn round a group of rows, hand
/// hairlines between them, section heads in the hand underlined once, and
/// cards.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'icons.dart';
import 'parts/choice_faces.dart';
import 'parts/ink_layers.dart';
import 'pencil.dart';
import 'effects.dart';
import 'theme.dart';

/// A section's head: its name in the hand, underlined once in pencil, with
/// an optional [trailing] key at its end. A screen reader hears a heading.
///
/// ```dart
/// const SketchSectionHeader('Reading now')
/// ```
///
/// {@category Lists and data}
class SketchSectionHeader extends StatelessWidget {
  /// A section head.
  const SketchSectionHeader(this.text, {super.key, this.trailing});

  /// The section's name.
  final String text;

  /// A key at its end ("See all").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final words = Semantics(
      header: true,
      child: CustomPaint(
        foregroundPainter: _UnderlinePainter(
          color: theme.colors.pencil,
          seed: sketchSeed('head$text'),
          rtl: Directionality.of(context) == TextDirection.rtl,
          effects: theme.effects,
        ),
        // Room under the words for the rule, clear of their descenders.
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(text, style: theme.textTheme.section),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: SketchSpacing.small),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: words,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: SketchSpacing.regular),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.seed,
    required this.rtl,
    required this.effects,
  });

  final Color color;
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
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color ||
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
  });

  /// Its start's inset.
  final double indent;

  /// Its end's inset.
  final double endIndent;

  /// The seed its line is drawn from: dividers in one list pass their
  /// index, so no two lines match.
  final int? seed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    // One pixel in the layout; the line wanders up into the row before
    // (painted under it), never down under the row after, which would
    // cover its wander and leave it ruled.
    child: SizedBox(
      height: 1,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: 8,
        maxHeight: 8,
        child: SketchRule(
          color: SketchTheme.of(context).colors.hairline,
          width: 1,
          seed: seed ?? 0x6476,
          child: const SizedBox(height: 8, width: double.infinity),
        ),
      ),
    ),
  );
}

/// A group of rows in one box drawn round them, hand hairlines between
/// them, an optional [header] over it and a [footer] note under it. The
/// rows stand inside the line, which is drawn over them: a
/// [SketchSwipeRow] slides inside the wall, its actions cut at the line,
/// and the line runs whole past every row.
///
/// ```dart
/// SketchListGroup(header: 'Reading', children: [SketchSwitchListTile(title: const Text('Reminders'), value: on, onChanged: setOn)])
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
  });

  /// The rows.
  final List<Widget> children;

  /// The group's name, as a section head over it.
  final String? header;

  /// A note under it.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) SketchSectionHeader(header!),
        SketchWallFrame(
          seed: sketchSeed('group${header ?? children.length}'),
          ink: SketchInk(
            fill: c.surface,
            edge: c.pencil,
            stroke: theme.stroke,
            wobbleScale: 1.1,
            radii: theme.radiiFor(
              const RawCorners.all(RawCorner.medium),
              const Size(320, 120),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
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
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SketchSpacing.regular,
              top: SketchSpacing.small,
            ),
            child: Text(footer!, style: theme.textTheme.bodySmall),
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
/// [trailing] widget or [value] words at its end. With [onTap] the whole
/// row is a key, a chevron at its end (unless [trailing] stands there);
/// focus after a key scribbles a zigzag under its title. [selected] washes
/// it in the ink.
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
  final Widget? trailing;

  /// Words at its end, before the chevron ("Daily").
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

  /// Overrides, over [SketchThemeData.listTileStyle]: [RawStyle.foreground]
  /// the title's colour, [RawStyle.padding], [RawStyle.minimumSize].
  final SketchStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listTileStyle], states);
    final off = states.contains(WidgetState.disabled);
    final words = layered.foreground ?? (off ? c.inkDisabled : c.ink);
    final chevron = showChevron ?? (onTap != null && trailing == null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final wash = off
        ? null
        : states.contains(WidgetState.pressed)
        ? c.pressWash
        : states.contains(WidgetState.hovered)
        ? c.hoverWash
        : selected
        ? c.accent.withValues(alpha: 0.14)
        : null;
    final titleText = title is Text ? (title as Text).data : null;
    return ColoredBox(
      color: wash ?? const Color(0x00000000),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              layered.minimumSize?.height ??
              theme.density.height(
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
                        size: 20,
                        color: off
                            ? c.inkDisabled
                            : selected
                            ? c.accent
                            : c.inkMuted,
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
                        seed: sketchSeed(titleText),
                        [
                          DefaultTextStyle(
                            style: theme.textTheme.body.copyWith(color: words),
                            child: title,
                          ),
                          if (subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: DefaultTextStyle(
                                style: theme.textTheme.bodySmall.copyWith(
                                  color: off ? c.inkDisabled : null,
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
                  if (value != null && !valueUnder) ...[
                    const SizedBox(width: SketchSpacing.medium),
                    Text(value!, style: theme.textTheme.bodySmall),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(width: SketchSpacing.medium),
                    trailing!,
                  ],
                  if (chevron) ...[
                    const SizedBox(width: SketchSpacing.small),
                    Transform.flip(
                      flipX: rtl,
                      child: SketchIcon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: off ? c.inkDisabled : c.inkMuted,
                      ),
                    ),
                  ],
                ],
              );
            },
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
      mergeSemantics: true,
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

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      toggled: value,
      mergeSemantics: true,
      builder: (context, states, _) {
        final theme = SketchTheme.of(context);
        final c = theme.colors;
        final off = states.contains(WidgetState.disabled);
        final wash = off
            ? null
            : states.contains(WidgetState.pressed)
            ? c.pressWash
            : states.contains(WidgetState.hovered)
            ? c.hoverWash
            : null;
        return ColoredBox(
          color: wash ?? const Color(0x00000000),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.density.height(
                subtitle == null ? 52 : 64,
                least: subtitle == null ? 44 : 56,
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SketchSpacing.regular,
                end: SketchSpacing.medium,
                top: 6,
                bottom: 6,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: 20,
                        color: off ? c.inkDisabled : c.inkMuted,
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
                            style: theme.textTheme.body.copyWith(
                              color: off ? c.inkDisabled : c.ink,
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
                    child: SketchSwitchFace(
                      states: states,
                      value: value,
                      showsFocus: false,
                      seed: sketchSeed(
                        title is Text ? (title as Text).data : null,
                      ),
                    ),
                  ),
                ],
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
/// draws it in a darker pencil, twice. With [onTap] it is a key: a wash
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
    this.padding = const EdgeInsets.all(SketchSpacing.regular),
    this.onTap,
    this.featured = false,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The room inside its line.
  final EdgeInsetsGeometry padding;

  /// Called on a press; it is a key when given.
  final VoidCallback? onTap;

  /// Whether it is the one to look at first.
  final bool featured;

  /// Its name for a screen reader, when it is a key.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.cardStyle]: [RawStyle.fill] its
  /// paper, [RawStyle.edge] its line, [RawStyle.corners] each corner's
  /// step (the two top corners rounder than the foot, say).
  final SketchStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], states);
    final wash = states.contains(WidgetState.pressed)
        ? c.pressWash
        : states.contains(WidgetState.hovered)
        ? c.hoverWash
        : null;
    return SketchScribble(
      shown: states.contains(WidgetState.focused),
      width: 40,
      gap: 3,
      seed: sketchSeed(semanticLabel),
      child: SketchFrame(
        seed: sketchSeed('card${semanticLabel ?? featured}'),
        ink: SketchInk(
          fill: layered.fill ?? c.raised,
          edge: layered.edge ?? (featured ? c.inkMuted : c.pencil),
          stroke: theme.stroke,
          emphasis: featured ? 1 : 0,
          wash: wash,
          wobbleScale: 1.1,
          radii: theme.radiiFor(
            const RawCorners.all(RawCorner.medium),
            const Size(320, 160),
            override: layered.corners,
          ),
        ),
        child: Padding(padding: padding, child: child),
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
/// ```dart
/// const SketchStat(value: '14', label: 'Books this year')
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
  });

  /// The figure.
  final String value;

  /// What it counts.
  final String label;

  /// A line under it ("4 more than last year").
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return MergeSemantics(
      child: SketchCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.label.copyWith(
                color: theme.colors.inkMuted,
              ),
            ),
            const SizedBox(height: SketchSpacing.tight),
            RawCapCenter(
              capHeightFactor: theme.textTheme.textCapHeightFactor,
              child: Text(
                value,
                style: theme.textTheme.figure.copyWith(
                  fontSize: 28,
                  height: 36 / 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: SketchSpacing.tight),
              Text(note!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// A row's lines of words, the focus zigzag under the last one and as wide
/// as it: clear of the lines above, and under no empty space.
List<Widget> _underLast(List<Widget> lines, {required bool shown, int? seed}) =>
    [
      ...lines.take(lines.length - 1),
      SketchScribble(shown: shown, seed: seed, child: lines.last),
    ];
