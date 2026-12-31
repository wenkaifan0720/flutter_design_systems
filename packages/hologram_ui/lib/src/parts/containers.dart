import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A card: a surface for content that belongs together.
///
/// With [onPressed] the whole card can be tapped, and it lights up when it is hovered or pressed.
///
/// ```dart
/// HologramCard(child: Column(children: [Text('This week'), Text('31 h 20 m')]))
/// ```
///
/// {@category Parts}
class HologramCard extends StatelessWidget {
  /// A card with [child].
  const HologramCard({
    super.key,
    required this.child,
    this.onPressed,
    this.padding,
    this.tone,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// Called on a tap; null for a card that can't be tapped.
  final VoidCallback? onPressed;

  /// The space round [child]; null uses 16. A `padding` in the style comes before it.
  final EdgeInsetsGeometry? padding;

  /// The status whose colour the card has.
  final HologramTone? tone;

  /// The name for a screen reader, for a card that can be tapped.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.cardStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `padding`, `borderRadius` and `mouseCursor`.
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
        effects: look.effects,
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

/// A row of a list, with a title, a second line, and something at the start and at the end.
///
/// With [onTap] it can be tapped, and lights up when it is hovered or pressed; [selected] keeps it lit.
///
/// ```dart
/// HologramListRow(title: const Text('Design review'), subtitle: const Text('Studio · 1 h 30 m'), onTap: open)
/// ```
///
/// {@category Parts}
class HologramListRow extends StatelessWidget {
  /// A row with a [title].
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
    this.focusNode,
    this.style,
  });

  /// The first line.
  final Widget title;

  /// The second line.
  final Widget? subtitle;

  /// An icon or a picture at the start.
  final Widget? leading;

  /// A value or a control at the end. It goes below the text when the longest word of the title has no room beside it.
  final Widget? trailing;

  /// Called on a tap; null for a row that can't be tapped.
  final VoidCallback? onTap;

  /// Whether it is the selected row.
  final bool selected;

  /// Whether it can be tapped.
  final bool enabled;

  /// The space round the content; null uses 12 at the sides and 10 above and below. A `padding` in the style comes
  /// before it.
  final EdgeInsetsGeometry? padding;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [HologramThemeData.listRowStyle].
  ///
  /// Uses `sideColor` for the surface, `textStyle` for the title, `padding`, `borderRadius` and `mouseCursor`.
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
        effects: look.effects,
        radius: hologramRadiusOf(look, theme.controlRadius),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: theme.density.height(second == null ? 48 : 60),
          ),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                padding ??
                theme.density.padding(
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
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
      focusNode: focusNode,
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

/// A chip: a filter to switch on and off with [onSelected], or without it a tag in the colour of its [tone].
///
/// ```dart
/// HologramChip(label: const Text('Studio'), selected: studio, onSelected: (v) => setState(() => studio = v))
/// ```
///
/// {@category Parts}
class HologramChip extends StatelessWidget {
  /// A chip with a [label].
  const HologramChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.tone,
    this.focusNode,
    this.style,
  });

  /// The text.
  final Widget label;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// An icon before the text. A filter that is on and has none shows a tick.
  final Widget? icon;

  /// Whether the filter is on.
  final bool selected;

  /// Called with the new value; null for a tag.
  final ValueChanged<bool>? onSelected;

  /// The status whose colour the tag has.
  final HologramTone? tone;

  /// Its style, over [HologramThemeData.chipStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor`, `textStyle`, `padding`, `borderRadius` and
  /// `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.chipStyle];
    Widget face(Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      final on = states.contains(WidgetState.selected);
      // Chosen or not, a chip's words are in full ink, in light mode as in dark
      // mode: its light says whether it is chosen.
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
        // Its outline is its shape, chosen or not.
        effects: (look.effects ?? theme.effects).copyWith(outline: 1),
        radius: hologramRadiusOf(look, hologramRoundEnd(theme)),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.density.height(30)),
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                theme.density.padding(
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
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
      focusNode: focusNode,
      mouseCursor: hologramCursor(layers),
      onPressed: () => change(!selected),
      selected: selected,
      semanticSelected: selected,
      builder: (context, states, _) => RawTapTargetPadding(child: face(states)),
    );
  }
}
