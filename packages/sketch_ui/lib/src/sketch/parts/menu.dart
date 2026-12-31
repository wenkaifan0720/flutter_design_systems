/// The panel and the rows of Sketch's menus, popovers and other lists that open.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../pencil.dart';
import '../popovers.dart' show SketchMenuItem;
import '../theme.dart';
import 'field_rows.dart';
import 'styled.dart';
import 'words.dart';

/// The smallest width of a menu.
const double sketchMenuMinWidth = 168;

/// The largest width of a menu.
const double sketchMenuMaxWidth = 320;

/// The height an open list can have in [available]: at most the `maximumSize` of [menu], or [own] without one, and
/// never less than 120.
double sketchMenuHeight(
  RawStyleOf menu,
  double available, [
  double own = 360,
]) => math.max(120, math.min(available, menu.maximumSize?.height ?? own));

/// The panel of a menu, a popover or another list that opens. [child] scrolls when it is higher than [maxHeight].
class SketchPanel extends StatelessWidget {
  /// A panel with [child].
  const SketchPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding = const EdgeInsets.all(SketchSpacing.tight),
    this.seed = 0x7061,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The largest height; null for no limit.
  final double? maxHeight;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// The number that decides how the outline wobbles; the same number draws the same line.
  final int seed;

  /// The style of the component that opens the panel; null uses the colours of the theme.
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

/// The animation of a panel that opens.
class SketchPanelReveal extends StatelessWidget {
  /// [child] opening with [animation].
  const SketchPanelReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// How far it is open, from 0 to 1.
  final Animation<double> animation;

  /// What opens.
  final Widget child;

  /// Whether it is below what opened it, and not above.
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

/// Draws a row of a menu. The menu handles the focus and the presses.
class SketchMenuRow extends StatelessWidget {
  /// A row reading [label].
  const SketchMenuRow({
    super.key,
    required this.label,
    this.enabled = true,
    this.highlighted = false,
    this.hovered = false,
    this.focused = false,
    this.selected = false,
    this.isDestructiveAction = false,
    this.leading,
    this.trailing,
    this.content,
    this.styles = const [],
  });

  /// The label.
  final String label;

  /// What to show in place of [label].
  final Widget? content;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the pointer or the focus is on it.
  final bool highlighted;

  /// Whether only the pointer is on it while another row is [highlighted], as in a command palette.
  final bool hovered;

  /// Whether it has the keyboard focus.
  final bool focused;

  /// Whether it is the chosen option, with a tick at its end.
  final bool selected;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? leading;

  /// A widget at the end, such as a shortcut.
  final Widget? trailing;

  /// The styles of the menu, the first over the last.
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
            EdgeInsets.symmetric(
              horizontal: SketchFieldRows.insetOf(
                context,
                menu: SketchSpacing.medium,
                field: 10,
              ),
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
              ],
              if (selected) ...[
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

/// The row of [entry] for its [states], with its icon, its shortcut and a tick if it is checked.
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
