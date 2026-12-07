/// Carbon's floating plane: the panel a menu, a select's list, a popover
/// and a hover card stand on, on the one shadow, and a menu's row.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../layer.dart';
import '../popovers.dart' show CarbonMenuItem;
import '../theme.dart';
import 'styled.dart';
import 'words.dart';

/// The narrowest a menu stands: Carbon's overflow menu (`spacing-13`) and
/// its Menu's least (10rem).
const double carbonMenuMinWidth = 160;

/// The widest a menu stands: Carbon's Menu's most (18rem).
const double carbonMenuMaxWidth = 288;

/// The tallest an open list stands in [available]: [menu]'s
/// [RawStyle.maximumSize] height ([own] of its own), never under 120.
double carbonMenuHeight(
  RawStyleOf menu,
  double available, [
  double own = 360,
]) => math.max(120, math.min(available, menu.maximumSize?.height ?? own));

/// A plane floating over the page: the one kind of part that casts a
/// shadow, its [child] scrolling past [maxHeight].
class CarbonPanel extends StatelessWidget {
  /// A panel of [child].
  const CarbonPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding = const EdgeInsets.symmetric(
      vertical: CarbonSpacing.spacing02,
    ),
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// The tallest it stands before its [child] scrolls.
  final double? maxHeight;

  /// The space inside its line.
  final EdgeInsetsGeometry padding;

  /// The part's style: the panel's fill ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows]
  /// and its size (an open list folds a [RawStyle.maximumSize] height into
  /// [maxHeight] with [carbonMenuHeight]).
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final body = Padding(padding: padding, child: child);
    final tallest = maxHeight;
    return carbonSized(
      layered,
      CarbonFrame(
        decoration: carbonStyledDecoration(
          theme,
          layered,
          // Carbon's `$layer` under a floating menu, on its one shadow.
          CarbonDecoration(
            fill: c.layer01,
            edge: c.layer01,
            shadows: c.dropShadow,
          ),
          corners: const RawCorners.all(RawCorner.none),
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
class CarbonPanelReveal extends StatelessWidget {
  /// [child] arriving on [animation].
  const CarbonPanelReveal({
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
/// end. The row the keys or the pointer are on ([highlighted]) is washed, with the
/// focus rule under it after a key ([focused]); a row that destroys reads
/// in the danger text colour.
class CarbonMenuRow extends StatelessWidget {
  /// A row reading [label].
  const CarbonMenuRow({
    super.key,
    required this.label,
    this.enabled = true,
    bool? highlighted,
    @Deprecated('Use highlighted. This was deprecated in carbon_ui 0.2.1.')
    bool? lit,
    this.hovered = false,
    this.focused = false,
    this.selected = false,
    this.isDestructiveAction = false,
    this.divider = false,
    this.leading,
    this.trailing,
    this.content,
    this.styles = const [],
  }) : highlighted = highlighted ?? lit ?? false;

  /// Its text.
  final String label;

  /// What it shows in place of [label]'s words.
  final Widget? content;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the keys or the pointer are on it.
  final bool highlighted;

  /// The same as [highlighted].
  @Deprecated('Use highlighted. This was deprecated in carbon_ui 0.2.1.')
  bool get lit => highlighted;

  /// Whether the pointer alone is on it, where the keys may stand on another
  /// row (a command palette's): a lighter overlay than [highlighted]'s.
  final bool hovered;

  /// Whether the keyboard's focus is on it: the focus rule under it.
  final bool focused;

  /// Whether it is the chosen one: a tick at its end.
  final bool selected;

  /// Whether it destroys something: under the pointer it fills with the
  /// danger button's red, its text in text-on-color.
  final bool isDestructiveAction;

  /// Whether a 1 px `border-subtle` rule stands along its top, parting it
  /// from the rows above (Carbon's `hasDivider`).
  final bool divider;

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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (highlighted || hovered) WidgetState.hovered,
      if (selected) WidgetState.selected,
    };
    final layered = RawStyleOf(styles, states);
    // Carbon's menu row: text-secondary, text-primary on layer-hover under
    // the pointer; a destructive row fills with the danger button's red and
    // turns text-on-color there; a chosen one stands on layer-selected.
    final pointed = enabled && (highlighted || hovered);
    final danger = isDestructiveAction && pointed;
    final ink = !enabled
        ? c.textDisabled
        : danger
        ? c.textOnColor
        : layered.foregroundColor ??
              (pointed || selected ? c.textPrimary : c.textSecondary);
    final glyph = !enabled || danger
        ? ink
        : layered.iconColor ??
              (pointed || selected ? c.iconPrimary : c.iconSecondary);
    final words = theme.textTheme.bodyCompact01
        .merge(layered.textStyle)
        .copyWith(color: ink);
    final row = ConstrainedBox(
      constraints: carbonConstraints(layered, minHeight: 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: !enabled
              ? null
              : layered.overlayColor?.resolve(states) ??
                    (danger
                        ? c.buttonDangerPrimary
                        : highlighted
                        ? c.layerHover01
                        : hovered
                        // The pointer alone where the keys stand on another
                        // row: half the hover wash.
                        ? Color.lerp(c.layer01, c.layerHover01, 0.5)
                        : selected
                        ? c.layerSelected01
                        : null),
          borderRadius: layered.borderRadius,
        ),
        child: CarbonFocusBorder(
          shown: focused && enabled,
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsets.symmetric(
                horizontal: CarbonSpacing.spacing05,
                vertical: CarbonSpacing.spacing03,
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
                  const SizedBox(width: CarbonSpacing.spacing04),
                ],
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: switch (content) {
                      null => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: Text(
                          label,
                          style: words,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      final Text given => RawCapCenter(
                        capHeightFactor: theme.textTheme.textCapHeightFactor,
                        child: carbonText(given, style: words),
                      ),
                      final shown => carbonText(shown, style: words),
                    },
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: CarbonSpacing.spacing06),
                  DefaultTextStyle(
                    style: theme.textTheme.helperText01.copyWith(
                      color: enabled ? c.textSecondary : c.textDisabled,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 18,
                        color: layered.iconColor ?? c.interactive,
                      ),
                      child: trailing!,
                    ),
                  ),
                ] else if (selected) ...[
                  const SizedBox(width: CarbonSpacing.spacing06),
                  CarbonIcon(
                    CarbonIcons.checkmark,
                    size: layered.iconSize ?? 16,
                    color: layered.iconColor ?? c.textPrimary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!divider) return row;
    return Stack(
      children: [
        row,
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          height: 1,
          child: ColoredBox(color: c.borderSubtle01),
        ),
      ],
    );
  }
}

/// A menu entry's row, for ui_core's menus: [entry]'s words, its glyph
/// (a [CarbonMenuItem]'s), its shortcut and its tick, highlighted for [states].
Widget carbonMenuEntryRow(
  RawMenuEntry entry,
  Set<WidgetState> states, {
  List<RawStyle?> styles = const [],
}) {
  final item = entry.data is CarbonMenuItem
      ? entry.data! as CarbonMenuItem
      : null;
  return CarbonMenuRow(
    label: entry.label,
    enabled: entry.enabled,
    leading: item?.icon == null ? null : carbonIconSlot(item!.icon!),
    trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
    selected: entry.checked ?? false,
    isDestructiveAction: entry.isDestructiveAction,
    styles: styles,
    focused: states.contains(WidgetState.focused),
    // Carbon's Menu: focus draws the rule alone; the pointer lights the row.
    highlighted:
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed),
  );
}
