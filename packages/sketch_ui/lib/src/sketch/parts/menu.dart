/// Sketch's floating paper: the panel a menu, a select's list, a popover
/// and a hover card stand on, and a menu's row.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../pencil.dart';
import '../popovers.dart' show SketchMenuItem;
import '../theme.dart';

/// The narrowest and widest a menu stands.
const double sketchMenuMinWidth = 168;

/// The widest a menu stands.
const double sketchMenuMaxWidth = 320;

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
  });

  /// What it holds.
  final Widget child;

  /// The tallest it stands before its [child] scrolls.
  final double? maxHeight;

  /// The room inside its line.
  final EdgeInsetsGeometry padding;

  /// The seed its line is drawn from.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final body = Padding(padding: padding, child: child);
    return SketchFrame(
      seed: seed,
      ink: SketchInk(
        fill: c.raised,
        edge: c.inkMuted,
        stroke: theme.stroke,
        wobbleScale: 1.1,
        radii: theme.radiiFor(
          const RawCorners.all(RawCorner.medium),
          const Size(240, 200),
        ),
      ),
      child: maxHeight == null
          ? body
          : ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight!),
              child: SingleChildScrollView(child: body),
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

/// A menu's row: a glyph, its words in print, a shortcut or a mark at its
/// end. The row the keys or the pointer are on ([lit]) is washed with the
/// pencil and underlined with the zigzag after a key ([focused]); a row
/// that destroys reads in the danger ink.
class SketchMenuRow extends StatelessWidget {
  /// A row reading [label].
  const SketchMenuRow({
    super.key,
    required this.label,
    this.enabled = true,
    this.lit = false,
    this.hovered = false,
    this.focused = false,
    this.selected = false,
    this.isDestructiveAction = false,
    this.leading,
    this.trailing,
  });

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the keys or the pointer are on it.
  final bool lit;

  /// Whether the pointer alone is on it, where the keys may stand on another
  /// row (a command palette's): a lighter wash than [lit]'s.
  final bool hovered;

  /// Whether the keyboard's focus is on it: the zigzag under its words.
  final bool focused;

  /// Whether it is the chosen one: a tick at its end.
  final bool selected;

  /// Whether it destroys something: its words in the danger ink.
  final bool isDestructiveAction;

  /// A glyph before its words.
  final Widget? leading;

  /// A shortcut or a mark after its words.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final ink = !enabled
        ? c.inkDisabled
        : isDestructiveAction
        ? c.danger
        : c.ink;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: !enabled
              ? null
              : lit
              ? c.pressWash
              : hovered
              ? c.hoverWash
              : null,
          borderRadius: const BorderRadius.all(Radius.circular(2)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SketchSpacing.medium,
            vertical: SketchSpacing.small,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: ink),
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
                    child: RawCapCenter(
                      capHeightFactor: theme.textTheme.textCapHeightFactor,
                      child: Text(
                        label,
                        style: theme.textTheme.body.copyWith(color: ink),
                      ),
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: SketchSpacing.large),
                DefaultTextStyle(
                  style: theme.textTheme.bodySmall.copyWith(
                    color: enabled ? c.inkMuted : c.inkDisabled,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(size: 18, color: c.accent),
                    child: trailing!,
                  ),
                ),
              ] else if (selected) ...[
                const SizedBox(width: SketchSpacing.large),
                SizedBox.square(
                  dimension: 18,
                  child: CustomPaint(
                    painter: SketchTickPainter(
                      c.accent,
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

/// A menu entry's row, for ui_core's menus: [entry]'s words, its glyph
/// (a [SketchMenuItem]'s), its shortcut and its tick, lit for [states].
Widget sketchMenuEntryRow(RawMenuEntry entry, Set<WidgetState> states) {
  final item = entry.data is SketchMenuItem
      ? entry.data! as SketchMenuItem
      : null;
  return SketchMenuRow(
    label: entry.label,
    enabled: entry.enabled,
    leading: item?.icon == null ? null : SketchIcon(item!.icon),
    trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
    selected: entry.checked ?? false,
    isDestructiveAction: entry.isDestructiveAction,
    focused: states.contains(WidgetState.focused),
    lit:
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed),
  );
}
