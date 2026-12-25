import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A card: a plane of light rising from its emitter, its own bottom edge,
/// which burns a little brighter than its other edges. With [onPressed] the whole card is one target that lights
/// on hover and press.
///
/// ```dart
/// HologramCard(child: Column(children: [Text('This week'), Text('31 h 20 m')]))
/// ```
///
/// {@category Parts}
class HologramCard extends StatelessWidget {
  /// A card of [child].
  const HologramCard({
    super.key,
    required this.child,
    this.onPressed,
    this.padding,
    this.tone,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Called on a tap; null for a card that is not a target.
  final VoidCallback? onPressed;

  /// Room round [child] (16 by default; the style's `padding` over it).
  final EdgeInsetsGeometry? padding;

  /// A status its light speaks in.
  final HologramTone? tone;

  /// What a screen reader says for a card that is a target.
  final String? semanticLabel;

  /// Its style over the theme's: `sideColor`, `padding`, `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.cardStyle];
    Widget face(Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      return HologramSurface(
        kind: HologramSurfaceKind.plane,
        states: states,
        tone: tone,
        color: look.sideColor,
        radius: hologramRadiusOf(look, theme.panelRadius),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              padding ??
              const EdgeInsets.all(16),
          child: child,
        ),
      );
    }

    final press = onPressed;
    if (press == null) return face(const {});
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: press,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => face(states),
    );
  }
}

/// A row of a list: a leading glyph or picture, a title and a second line,
/// and a trailing value or control. No light at rest; with [onTap] it lights
/// on hover and press, and [selected] keeps it lit.
///
/// ```dart
/// HologramListRow(title: const Text('Design review'), subtitle: const Text('Studio · 1 h 30 m'), onTap: open)
/// ```
///
/// {@category Parts}
class HologramListRow extends StatelessWidget {
  /// A row of [title].
  const HologramListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.padding,
    this.style,
  });

  /// The first line.
  final Widget title;

  /// The second line.
  final Widget? subtitle;

  /// A glyph or picture at the start.
  final Widget? leading;

  /// A value or control at the end, or under the words where it leaves the
  /// title no room for its longest word.
  final Widget? trailing;

  /// Called on a tap; null for a row that is not a target.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it can be tapped.
  final bool enabled;

  /// Room round its content (12 by 10 by default).
  final EdgeInsetsGeometry? padding;

  /// Its style over the theme's.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.listRowStyle];
    final c = theme.colors;
    Widget face(Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      final lead = leading;
      final tail = trailing;
      final second = subtitle;
      return HologramSurface(
        kind: HologramSurfaceKind.segment,
        states: states,
        color: look.sideColor,
        radius: hologramRadiusOf(look, theme.controlRadius),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: second == null ? 48 : 60),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                padding ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                if (lead != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      color: hologramWords(theme, states, c.light),
                      size: hologramGlyphSize(context, 20),
                    ),
                    child: lead,
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: RawBesideOrUnder(
                    spacing: 12,
                    underSpacing: 4,
                    end: tail == null
                        ? null
                        : DefaultTextStyle(
                            style: theme.textTheme.label.copyWith(
                              color: hologramWords(theme, states, c.inkMuted),
                            ),
                            child: IconTheme.merge(
                              data: IconThemeData(color: c.inkMuted, size: 18),
                              // A control here stands its box on the row's end
                              // edge, where a switch's track and a value end.
                              child: HologramControlPlace(
                                alignment: AlignmentDirectional.centerEnd,
                                child: tail,
                              ),
                            ),
                          ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle(
                          style: theme.textTheme.body
                              .copyWith(
                                color: hologramWords(theme, states, c.ink),
                              )
                              .merge(look.textStyle),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          child: title,
                        ),
                        if (second != null)
                          DefaultTextStyle(
                            style: theme.textTheme.secondary.copyWith(
                              color: hologramWords(theme, states, c.inkMuted),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            child: second,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final tap = onTap;
    if (tap == null) {
      return face({
        if (selected) WidgetState.selected,
        if (!enabled) WidgetState.disabled,
      });
    }
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: enabled ? tap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      builder: (context, states, _) => face(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selected', value: selected, ifTrue: 'selected'),
    );
  }
}

/// A chip: a capsule of light. A filter chip ([onSelected]) lights while
/// [selected]; without one it is a tag, in its [tone].
///
/// ```dart
/// HologramChip(label: const Text('Studio'), selected: studio, onSelected: (v) => setState(() => studio = v))
/// ```
///
/// {@category Parts}
class HologramChip extends StatelessWidget {
  /// A chip of [label].
  const HologramChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.tone,
    this.style,
  });

  /// The words.
  final Widget label;

  /// A glyph before the words.
  final Widget? icon;

  /// Whether a filter chip is on.
  final bool selected;

  /// Called with the next value; null for a tag.
  final ValueChanged<bool>? onSelected;

  /// A status a tag speaks in.
  final HologramTone? tone;

  /// Its style over the theme's.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.chipStyle];
    Widget face(Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      final on = states.contains(WidgetState.selected);
      // Chosen or not, a chip's words are in full ink, by day as by night:
      // its light says whether it is chosen.
      final words =
          look.foregroundColor ??
          hologramWords(
            theme,
            states,
            tone != null ? c.toneLight(tone) : c.ink,
          );
      return HologramSurface(
        kind: onSelected == null || on
            ? HologramSurfaceKind.chip
            : HologramSurfaceKind.control,
        states: states,
        tone: tone,
        color: look.sideColor,
        radius: hologramRadiusOf(look, 999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Center(
              widthFactor: 1,
              child: HologramLabel(
                label: label,
                icon: on && icon == null && onSelected != null
                    ? HologramTheme.glyph(context, RawGlyph.check)
                    : icon,
                iconSize: 15,
                gap: 6,
                color: words,
                style: theme.textTheme.labelSmall.merge(look.textStyle),
              ),
            ),
          ),
        ),
      );
    }

    final change = onSelected;
    if (change == null) return face(const {});
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: () => change(!selected),
      selected: selected,
      semanticSelected: selected,
      builder: (context, states, _) => RawTapTargetPadding(child: face(states)),
    );
  }
}
