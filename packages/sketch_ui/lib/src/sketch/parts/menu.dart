/// Sketch's floating paper: the panel a menu, a select's list, a popover
/// and a hover card stand on, and a menu's row.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pencil.dart';
import '../popovers.dart' show SketchMenuItem;
import '../theme.dart';
import 'styled.dart';
import 'words.dart';

/// The narrowest and widest a menu stands.
const double sketchMenuMinWidth = 168;

/// The widest a menu stands.
const double sketchMenuMaxWidth = 320;

/// The tallest an open list stands in [available]: [menu]'s
/// [RawStyle.maximumSize] height ([own] of its own), never under 120.
double sketchMenuHeight(
  RawStyleOf menu,
  double available, [
  double own = 360,
]) => math.max(120, math.min(available, menu.maximumSize?.height ?? own));

/// A sheet of paper floating over the page: raised, a darker pencil drawn
/// round it, its [child] scrolling past [maxHeight].
class SketchPanel extends StatelessWidget {
  /// A panel of [child].
  const SketchPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding = const EdgeInsets.all(SketchSpacing.tight),
    this.seed = 0x7061,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The tallest it stands before its [child] scrolls.
  final double? maxHeight;

  /// The space inside its line.
  final EdgeInsetsGeometry padding;

  /// The seed its line is drawn from.
  final int seed;

  /// The part's style: the panel's paper ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows]
  /// and its size (an open list folds a [RawStyle.maximumSize] height into
  /// [maxHeight] with [sketchMenuHeight]).
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final body = Padding(padding: padding, child: child);
    final tallest = maxHeight;
    return sketchSized(
      layered,
      SketchFrame(
        seed: seed,
        decoration: sketchDecoration(
          theme,
          layered,
          SketchDecoration(
            fill: c.raised,
            edge: c.textMuted,
            stroke: theme.stroke,
            wobbleScale: 1.1,
            drawnShadow: theme.shadow,
            radii: theme.radiiFor(
              const RawCorners.all(RawCorner.medium),
              const Size(240, 200),
            ),
          ),
          corners: const RawCorners.all(RawCorner.medium),
          size: const Size(240, 200),
        ),
        child: tallest == null
            ? body
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: tallest),
                child: SingleChildScrollView(child: body),
              ),
      ),
    );
  }
}

/// A panel arriving: it fades in and settles the last few pixels toward
/// what opened it ([below] it, or above).
class SketchPanelReveal extends StatelessWidget {
  /// [child] arriving on [animation].
  const SketchPanelReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// The panel's presence, 0 to 1.
  final Animation<double> animation;

  /// What arrives.
  final Widget child;

  /// Whether it stands below what opened it.
  final bool below;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * (below ? -6 : 6)),
          child: child,
        ),
      );
    },
  );
}

/// A menu's row: a glyph, its text in print, a shortcut or a mark at its
/// end. The row the keys or the pointer are on ([highlighted]) is shaded with the
/// pencil and underlined with the zigzag after a key ([focused]); a row
/// that destroys reads in the danger colour.
class SketchMenuRow extends StatelessWidget {
  /// A row reading [label].
  const SketchMenuRow({
    super.key,
    required this.label,
    this.enabled = true,
    bool highlighted = false,
    @Deprecated('Use highlighted. This was deprecated in sketch_ui 4.1.0.')
    bool? lit,
    this.hovered = false,
    this.focused = false,
    this.selected = false,
    this.isDestructiveAction = false,
    this.leading,
    this.trailing,
    this.content,
    this.styles = const [],
  }) : highlighted = lit ?? highlighted;

  /// Its text.
  final String label;

  /// What it shows in place of [label]'s text.
  final Widget? content;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the keys or the pointer are on it.
  final bool highlighted;

  /// Whether the keys or the pointer are on it.
  @Deprecated('Use highlighted. This was deprecated in sketch_ui 4.1.0.')
  bool get lit => highlighted;

  /// Whether the pointer alone is on it, where the keys may stand on another
  /// row (a command palette's): a lighter overlay than [highlighted]'s.
  final bool hovered;

  /// Whether the keyboard's focus is on it: the zigzag under its text.
  final bool focused;

  /// Whether it is the chosen one: a tick at its end.
  final bool selected;

  /// Whether it destroys something: its text in the danger colour.
  final bool isDestructiveAction;

  /// A glyph before its text.
  final Widget? leading;

  /// A shortcut or a mark after its text.
  final Widget? trailing;

  /// The menu's style layers, first over last, for the row's state
  /// (disabled, focused, hovered when [highlighted] or [hovered], selected): its
  /// overlay ([RawStyle.overlayColor]) and its corners ([RawStyle.borderRadius]),
  /// its text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its glyphs
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its space
  /// ([RawStyle.padding]) and its height ([RawStyle.minimumSize]).
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (highlighted || hovered) WidgetState.hovered,
      if (selected) WidgetState.selected,
    };
    final layered = RawStyleOf(styles, states);
    final ink = !enabled
        ? c.disabledText
        : isDestructiveAction
        ? c.danger
        : layered.foregroundColor ?? c.text;
    final glyph = !enabled || isDestructiveAction
        ? ink
        : layered.iconColor ?? ink;
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: ink);
    return ConstrainedBox(
      constraints: sketchConstraints(layered, minHeight: 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: !enabled
              ? null
              : layered.overlayColor?.resolve(states) ??
                    (highlighted
                        ? c.pressOverlay
                        : hovered
                        ? c.hoverOverlay
                        : null),
          borderRadius:
              layered.borderRadius ??
              const BorderRadius.all(Radius.circular(2)),
        ),
        child: Padding(
          padding: sketchPadding(
            layered,
            context,
            const EdgeInsets.symmetric(
              horizontal: SketchSpacing.medium,
              vertical: SketchSpacing.small,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 18,
                    color: glyph,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: SketchSpacing.medium),
              ],
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SketchScribble(
                    shown: focused && enabled,
                    seed: sketchSeed('row$label'),
                    color: isDestructiveAction ? c.danger : null,
                    child: switch (content) {
                      null => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: Text(label, style: words),
                      ),
                      final Text given => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: sketchSlotText(given, style: words),
                      ),
                      final shown => sketchSlotText(shown, style: words),
                    },
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: SketchSpacing.large),
                DefaultTextStyle(
                  style: theme.textTheme.bodySmall.copyWith(
                    color: enabled ? c.textMuted : c.disabledText,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 18,
                      color: layered.iconColor ?? c.accent,
                    ),
                    child: trailing!,
                  ),
                ),
              ] else if (selected) ...[
                const SizedBox(width: SketchSpacing.large),
                SizedBox.square(
                  dimension: layered.iconSize ?? 18,
                  child: CustomPaint(
                    painter: SketchTickPainter(
                      layered.iconColor ?? c.accent,
                      roughness: theme.effects.line,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A menu entry's row, for ui_core's menus: [entry]'s text, its glyph
/// (a [SketchMenuItem]'s), its shortcut and its tick, lit for [states].
Widget sketchMenuEntryRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  List<RawStyle?> styles = const [],
}) {
  final item = entry.data is SketchMenuItem
      ? entry.data! as SketchMenuItem
      : null;
  return SketchMenuRow(
    label: entry.label,
    enabled: entry.enabled,
    leading: item?.icon == null ? null : sketchIconSlot(item!.icon!),
    trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
    selected: entry.checked ?? false,
    isDestructiveAction: entry.isDestructiveAction,
    styles: styles,
    focused: states.contains(WidgetState.focused),
    highlighted:
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed),
  );
}
